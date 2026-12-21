#!/bin/bash
# Main image build script: the pipeline appends custom_packages.sh and ado_agent_packages.sh
# to the end of this file and runs them together.
set -euo pipefail

UBUNTU_CODENAME=$(lsb_release -cs)

# Ubuntu apt mirror, Azure's mirror by default; set APT_MIRROR to use another one.
APT_MIRROR="${APT_MIRROR:-https://azure.archive.ubuntu.com/ubuntu}"

echo "Adding Ubuntu repositories from ${APT_MIRROR}..."
tee /etc/apt/sources.list <<EOF
deb ${APT_MIRROR} ${UBUNTU_CODENAME} main restricted universe multiverse
deb ${APT_MIRROR} ${UBUNTU_CODENAME}-updates main restricted universe multiverse
deb ${APT_MIRROR} ${UBUNTU_CODENAME}-backports main restricted universe multiverse
deb ${APT_MIRROR} ${UBUNTU_CODENAME}-security main restricted universe multiverse
EOF

mkdir -p /etc/apt/keyrings

# Add Microsoft repositories and key
echo "Adding Microsoft repositories..."
while true; do
    if curl -fsSL --retry 5 --retry-delay 5 https://packages.microsoft.com/keys/microsoft.asc |
        gpg --dearmor --yes -o /etc/apt/keyrings/microsoft.gpg; then
        break
    fi
    echo "Failed to download Microsoft key, retrying..."
    sleep 3
done

echo "deb [arch=amd64 signed-by=/etc/apt/keyrings/microsoft.gpg] https://packages.microsoft.com/repos/azure-cli/ ${UBUNTU_CODENAME} main" | tee /etc/apt/sources.list.d/azure-cli.list
echo "deb [arch=amd64,armhf,arm64 signed-by=/etc/apt/keyrings/microsoft.gpg] https://packages.microsoft.com/ubuntu/$(lsb_release -rs)/prod ${UBUNTU_CODENAME} main" | tee /etc/apt/sources.list.d/microsoft-prod.list

# Add azk8s docker mirror
echo "Adding azk8s Docker mirror..."
mkdir -p /etc/docker

tee /etc/docker/daemon.json <<EOF
{
    "registry-mirrors": [
        "https://dockerhub.azk8s.cn"
    ]
}
EOF

# Update and Upgrade
echo "Updating OS..."
while ! apt-get update && apt-get upgrade -y; do
  echo "Failed to update and upgrade OS. Retrying..."
  sleep 3
done

# Installing softwares
echo "Installing common packages..."
while ! apt-get -y install jq unzip zip git wget curl tzdata gnupg ca-certificates apt-transport-https lsb-release software-properties-common postgresql-client gettext-base; do
  echo "Failed to install common packages. Retrying..."
  sleep 3
done

# Install python3 and pip
echo "Installing Python3 and pip..."
while ! apt-get install -y python3 python3-pip; do
  echo "Failed to install Python3 and pip. Retrying..."
  sleep 3
done

# Install powershell and azure cli
echo "Installing PowerShell and Azure CLI..."
while ! apt-get install -y powershell azure-cli; do
  echo "Failed to install PowerShell and Azure CLI. Retrying..."
  sleep 3
done

# Install OpenJDK 11
echo "Installing OpenJDK 11..."
while ! apt-get install -y openjdk-11-jdk; do
  echo "Failed to install OpenJDK 11. Retrying..."
  sleep 3
done

# Cleanup and fix potential issues
apt-get -y autoremove --allow-downgrades
apt-get -y install -f
