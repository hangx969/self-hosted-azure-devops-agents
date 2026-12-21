variable "vmss_resource_group_name" {
  type        = string
  description = "VMSS resource group name prefix; the real name is <prefix>-<environment>"
  default     = "rg-agents"
}

variable "location" {
  type        = string
  description = "Region for the resources"
  default     = "chinanorth3"
}

variable "environment" {
  type        = string
  description = "Environment suffix used in resource names and the ADO agent pool name"
  default     = "dev"
}

variable "default_tags" {
  type        = map(string)
  description = "Default tags"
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
  description = "VMSS size and the ADO agent pool name prefix the instances register into"
}

variable "subnet_id" {
  type        = string
  description = "Subnet id for the VMSS network interface"
}

variable "admin_ssh_public_key" {
  type        = string
  description = "SSH public key injected into the instances (OpenSSH format); null injects nothing"
  default     = null
}

variable "source_image_id" {
  type        = string
  description = "Shared Image Gallery image definition id; always resolves to the latest version"
}

variable "image_gallery_id" {
  type        = string
  description = "Shared Image Gallery resource id, the scope of the role assignment that lets the VMSS identity read images"
}

variable "key_vault" {
  type = object({
    id          = string
    name        = string
    secret_name = string
  })
  description = "Key Vault that holds the ADO PAT"
}

variable "agent_storage" {
  type = object({
    id             = string
    name           = string
    container_name = string
  })
  description = "Storage account and container that hold install.sh"
}

variable "ado_organization_url" {
  type        = string
  description = "Azure DevOps organization URL, for example https://dev.azure.com/myorg"
}

variable "encryption_at_host_enabled" {
  type        = bool
  description = "Whether to enable encryption at host; the subscription needs the EncryptionAtHost feature registered"
  default     = true
}
