# self-hosted-azure-devops-agents

> [简体中文](README.md) | English

[![License](https://img.shields.io/github/license/hangx969/self-hosted-azure-devops-agents)](LICENSE)
[![Last commit](https://img.shields.io/github/last-commit/hangx969/self-hosted-azure-devops-agents)](https://github.com/hangx969/self-hosted-azure-devops-agents/commits/main)
[![Stars](https://img.shields.io/github/stars/hangx969/self-hosted-azure-devops-agents)](https://github.com/hangx969/self-hosted-azure-devops-agents/stargazers)
[![lint](https://github.com/hangx969/self-hosted-azure-devops-agents/actions/workflows/lint.yml/badge.svg)](https://github.com/hangx969/self-hosted-azure-devops-agents/actions/workflows/lint.yml)
![Terraform](https://img.shields.io/badge/terraform-%3E%3D1.11-844FBA)
![Packer](https://img.shields.io/badge/packer-1.12-02A8EF)
![Helm](https://img.shields.io/badge/helm-3-0F1689)
![Azure China](https://img.shields.io/badge/Azure-China-0078D4)
![Ubuntu](https://img.shields.io/badge/ubuntu-22.04-E95420)

Azure China has no Microsoft-hosted agents, so pipelines have to run on agents you build yourself. This repository turns the whole chain into code with Terraform and Packer: build an agent image with the toolchain baked in, publish it to a Shared Image Gallery, roll out instances with a VMSS that registers itself into an Azure DevOps agent pool, and let a CronJob on AKS reclaim idle instances.

The repository is the merge of `self-hosted-azure-devops-agent-images` (images) and `self-hosted-azure-devops-agents-vmss` (node pools), with the git history of both preserved.

## Architecture

```mermaid
flowchart LR
  subgraph build["Image build"]
    P["Packer<br/>3 install scripts"]
  end

  subgraph sig["Shared Image Gallery"]
    D["Image definition<br/>Ubuntu_2204_ADOagent_gen2"]
    V["Image version<br/>4.258.100"]
  end

  subgraph pool["Agent pools"]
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

## Components

| Location | Purpose | Key resources | Deployed by |
|---|---|---|---|
| `modules/shared_image_gallery` | The gallery itself | `shared_image_gallery_cn3` and its resource group | infra pipeline |
| `modules/shared_images` | Image definition and build environment | `Ubuntu_2204_ADOagent_gen2`, `rg-image-build-chinanorth3`, `snet-image-build`, `uai-image` | infra pipeline |
| `packer/` | Image contents | Image versions | image-build pipeline |
| `modules/networking` | Agent and private endpoint subnets | `snet-agents-dev`, `snet-agents-prod`, `snet-agents-pe` + NSG | infra pipeline |
| `modules/ado-agents` | Agent node pools | `vmss-agents-dev`, `vmss-agents-prod`, `uai-agents-dev`, `uai-agents-prod` | infra pipeline |
| `key-vault.tf`, `agent-storage.tf` | Runtime dependencies | `kv-agents`, `saagents` (`devops-tools/install.sh`) | infra pipeline |
| `modules/storage_account` | Reserved state storage | `sabackendcn3` | infra pipeline |
| `autoscaler/` | Reclaims idle agents, restores capacity | CronJob + ConfigMap | autoscaler pipeline |

Module directory names and module call names are unchanged, so no resource address in state moved. If the two old repositories left state behind, follow [docs/state-merge.md](docs/state-merge.md).

## Layout

```
self-hosted-azure-devops-agents/
├── main.tf / variables.tf / *.tf    # single Terraform root
├── terraform.tfvars.example
├── modules/                         # shared_image_gallery / shared_images / storage_account / networking / ado-agents
├── packer/
│   ├── ado-image-ubuntu.json        # stays JSON: PackerBuild@1 does not support HCL2
│   └── scripts/                     # default-packages / custom_packages / ado_agent_packages
├── pipelines/
│   ├── infra-pipeline.yml           # plan + apply for the single root
│   ├── image-build-pipeline.yml     # Packer build and publish
│   └── templates/
├── autoscaler/
│   ├── helm-chart/                  # the script lives in the chart, the ConfigMap reads it with .Files.Get
│   ├── pipelines/
│   └── scripts/namespace-devops.yaml
├── terraform-docs/                  # config that generates the module READMEs
├── docs/
└── .github/workflows/lint.yml       # fmt / validate / tflint / shellcheck / helm lint
```

## Prerequisites

| Item | Manual or code | Where |
|---|---|---|
| VNet `vnet-agents` (resource group `rg-agents`) | Manual | An existing VNet; `var.vnet` only references it |
| Private DNS zones and zone groups | Manual | Bound by hand after the Key Vault and blob private endpoints exist |
| ADO PAT | Manual | Stored as `agents-secret` in `kv-agents` |
| ADO agent pools | Manual | `pool_agents-dev`, `pool_agents-prod` |
| ADO environment | Manual | `lz-cn-agents`, where the manual approval before apply lives |
| Service connection | Manual | Must cover the gallery, the build resource group, the agent resource groups and `rg-devopstools` |
| SPN credentials for Packer | Manual | Secret pipeline variables `PACKER_CLIENT_ID` / `PACKER_CLIENT_SECRET` |
| Pipeline variables | Manual | `TENANT_ID`, `SUBSCRIPTION_ID`, `ADO_ORG_URL`, `ADMIN_PRINCIPAL_IDS` |
| AKS and workload identity | Manual | Bound to the autoscaler service account |

<details>
<summary>Details for each item</summary>

- **Private DNS zones**: both private endpoints carry `ignore_changes = [private_dns_zone_group]`, so Terraform never touches DNS. Add the zone groups for `privatelink.vaultcore.azure.cn` and `privatelink.blob.core.chinacloudapi.cn` by hand.
- **PAT**: `kv-agents` has public access and access keys disabled, so the secret can only be written from inside the VNet with RBAC.
- **SPN permissions**: the infra pipeline creates role assignments, so it needs `Microsoft.Authorization/roleAssignments/write` on top of Contributor.
- **Agent pool names**: `agent_pool_name` is a prefix; the real pools are `<prefix>-dev` and `<prefix>-prod`.
- **First apply**: set `vmss_instance_count` to 0. A freshly created image definition has no version yet, so instances cannot start; publish the first image version before raising the capacity.

</details>

## How to use

1. Fill in `terraform.tfvars` (or the infra pipeline variables) and set `vmss_instance_count` to 0.
2. Queue the **infra pipeline** from `main`. Apply only runs on main; other branches only produce a plan.
3. Complete the manual prerequisites: PAT, agent pools, private DNS zone groups.
4. Run the **image-build pipeline** to publish the first image version.
5. Raise the VMSS capacity; instances register themselves into the pool.
6. Deploy the **autoscaler** (optional) to reclaim idle agents.

## Image build pipeline

```mermaid
flowchart TD
  A["Queue image-build-pipeline"] --> B["Generate a temporary SSH key"]
  B --> C["Merge 3 install scripts + waagent deprovision"]
  C --> D["Resolve the agent version and a free image version"]
  D --> E["Packer build: temporary VM inside the VNet"]
  E --> F["Publish to the Shared Image Gallery"]
  F --> G["Delete the temporary SSH key"]
  G --> H["Delete the temporary managed image"]
  E -.->|failed| H
```

The image version is `major.minor.patch*100` taken from the agent version, incremented while that version already exists. When `AGENT_VERSION` is empty the pipeline resolves the latest release from GitHub; when it is set, that version is pinned.

## Instance boot and registration

```mermaid
sequenceDiagram
  participant VM as VMSS instance
  participant CI as cloud-init
  participant EX as CustomScript extension
  participant KV as Key Vault
  participant ADO as Azure DevOps pool

  VM->>CI: boot
  CI->>CI: systemctl start docker
  VM->>EX: extension starts (user assigned identity)
  EX->>EX: download install.sh through the private endpoint
  EX->>KV: az login --identity --client-id
  KV-->>EX: PAT
  EX->>ADO: config.sh --unattended --pool pool_agents-dev
  EX->>ADO: svc.sh install / start
  ADO-->>VM: agent online
```

The toolchain is baked into the image and `systemctl enable docker` is already applied, so boot no longer runs apt; cloud-init only makes sure docker is up.

## Autoscaler

```mermaid
flowchart TD
  A["Every 15 minutes"] --> B["Log in to AzureChina with workload identity"]
  B --> C["Read the PAT from Key Vault"]
  C --> D["List the agents in the pool"]
  D --> E{"Decide per agent"}
  E -->|offline| F["Delete agent + delete VMSS instance"]
  E -->|online, has completed jobs, idle| F
  E -->|anything else| G["Keep"]
  F --> H["Count the remaining agents"]
  G --> H
  H --> I{"Below the expected count?"}
  I -->|yes| J["az vmss scale to the expected count"]
  I -->|no| K["Done"]
```

The CronJob sets `concurrencyPolicy: Forbid`, so a new run never starts while the previous one is still going. Capacity is owned by the autoscaler; Terraform does not write it back thanks to `ignore_changes = [instances]`.

## Toolchain in the image

| Tool | Version source | Purpose |
|---|---|---|
| Azure DevOps agent | Resolved by the pipeline or `AGENT_VERSION` | Agent runtime |
| Docker CE, buildx, compose | Docker repository (azure.cn mirror) | Container builds |
| kubectl 1.28, kubelogin | pkgs.k8s.io, snap | Kubernetes and AKS login |
| az CLI, `az aks install-cli`, PowerShell | packages.microsoft.com | Azure |
| Helm, helm-diff | baltocdn | Kubernetes releases |
| Terraform, Trivy | HashiCorp and Aqua repositories | IaC and scanning |
| krew, kyverno | GitHub releases | kubectl plugins |
| Java 17, 21, Maven 3 | SDKMAN | Builds |
| Python 3, 3.11, 3.12 | Ubuntu, deadsnakes PPA | Scripting |
| OpenJDK 11, jq, git, psql client | Ubuntu | Compatibility and misc |

<details>
<summary>The three build scripts</summary>

- `default-packages.sh`: apt sources, Microsoft repository, Docker registry mirror, base packages, Python, PowerShell, az CLI, OpenJDK 11.
- `custom_packages.sh`: Helm, Terraform, Trivy, Docker, kubectl, kubelogin, az aks CLI, helm-diff, krew, kyverno, Java and Maven through SDKMAN.
- `ado_agent_packages.sh`: downloads and extracts the agent, then checks that `config.sh`, `svc.sh` and `run.sh` are present.

The pipeline concatenates the three scripts into one before handing it to Packer. The apt mirror defaults to `azure.archive.ubuntu.com` and can be overridden with `APT_MIRROR`.

</details>

## Known limitations

- The PAT can only be passed to `config.sh` through `--token`, so it is visible in the instance process list for the few seconds of registration. The script writes it to a 0600 temporary file first so it does not linger on the command line.
- Microsoft publishes no checksums for the agent package, so the script only verifies that the key files exist after extraction.
- The agent version is resolved from the GitHub API by default (unauthenticated, rate limited). Pin `AGENT_VERSION` when you need reproducible builds.
- The autoscaler image uses a tag, not a digest.
- `sabackendcn3` created by `modules/storage_account` is not the backend the pipelines actually use (`satfstateagents` is).
- Reachability of the apt mirror from Azure China has not been verified.

## License

[MIT](LICENSE)
