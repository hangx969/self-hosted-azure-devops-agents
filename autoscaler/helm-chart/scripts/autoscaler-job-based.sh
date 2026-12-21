#!/usr/bin/env bash
# Removes offline agents and agents that have finished their jobs from the pool, deletes their
# VMSS instances, then scales the capacity back to the expected count.
# Runs on the CronJob schedule; every environment-specific value comes from the pod environment (see values.yaml).

set -euo pipefail

ORG_URL="${ORG_URL%/}"
API_VERSION="7.1"

# VMSS_RG_NAME / VMSS_NAME / KV_NAME / SECRET_NAME / POOL_NAME / EXPECTED_COUNT
# All injected by the CronJob env (see values.yaml); set -u fails immediately when one is missing

# Credentials come from the workload identity bound to the service account
echo "Logging in to AzureChina with workload identity..."
az account clear
az cloud set --name AzureChinaCloud
az login --service-principal \
  --username "${AZURE_CLIENT_ID}" \
  --tenant "${AZURE_TENANT_ID}" \
  --federated-token "$(cat "${AZURE_FEDERATED_TOKEN_FILE}")" \
  --output none

PAT_TOKEN=$(az keyvault secret show --vault-name "${KV_NAME}" --name "${SECRET_NAME}" --query value -o tsv)

# The PAT must not appear in process arguments, so it goes into a file only the owner can read and curl picks it up with -H @file
AUTH_HEADER_FILE=$(mktemp)
trap 'rm -f "${AUTH_HEADER_FILE}"' EXIT
printf 'Authorization: Basic %s\n' "$(printf ':%s' "${PAT_TOKEN}" | base64 -w0)" >"${AUTH_HEADER_FILE}"
chmod 600 "${AUTH_HEADER_FILE}"

ado_get() {
  curl -fsS -H "@${AUTH_HEADER_FILE}" "$1"
}

ado_delete() {
  if ! curl -fsS -X DELETE -H "@${AUTH_HEADER_FILE}" "$1" >/dev/null; then
    echo "Failed to delete ${1}" >&2
  fi
}

POOL_ID=$(ado_get "${ORG_URL}/_apis/distributedtask/pools?api-version=${API_VERSION}" \
  | jq -r --arg name "${POOL_NAME}" '.value[] | select(.name == $name) | .id')

if [ -z "${POOL_ID}" ]; then
  echo "Pool ${POOL_NAME} not found, please check the pool name and the PAT" >&2
  exit 1
fi
echo "Agent pool ${POOL_NAME} found, pool id: ${POOL_ID}"

# An agent's computer name maps to a VMSS instance id; instance names look like <vmss>_<id>
get_instance_id() {
  local rg="$1" vmss="$2" target="$3"
  az vmss list-instances --resource-group "${rg}" --name "${vmss}" \
    --query "[].{name:name, computerName:osProfile.computerName}" -o json \
    | jq -r --arg target "${target}" '.[] | select(.computerName == $target) | .name' \
    | awk -F'_' '{print $NF}' \
    | head -n 1
}

delete_agent_and_instance() {
  local agent_id="$1" computer_name="$2"

  ado_delete "${ORG_URL}/_apis/distributedtask/pools/${POOL_ID}/agents/${agent_id}?api-version=${API_VERSION}"

  local instance_id
  instance_id=$(get_instance_id "${VMSS_RG_NAME}" "${VMSS_NAME}" "${computer_name}")
  if [ -n "${instance_id}" ]; then
    echo "Deleting VM instance ${instance_id} (computer name: ${computer_name})"
    az vmss delete-instances --resource-group "${VMSS_RG_NAME}" --name "${VMSS_NAME}" --instance-ids "${instance_id}"
  else
    echo "VM instance not found for agent ${agent_id} (computer name: ${computer_name}), skipping"
  fi
}

AGENT_IDS=$(ado_get "${ORG_URL}/_apis/distributedtask/pools/${POOL_ID}/agents?api-version=${API_VERSION}" | jq -r '.value[].id')

for AGENT_ID in ${AGENT_IDS}; do
  AGENT_INFO=$(ado_get "${ORG_URL}/_apis/distributedtask/pools/${POOL_ID}/agents/${AGENT_ID}?includeAssignedRequest=true&includeLastCompletedRequest=true&includeCapabilities=true&api-version=${API_VERSION}")
  COMPUTER_NAME=$(echo "${AGENT_INFO}" | jq -r '.systemCapabilities."Agent.ComputerName"')

  # Delete offline agents first, so a newly started instance cannot collide with their names
  if [ "$(echo "${AGENT_INFO}" | jq -r '.status')" = "offline" ]; then
    echo "Deleting offline agent ${AGENT_ID}, computer name: ${COMPUTER_NAME}"
    delete_agent_and_instance "${AGENT_ID}" "${COMPUTER_NAME}"

  # Online agents that have run a job and are idle now can be reclaimed
  elif [ -n "$(echo "${AGENT_INFO}" | jq -r '.lastCompletedRequest // empty')" ] &&
    [ -z "$(echo "${AGENT_INFO}" | jq -r '.assignedRequest // empty')" ]; then
    echo "Agent ${AGENT_ID} is online, has completed jobs and is idle, removing it"
    delete_agent_and_instance "${AGENT_ID}" "${COMPUTER_NAME}"

  else
    echo "Agent ${AGENT_ID} is fresh or currently busy, keeping it"
  fi
done

AGENT_COUNTS=$(ado_get "${ORG_URL}/_apis/distributedtask/pools/${POOL_ID}/agents?api-version=${API_VERSION}" | jq -r '.count')
echo "There are ${AGENT_COUNTS} agents remaining in pool ${POOL_NAME}"

if ! [[ "${AGENT_COUNTS}" =~ ^[0-9]+$ ]] || ! [[ "${EXPECTED_COUNT}" =~ ^[0-9]+$ ]]; then
  echo "Unexpected agent count (${AGENT_COUNTS}) or expected count (${EXPECTED_COUNT})" >&2
  exit 1
fi

if [ "${AGENT_COUNTS}" -lt "${EXPECTED_COUNT}" ]; then
  echo "Scaling out VMSS ${VMSS_NAME} from ${AGENT_COUNTS} to ${EXPECTED_COUNT} instances"
  az vmss scale --resource-group "${VMSS_RG_NAME}" --name "${VMSS_NAME}" --new-capacity "${EXPECTED_COUNT}" --query "id" -o tsv
fi
