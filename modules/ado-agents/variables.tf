variable "vmss_resource_group_name" {
  type        = string
  description = "VMSS 资源组名前缀，实际名字为 <前缀>-<environment>"
  default     = "rg-agents"
}

variable "location" {
  type        = string
  description = "资源所在区域"
  default     = "chinanorth3"
}

variable "environment" {
  type        = string
  description = "环境后缀，用于资源名与 ADO agent pool 名"
  default     = "dev"
}

variable "default_tags" {
  type        = map(string)
  description = "默认标签"
  default     = {}
}

variable "vmss" {
  type = object({
    name      = string
    size      = string
    username  = string
    pool_name = string
    count     = number
  })
  description = "VMSS 规格与注册到的 ADO agent pool 名前缀"
}

variable "subnet_id" {
  type        = string
  description = "VMSS 网卡所在子网 ID"
}

variable "admin_ssh_public_key" {
  type        = string
  description = "注入的 SSH 公钥（OpenSSH 格式）；null 表示不注入"
  default     = null
}

variable "source_image_id" {
  type        = string
  description = "Shared Image Gallery 镜像定义 ID，始终取最新版本"
}

variable "image_gallery_id" {
  type        = string
  description = "Shared Image Gallery 资源 ID，作为 VMSS 标识读取镜像的角色授权范围"
}

variable "key_vault" {
  type = object({
    id          = string
    name        = string
    secret_name = string
  })
  description = "存放 ADO PAT 的 Key Vault"
}

variable "agent_storage" {
  type = object({
    id             = string
    name           = string
    container_name = string
  })
  description = "存放 install.sh 的存储账号与容器"
}

variable "ado_organization_url" {
  type        = string
  description = "Azure DevOps 组织 URL，例如 https://dev.azure.com/myorg"
}

variable "encryption_at_host_enabled" {
  type        = bool
  description = "是否开启主机加密；需要订阅已注册 EncryptionAtHost 功能"
  default     = true
}
