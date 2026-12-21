#!/usr/bin/env bash
# Appended to default-packages.sh and run after it: installs the Azure DevOps agent runtime.
# The pipeline passes AGENT_VERSION through Packer's environment_vars; empty means resolve the latest release on GitHub.
set -euo pipefail

DIR="/devopsagent"

VERSION="${AGENT_VERSION:-}"
if [ -z "$VERSION" ]; then
  echo -e "\nResolving latest Azure DevOps agent version..."
  while true; do
    VERSION=$(curl -fsSL --retry 5 --retry-delay 5 \
      "https://api.github.com/repos/microsoft/azure-pipelines-agent/releases/latest" | jq -r .tag_name | tr -d 'v')
    if [ -n "$VERSION" ] && [ "$VERSION" != "null" ]; then
      break
    fi
    echo "Failed to resolve the latest agent version. Retrying..."
    sleep 5
  done
fi

# New CDN domain: https://devblogs.microsoft.com/devops/cdn-domain-url-change-for-agents-in-pipelines/
PKG_URL="https://download.agent.dev.azure.com/agent/${VERSION}/vsts-agent-linux-x64-${VERSION}.tar.gz"

mkdir -p "$DIR"
TARBALL="$(mktemp /tmp/vsts-agent.XXXXXX.tar.gz)"

echo "Downloading Azure DevOps Agent ${VERSION}..."
echo "URL: ${PKG_URL}"
while ! curl -fsSL --retry 5 --retry-delay 5 "$PKG_URL" -o "$TARBALL"; do
  echo "Download failed. Retrying..."
  sleep 5
done

echo "Extracting into ${DIR}..."
while ! tar xzf "$TARBALL" -C "$DIR"; do
  echo "Extraction failed. Retrying..."
  sleep 5
done
rm -f "$TARBALL"

# Microsoft publishes no checksum for the agent package, so the extraction is all there is to
# check: a missing file means the package is incomplete, and failing the build beats a broken image.
for f in config.sh svc.sh run.sh; do
  if [ ! -f "${DIR}/${f}" ]; then
    echo "Agent package is incomplete: ${DIR}/${f} is missing" >&2
    exit 1
  fi
done

echo -e "Azure DevOps Agent ${VERSION} installed.\n"
