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

variable "gallery_name" {
  type        = string
  description = "Shared Image Gallery 名称"
  default     = "shared_image_gallery_cn3"
}

variable "gallery_resource_group_name" {
  type        = string
  description = "Shared Image Gallery 所在资源组"
  default     = "rg-shared-image-gallery-chinanorth3"
}

variable "image_definition_name" {
  type        = string
  description = "镜像定义名称；Packer 发布镜像版本时必须使用同一个名字"
  default     = "Ubuntu_2204_ADOagent_gen2"
}

variable "image_build_resource_group_name" {
  type        = string
  description = "Packer 构建临时 VM 所在的资源组"
  default     = "rg-image-build-chinanorth3"
}

variable "image_build_identity_name" {
  type        = string
  description = "Packer 构建用的用户分配标识名称"
  default     = "uai-image"
}

variable "devops_tools_resource_group_name" {
  type        = string
  description = "存放 Key Vault、install.sh 存储账号与私有终结点的资源组"
  default     = "rg-devopstools-chinanorth3"
}

# ----------------------------------------------------------------------------
# 网络
# ----------------------------------------------------------------------------

variable "vnet" {
  type = object({
    resource_group_name  = string
    virtual_network_name = string
  })
  description = "已有的 VNet，agent 子网、镜像构建子网与私有终结点都建在它里面"
  default = {
    resource_group_name  = "rg-agents"
    virtual_network_name = "vnet-agents"
  }
}

variable "subnets" {
  type = map(object({
    name             = string
    address_prefixes = list(string)
  }))
  description = <<-EOT
    四个子网的地址规划。四段前缀必须落在 VNet 地址空间内且互不重叠；
    image_build 的 name 会作为 Packer 的 virtual_network_subnet_name 传给镜像构建流水线。
  EOT
  default = {
    agents_dev  = { name = "snet-agents-dev", address_prefixes = ["10.0.0.0/28"] }
    agents_prod = { name = "snet-agents-prod", address_prefixes = ["10.0.0.16/28"] }
    pe          = { name = "snet-agents-pe", address_prefixes = ["10.0.0.32/28"] }
    image_build = { name = "snet-image-build", address_prefixes = ["10.0.0.48/28"] }
  }
}

variable "ssh_source_cidrs" {
  type        = list(string)
  description = "允许 SSH 进入 agent 子网的来源网段；传空列表则不创建 SSH 规则"
  default     = ["10.0.0.0/8"]
}

# ----------------------------------------------------------------------------
# agent 节点池（VMSS）
# ----------------------------------------------------------------------------

variable "vmss_resource_group_name" {
  type        = string
  description = "VMSS 资源组名前缀，实际名字为 <前缀>-<environment>"
  default     = "rg-agents"
}

variable "vmss_name" {
  type        = string
  description = "VMSS 名称前缀，实际名字为 <前缀>-<environment>"
  default     = "vmss-agents"
}

variable "vmss_size" {
  type        = string
  description = "VMSS 实例规格"
  default     = "Standard_D4ds_v5"
}

variable "vmss_admin_username" {
  type        = string
  description = "VMSS 管理员用户名，也是 ADO agent 的运行账号"
  default     = "lxadmin"
}

variable "vmss_instance_count" {
  type        = number
  description = "VMSS 初始实例数；运行后容量由 autoscaler 接管，Terraform 不再回写（见 modules/ado-agents/main.tf 的 lifecycle）"
  default     = 2
}

variable "agent_pool_name" {
  type        = string
  description = "VMSS 实例注册到的 ADO agent pool 名前缀，实际 pool 为 <前缀>-dev / <前缀>-prod"
  default     = "pool_agents"
}

variable "admin_ssh_public_key" {
  type        = string
  description = "注入 VMSS 的 SSH 公钥（OpenSSH 格式）；留空则不注入，实例没有 SSH 登录路径"
  default     = null
}

variable "vmss_encryption_at_host_enabled" {
  type        = bool
  description = "是否对 VMSS 开启主机加密；需要订阅已注册 EncryptionAtHost 功能"
  default     = true
}

variable "ado_organization_url" {
  type        = string
  description = "Azure DevOps 组织 URL，实例启动时用它注册 agent，例如 https://dev.azure.com/myorg"
}

# ----------------------------------------------------------------------------
# agent 运行依赖：Key Vault 与脚本存储
# ----------------------------------------------------------------------------

variable "kv_name" {
  type        = string
  description = "存放 ADO PAT 的 Key Vault 名称"
  default     = "kv-agents"
}

variable "kv_secret_name" {
  type        = string
  description = "Key Vault 中 ADO PAT 的 secret 名称"
  default     = "agents-secret"
}

variable "sa_name" {
  type        = string
  description = "存放 install.sh 的存储账号名称（全局唯一命名空间）"
  default     = "saagents"
}

variable "container_name" {
  type        = string
  description = "存放 install.sh 的存储容器名称"
  default     = "devops-tools"
}

variable "backend_sa_name" {
  type        = string
  description = "预留的 state 存储账号名称（全局唯一命名空间）"
  default     = "sabackendcn3"
}
