#!/usr/bin/env bash
# Called as root by the VMSS CustomScript extension.
# Arguments in order: key_vault secret_name pool_name agent_name_prefix agent_user org_url identity_client_id
set -euo pipefail

if [ "$(id -u)" -ne 0 ]; then
  echo "install.sh must run as root" >&2
  exit 1
fi

KEY_VAULT="$1"
SECRET_NAME="$2"
POOL_NAME="$3"
AGENT_NAME_PREFIX="$4"
AGENT_USER="$5"
ORG_URL="$6"
IDENTITY_CLIENT_ID="$7"

DEVOPS_AGENT="/devopsagent"
AGENT_NAME="${AGENT_NAME_PREFIX}$(date '+%Y%m%d%H%M%S')"
TOKEN_FILE="$(mktemp /tmp/ado-pat.XXXXXX)"
trap 'rm -f "$TOKEN_FILE"' EXIT

echo "Logging in to Azure China with the VMSS user assigned identity"
az cloud set --name AzureChinaCloud
az login --identity --client-id "$IDENTITY_CLIENT_ID" --output none

echo "Reading the Azure DevOps PAT from Key Vault ${KEY_VAULT}"
az keyvault secret show --name "$SECRET_NAME" --vault-name "$KEY_VAULT" --query value -o tsv >"$TOKEN_FILE"
chmod 600 "$TOKEN_FILE"
chown "$AGENT_USER" "$TOKEN_FILE"

echo "Preparing ${DEVOPS_AGENT} for ${AGENT_USER}"
chown -R "$AGENT_USER" "$DEVOPS_AGENT"
cd "$DEVOPS_AGENT"

echo "Registering agent ${AGENT_NAME} into pool ${POOL_NAME}"
su "$AGENT_USER" -c "$DEVOPS_AGENT/config.sh --unattended --url '$ORG_URL' --auth pat --token \"\$(cat '$TOKEN_FILE')\" --pool '$POOL_NAME' --agent '$AGENT_NAME' --acceptTeeEula"

"$DEVOPS_AGENT/svc.sh" install "$AGENT_USER"
"$DEVOPS_AGENT/svc.sh" start
