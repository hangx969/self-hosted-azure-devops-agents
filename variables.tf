# ----------------------------------------------------------------------------
# Required: identity, subscription, principals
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
  description = "Object ids of the principals granted Key Vault Administrator and Storage Blob Data Owner (admin accounts or SPNs)"
}

# ----------------------------------------------------------------------------
# General
# ----------------------------------------------------------------------------

variable "location" {
  type        = string
  description = "Azure region for all resources"
  default     = "chinanorth3"
}

variable "default_tags" {
  type        = map(string)
  description = "Default tags applied to every resource that supports tags"
  default     = {}
}

# ----------------------------------------------------------------------------
# Shared Image Gallery and image build
# ----------------------------------------------------------------------------

variable "image_gallery" {
  description = "Shared Image Gallery, image definition and Packer build environment; the image-build pipeline publishes image versions under the same definition"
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
# Network
# ----------------------------------------------------------------------------

variable "network" {
  description = <<-EOT
    The existing VNet, the address plan for the four subnets, and the source ranges allowed to
    SSH into the agent subnets. The four prefixes must sit inside the VNet address space without
    overlapping; the image_build name is passed to the image-build pipeline as Packer's
    virtual_network_subnet_name. An empty ssh_source_cidrs list creates no SSH rule.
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
    error_message = "network.subnets must contain the keys agents_dev, agents_prod, pe and image_build."
  }

  validation {
    condition = alltrue([
      for subnet in values(var.network.subnets) :
      length(subnet.address_prefixes) == 1 && can(cidrhost(subnet.address_prefixes[0], 0))
    ])
    error_message = "Each subnet has exactly one address prefix, and it must be a valid CIDR."
  }

  validation {
    condition     = alltrue([for cidr in var.network.ssh_source_cidrs : can(cidrhost(cidr, 0))])
    error_message = "Every entry in network.ssh_source_cidrs must be a valid CIDR."
  }
}

# ----------------------------------------------------------------------------
# Agent node pools (VMSS)
# ----------------------------------------------------------------------------

variable "agent_pools" {
  description = <<-EOT
    The dev and prod agent node pools. Both share the instance size, admin account, initial
    instance count and SSH public key; each environment gives its own resource group, VMSS and
    ADO agent pool name prefix, and the module appends -<environment> to them: the resource
    group becomes <resource_group_name>-<environment>, the VMSS <name>-<environment> and the
    pool <pool_name>-<environment>. After the first run the autoscaler owns instance_count and
    Terraform no longer writes it back (see the lifecycle block in modules/ado-agents/main.tf).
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
    error_message = "agent_pools.instance_count cannot be negative."
  }
}

# ----------------------------------------------------------------------------
# Agent runtime dependencies: ADO organization, Key Vault (PAT), install.sh storage
# ----------------------------------------------------------------------------

variable "agent_runtime" {
  description = <<-EOT
    The Azure DevOps organization URL an instance needs to register its agent, plus the Key Vault
    and storage account it depends on. The Key Vault holds the ADO PAT and the storage account
    holds install.sh; both names are unique in the global namespace.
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
    error_message = "agent_runtime.organization_url looks like https://dev.azure.com/myorg."
  }
}

# ----------------------------------------------------------------------------
# Reserved state storage
# ----------------------------------------------------------------------------

variable "state_storage" {
  description = "Name of the reserved state storage account (unique in the global namespace); the backend the pipelines use today is an existing storage account that this repository does not create"
  type = object({
    account_name = string
  })
  default = {
    account_name = "sabackendcn3"
  }
}
