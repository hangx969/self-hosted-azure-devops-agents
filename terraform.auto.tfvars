# Terraform loads *.auto.tfvars automatically; this file is committed with the repository.
# Every other variable has a default, see variables.tf.

tenant_id       = "00000000-0000-0000-0000-000000000000"
subscription_id = "00000000-0000-0000-0000-000000000000"

# Object ids of the principals granted Key Vault Administrator and Storage Blob Data Owner (admin accounts or SPNs)
admin_principal_ids = []

default_tags = {
  "created-by"  = "terraform"
  "devops-repo" = "self-hosted-azure-devops-agents"
}

# Azure DevOps organization URL; instances register their agent with it on boot
agent_runtime = {
  organization_url = "https://dev.azure.com/myorg"

  # Key Vault that holds the ADO PAT and storage account that holds install.sh; both names are unique in the global namespace
  key_vault = {
    name = "kv-agents"
  }
  storage = {
    name = "saagents"
  }
}

# Uncomment to override the defaults.
#
# image_gallery = {
#   name                      = "shared_image_gallery_cn3"
#   resource_group_name       = "rg-shared-image-gallery-chinanorth3"
#   image_definition_name     = "Ubuntu_2204_ADOagent_gen2"
#   build_resource_group_name = "rg-image-build-chinanorth3"
#   build_identity_name       = "uai-image"
# }
#
# network = {
#   vnet = {
#     resource_group_name  = "rg-agents"
#     virtual_network_name = "vnet-agents"
#   }
#   subnets = {
#     agents_dev  = { name = "snet-agents-dev", address_prefixes = ["10.0.0.0/28"] }
#     agents_prod = { name = "snet-agents-prod", address_prefixes = ["10.0.0.16/28"] }
#     pe          = { name = "snet-agents-pe", address_prefixes = ["10.0.0.32/28"] }
#     image_build = { name = "snet-image-build", address_prefixes = ["10.0.0.48/28"] }
#   }
#   ssh_source_cidrs = ["10.0.0.0/8"]
# }
#
# SSH public key injected into the VMSS (OpenSSH format); leave it out and nothing is injected, so instances have no SSH login path.
# environments is required, so an override has to provide it.
# agent_pools = {
#   admin_ssh_public_key = "ssh-ed25519 AAAA..."
#   environments = {
#     dev  = { resource_group_name = "rg-agents", name = "vmss-agents", pool_name = "pool_agents" }
#     prod = { resource_group_name = "rg-agents", name = "vmss-agents", pool_name = "pool_agents" }
#   }
# }
