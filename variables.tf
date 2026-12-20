# ----------------------------------------------------------------------------
# 必填：身份、订阅、授权主体
# ----------------------------------------------------------------------------

variable "tenant_id" {
  type        = string
  description = "Azure Entra ID tenant id"
}

variable "subscription_id" {
  type        = string
  description = "Azure subscription id"
}

variable "admin_principal_ids" {
  type        = list(string)
  description = "被授予 Key Vault Administrator 与 Storage Blob Data Owner 的主体 object id（管理员账号或 SPN）"
}

# ----------------------------------------------------------------------------
# 通用
# ----------------------------------------------------------------------------

variable "location" {
  type        = string
  description = "所有资源所在的 Azure 区域"
  default     = "chinanorth3"
}

variable "default_tags" {
  type        = map(string)
  description = "打在所有支持 tag 的资源上的默认标签"
  default     = {}
}

# ----------------------------------------------------------------------------
# 共享镜像库与镜像构建
# ----------------------------------------------------------------------------

variable "image_gallery" {
  description = "Shared Image Gallery、镜像定义与 Packer 构建环境；镜像版本由 image-build 流水线发布到同一个定义下"
  type = object({
    name                      = string
    resource_group_name       = string
    image_definition_name     = string
    build_resource_group_name = string
    build_identity_name       = string
  })
  default = {
    name                      = "shared_image_gallery_cn3"
    resource_group_name       = "rg-shared-image-gallery-chinanorth3"
    image_definition_name     = "Ubuntu_2204_ADOagent_gen2"
    build_resource_group_name = "rg-image-build-chinanorth3"
    build_identity_name       = "uai-image"
  }
}

# ----------------------------------------------------------------------------
# 网络
# ----------------------------------------------------------------------------

variable "network" {
  description = <<-EOT
    已有的 VNet、四个子网的地址规划与允许 SSH 进入 agent 子网的来源网段。
    四段前缀必须落在 VNet 地址空间内且互不重叠；image_build 的 name 会作为 Packer 的
    virtual_network_subnet_name 传给镜像构建流水线。ssh_source_cidrs 传空列表则不创建 SSH 规则。
  EOT

  type = object({
    vnet = object({
      resource_group_name  = string
      virtual_network_name = string
    })
    subnets = map(object({
      name             = string
      address_prefixes = list(string)
    }))
    ssh_source_cidrs = optional(list(string), ["10.0.0.0/8"])
  })

  default = {
    vnet = {
      resource_group_name  = "rg-agents"
      virtual_network_name = "vnet-agents"
    }
    subnets = {
      agents_dev  = { name = "snet-agents-dev", address_prefixes = ["10.0.0.0/28"] }
      agents_prod = { name = "snet-agents-prod", address_prefixes = ["10.0.0.16/28"] }
      pe          = { name = "snet-agents-pe", address_prefixes = ["10.0.0.32/28"] }
      image_build = { name = "snet-image-build", address_prefixes = ["10.0.0.48/28"] }
    }
  }

  validation {
    condition = alltrue([
      for key in ["agents_dev", "agents_prod", "pe", "image_build"] :
      contains(keys(var.network.subnets), key)
    ])
    error_message = "network.subnets 必须包含 agents_dev、agents_prod、pe、image_build 四个键。"
  }

  validation {
    condition = alltrue([
      for subnet in values(var.network.subnets) :
      length(subnet.address_prefixes) == 1 && can(cidrhost(subnet.address_prefixes[0], 0))
    ])
    error_message = "每个子网恰好一个地址前缀，且必须是合法 CIDR。"
  }

  validation {
    condition     = alltrue([for cidr in var.network.ssh_source_cidrs : can(cidrhost(cidr, 0))])
    error_message = "network.ssh_source_cidrs 的每一项都必须是合法 CIDR。"
  }
}

# ----------------------------------------------------------------------------
# agent 节点池（VMSS）
# ----------------------------------------------------------------------------

variable "agent_pools" {
  description = <<-EOT
    dev 与 prod 两个 agent 节点池。实例规格、管理账号、初始实例数与 SSH 公钥两边共用，
    每个环境各自给出资源组、VMSS 与 ADO agent pool 的名称前缀，模块会在后面接上 -<environment>：
    实际资源组为 <resource_group_name>-<environment>，VMSS 为 <name>-<environment>，
    pool 为 <pool_name>-<environment>。instance_count 运行后由 autoscaler 接管，Terraform 不再回写
    （见 modules/ado-agents/main.tf 的 lifecycle）。
  EOT

  type = object({
    size                       = optional(string, "Standard_D4ds_v5")
    admin_username             = optional(string, "lxadmin")
    instance_count             = optional(number, 2)
    admin_ssh_public_key       = optional(string)
    encryption_at_host_enabled = optional(bool, true)
    environments = object({
      dev = object({
        resource_group_name = string
        name                = string
        pool_name           = string
      })
      prod = object({
        resource_group_name = string
        name                = string
        pool_name           = string
      })
    })
  })

  default = {
    environments = {
      dev  = { resource_group_name = "rg-agents", name = "vmss-agents", pool_name = "pool_agents" }
      prod = { resource_group_name = "rg-agents", name = "vmss-agents", pool_name = "pool_agents" }
    }
  }

  validation {
    condition     = var.agent_pools.instance_count >= 0
    error_message = "agent_pools.instance_count 不能为负。"
  }
}

# ----------------------------------------------------------------------------
# agent 运行依赖：ADO 组织、Key Vault（PAT）、install.sh 存储
# ----------------------------------------------------------------------------

variable "agent_runtime" {
  description = <<-EOT
    实例启动时注册 agent 需要的 Azure DevOps 组织 URL，以及它依赖的 Key Vault 与存储账号。
    Key Vault 存放 ADO PAT，存储账号存放 install.sh；两者名称都在全局命名空间里唯一。
  EOT

  type = object({
    organization_url    = string
    resource_group_name = optional(string, "rg-devopstools-chinanorth3")
    key_vault = object({
      name        = string
      secret_name = optional(string, "agents-secret")
    })
    storage = object({
      name           = string
      container_name = optional(string, "devops-tools")
    })
  })

  validation {
    condition     = can(regex("^https://dev\\.azure\\.com/[^/]+/?$", var.agent_runtime.organization_url))
    error_message = "agent_runtime.organization_url 形如 https://dev.azure.com/myorg。"
  }
}

# ----------------------------------------------------------------------------
# 预留的 state 存储
# ----------------------------------------------------------------------------

variable "state_storage" {
  description = "预留的 state 存储账号名称（全局唯一命名空间）；流水线当前用的 backend 是已存在的存储账号，不由本仓库创建"
  type = object({
    account_name = string
  })
  default = {
    account_name = "sabackendcn3"
  }
}
