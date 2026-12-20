# self-hosted-azure-devops-agents

> 简体中文 | [English](README_en.md)

[![License](https://img.shields.io/github/license/hangx969/self-hosted-azure-devops-agents)](LICENSE)
[![Last commit](https://img.shields.io/github/last-commit/hangx969/self-hosted-azure-devops-agents)](https://github.com/hangx969/self-hosted-azure-devops-agents/commits/main)
[![Stars](https://img.shields.io/github/stars/hangx969/self-hosted-azure-devops-agents)](https://github.com/hangx969/self-hosted-azure-devops-agents/stargazers)
[![lint](https://github.com/hangx969/self-hosted-azure-devops-agents/actions/workflows/lint.yml/badge.svg)](https://github.com/hangx969/self-hosted-azure-devops-agents/actions/workflows/lint.yml)
![Terraform](https://img.shields.io/badge/terraform-%3E%3D1.11-844FBA)
![Packer](https://img.shields.io/badge/packer-1.12-02A8EF)
![Helm](https://img.shields.io/badge/helm-3-0F1689)
![Azure China](https://img.shields.io/badge/Azure-China-0078D4)
![Ubuntu](https://img.shields.io/badge/ubuntu-22.04-E95420)

Azure 中国区没有 Microsoft-hosted agent，流水线只能跑在自建 agent 上。这个仓库用 Terraform + Packer 把整条链路做成代码：构建带工具链的 agent 镜像、发布到 Shared Image Gallery、用 VMSS 拉起实例并自动注册进 Azure DevOps agent pool，再由 AKS 上的 CronJob 回收空闲实例。

本仓库由 `self-hosted-azure-devops-agent-images`（镜像）和 `self-hosted-azure-devops-agents-vmss`（节点池）合并而来，保留了双方的 git 历史。

## 架构

```mermaid
flowchart LR
  subgraph build["镜像构建"]
    P["Packer<br/>3 个安装脚本"]
  end

  subgraph sig["Shared Image Gallery"]
    D["镜像定义<br/>Ubuntu_2204_ADOagent_gen2"]
    V["镜像版本<br/>4.258.100"]
  end

  subgraph pool["agent 节点池"]
    S1["VMSS dev<br/>vmss-agents-dev"]
    S2["VMSS prod<br/>vmss-agents-prod"]
  end

  subgraph ado["Azure DevOps"]
    A1["pool_agents-dev"]
    A2["pool_agents-prod"]
  end

  KV["Key Vault<br/>kv-agents"]
  SA["Storage<br/>saagents / install.sh"]
  AS["AKS CronJob<br/>autoscaler"]

  P --> V
  D --- V
  V --> S1
  V --> S2
  S1 --> A1
  S2 --> A2
  KV --> S1
  KV --> S2
  SA --> S1
  SA --> S2
  AS --> S1
  AS --> S2
  AS --> A1
  AS --> A2
```

## 组件

| 位置 | 作用 | 关键资源 | 谁来部署 |
|---|---|---|---|
| `modules/shared_image_gallery` | 镜像库 | `shared_image_gallery_cn3` 及其资源组 | infra 流水线 |
| `modules/shared_images` | 镜像定义与构建环境 | `Ubuntu_2204_ADOagent_gen2`、`rg-image-build-chinanorth3`、`snet-image-build`、`uai-image` | infra 流水线 |
| `packer/` | 镜像内容 | 镜像版本 | image-build 流水线 |
| `modules/networking` | agent 与私有终结点子网 | `snet-agents-dev`、`snet-agents-prod`、`snet-agents-pe` + NSG | infra 流水线 |
| `modules/ado-agents` | agent 节点池 | `vmss-agents-dev`、`vmss-agents-prod`、`uai-agents-dev`、`uai-agents-prod` | infra 流水线 |
| `key-vault.tf`、`agent-storage.tf` | agent 运行依赖 | `kv-agents`、`saagents`（`devops-tools/install.sh`） | infra 流水线 |
| `modules/storage_account` | 预留的 state 存储 | `sabackendcn3` | infra 流水线 |
| `autoscaler/` | 回收空闲 agent、补齐容量 | CronJob + ConfigMap | autoscaler 流水线 |

模块目录名和模块调用名与合并前一致，所以 state 里的资源地址没有变化；两个老仓库如果留有 state，按 [docs/state-merge.md](docs/state-merge.md) 合并。

## 目录结构

```
self-hosted-azure-devops-agents/
├── main.tf / variables.tf / *.tf    # 单一 Terraform root
├── terraform.tfvars.example
├── modules/                         # shared_image_gallery / shared_images / storage_account / networking / ado-agents
├── packer/
│   ├── ado-image-ubuntu.json        # 保留 JSON：PackerBuild@1 不支持 HCL2
│   └── scripts/                     # default-packages / custom_packages / ado_agent_packages
├── pipelines/
│   ├── infra-pipeline.yml           # 单一 root 的 plan + apply
│   ├── image-build-pipeline.yml     # Packer 构建与发布
│   └── templates/
├── autoscaler/
│   ├── helm-chart/                  # 脚本在 chart 内，ConfigMap 用 .Files.Get 读它
│   ├── pipelines/
│   └── scripts/namespace-devops.yaml
├── terraform-docs/                  # 模块 README 的生成配置
├── docs/
└── .github/workflows/lint.yml       # fmt / validate / tflint / shellcheck / helm lint
```

## 前置条件

| 项 | 手工还是代码 | 在哪里配 |
|---|---|---|
| VNet `vnet-agents`（资源组 `rg-agents`） | 手工 | 已有的 VNet，`var.vnet` 只引用不创建 |
| 私有 DNS zone 与 zone group | 手工 | Key Vault 与 blob 的私有终结点建好后手工绑定 |
| ADO PAT | 手工 | 写进 `kv-agents` 的 `agents-secret` |
| ADO agent pool | 手工 | `pool_agents-dev`、`pool_agents-prod` |
| ADO environment | 手工 | `lz-cn-agents`，apply 前的人工审批挂在这里 |
| service connection | 手工 | 需要同时覆盖镜像库、构建资源组、agent 资源组和 `rg-devopstools` |
| Packer 用的 SPN 密钥 | 手工 | ADO 里的 secret 变量 `PACKER_CLIENT_ID` / `PACKER_CLIENT_SECRET` |
| 流水线变量 | 手工 | `TENANT_ID`、`SUBSCRIPTION_ID`、`ADO_ORG_URL`、`ADMIN_PRINCIPAL_IDS` |
| AKS 与 workload identity | 手工 | autoscaler 的 service account 绑定 |

<details>
<summary>展开：每项的具体做法</summary>

- **私有 DNS zone**：两个私有终结点都带了 `ignore_changes = [private_dns_zone_group]`，Terraform 不会碰 DNS 配置，需要手工给 `privatelink.vaultcore.azure.cn` 和 `privatelink.blob.core.chinacloudapi.cn` 加上 zone group。
- **PAT**：`kv-agents` 关掉了公网访问和 access key，只能在 VNet 内用 RBAC 写 secret。
- **SPN 权限**：infra 流水线要建角色授权，所以除了 Contributor 还需要 `Microsoft.Authorization/roleAssignments/write`。
- **agent pool 名称**：`agent_pool_name` 变量是前缀，实际 pool 是 `<前缀>-dev` 和 `<前缀>-prod`。
- **首次 apply**：`vmss_instance_count` 先设 0。镜像定义刚建好时还没有版本，实例起不来；发布第一个镜像版本后再把容量调上去。

</details>

## 使用步骤

1. 填 `terraform.tfvars`（或 infra 流水线的变量），把 `vmss_instance_count` 设成 0。
2. 在 `main` 分支排队跑 **infra 流水线**。apply 只在 main 上执行，其他分支只出 plan。
3. 手工补齐前置条件里的 PAT、agent pool、私有 DNS zone group。
4. 跑 **image-build 流水线**，发布第一个镜像版本。
5. 把 VMSS 容量调上去，实例会自己注册进 pool。
6. 部署 **autoscaler**（可选），让空闲 agent 自动回收。

## 镜像构建流水线

```mermaid
flowchart TD
  A["手动触发 image-build-pipeline"] --> B["生成临时 SSH key"]
  B --> C["合并 3 个安装脚本 + waagent deprovision"]
  C --> D["解析 agent 版本，算出未占用的镜像版本"]
  D --> E["Packer build：VNet 内的临时 VM"]
  E --> F["发布到 Shared Image Gallery"]
  F --> G["删除临时 SSH key"]
  G --> H["删除临时 managed image"]
  E -.->|失败| H
```

镜像版本取 agent 版本的 `major.minor.patch*100`，已存在就往后加 1。`AGENT_VERSION` 留空时流水线去 GitHub 解析最新版本，填了值就固定用它。

## 实例启动与注册

```mermaid
sequenceDiagram
  participant VM as VMSS 实例
  participant CI as cloud-init
  participant EX as CustomScript 扩展
  participant KV as Key Vault
  participant ADO as Azure DevOps pool

  VM->>CI: 开机
  CI->>CI: systemctl start docker
  VM->>EX: 扩展启动（用户分配标识）
  EX->>EX: 经私有终结点下载 install.sh
  EX->>KV: az login --identity --client-id
  KV-->>EX: PAT
  EX->>ADO: config.sh --unattended --pool pool_agents-dev
  EX->>ADO: svc.sh install / start
  ADO-->>VM: agent 上线
```

镜像里已经装好工具链并 `systemctl enable docker`，所以开机不再跑 apt，cloud-init 只确保 docker 起来。

## autoscaler

```mermaid
flowchart TD
  A["每 15 分钟"] --> B["workload identity 登录 AzureChina"]
  B --> C["从 Key Vault 取 PAT"]
  C --> D["列出 pool 里的 agent"]
  D --> E{"逐个判断"}
  E -->|offline| F["删 agent + 删 VMSS 实例"]
  E -->|在线、有已完成任务、空闲| F
  E -->|其他| G["保留"]
  F --> H["统计剩余 agent 数"]
  G --> H
  H --> I{"少于预期?"}
  I -->|是| J["az vmss scale 到预期值"]
  I -->|否| K["结束"]
```

CronJob 设了 `concurrencyPolicy: Forbid`，一轮没跑完不会起下一轮。VMSS 的容量由 autoscaler 接管，Terraform 侧用 `ignore_changes = [instances]` 不再回写。

## 镜像内工具链

| 工具 | 版本来源 | 用途 |
|---|---|---|
| Azure DevOps agent | 流水线解析或 `AGENT_VERSION` | agent 运行时 |
| Docker CE、buildx、compose | Docker 源（azure.cn 镜像） | 容器构建 |
| kubectl 1.28、kubelogin | pkgs.k8s.io、snap | K8s 与 AKS 登录 |
| az CLI、`az aks install-cli`、PowerShell | packages.microsoft.com | Azure |
| Helm、helm-diff | baltocdn | K8s 发布 |
| Terraform、Trivy | HashiCorp、Aqua 源 | IaC 与扫描 |
| krew、kyverno | GitHub releases | kubectl 插件 |
| Java 17、21、Maven 3 | SDKMAN | 构建 |
| Python 3、3.11、3.12 | Ubuntu、deadsnakes PPA | 脚本 |
| OpenJDK 11、jq、git、psql client | Ubuntu | 兼容与杂项 |

<details>
<summary>展开：构建脚本的三个阶段</summary>

- `default-packages.sh`：apt 源、Microsoft 源、Docker 镜像加速、基础包、Python、PowerShell、az CLI、OpenJDK 11。
- `custom_packages.sh`：Helm、Terraform、Trivy、Docker、kubectl、kubelogin、az aks CLI、helm-diff、krew、kyverno、SDKMAN 里的 Java 与 Maven。
- `ado_agent_packages.sh`：下载并解包 agent，校验 `config.sh`、`svc.sh`、`run.sh` 是否齐全。

三个脚本由流水线按顺序拼成一个再交给 Packer 执行。apt 源默认 `azure.archive.ubuntu.com`，可以用 `APT_MIRROR` 覆盖。

</details>

## 已知限制

- PAT 只能通过 `--token` 传给 `config.sh`，注册那几秒会出现在实例的进程列表里。脚本先把 PAT 写进 0600 的临时文件再展开，避免长期留在命令行。
- 微软没有发布 agent 包的校验和，脚本只检查解包后的关键文件是否齐全。
- agent 版本默认从 GitHub API 解析（未认证，有限流），需要稳定复现时用 `AGENT_VERSION` 钉版本。
- autoscaler 的镜像用的是 tag，没有钉 digest。
- `modules/storage_account` 创建的 `sabackendcn3` 不是流水线实际用的 backend（实际用的是 `satfstateagents`）。
- apt 源在中国区的可达性没有验证过。

## License

[MIT](LICENSE)
