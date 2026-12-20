#!/usr/bin/env bash
# 追加到 default-packages.sh 末尾执行：安装 Azure DevOps agent 运行时。
# 流水线通过 Packer 的 environment_vars 传入 AGENT_VERSION；留空则解析 GitHub 上的最新 release。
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

# 新 CDN 域名：https://devblogs.microsoft.com/devops/cdn-domain-url-change-for-agents-in-pipelines/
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

# 微软没有为 agent 包发布校验和，只能检查解包结果：缺文件说明包不完整，
# 让构建失败比产出一个坏镜像好。
for f in config.sh svc.sh run.sh; do
  if [ ! -f "${DIR}/${f}" ]; then
    echo "Agent package is incomplete: ${DIR}/${f} is missing" >&2
    exit 1
  fi
done

echo -e "Azure DevOps Agent ${VERSION} installed.\n"
