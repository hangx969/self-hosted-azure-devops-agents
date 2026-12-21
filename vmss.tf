# One VMSS per environment; each instance registers itself into <pool_name>-<environment> on boot
module "vmss_dev" {
  source = "./modules/ado-agents"

  environment  = "dev"
  location     = var.location
  default_tags = var.default_tags

  vmss = {
    name      = var.agent_pools.environments.dev.name
    size      = var.agent_pools.size
    username  = var.agent_pools.admin_username
    pool_name = var.agent_pools.environments.dev.pool_name
    count     = var.agent_pools.instance_count
  }

  vmss_resource_group_name   = var.agent_pools.environments.dev.resource_group_name
  subnet_id                  = module.networking_dev.subnet_id
  admin_ssh_public_key       = var.agent_pools.admin_ssh_public_key
  ado_organization_url       = var.agent_runtime.organization_url
  encryption_at_host_enabled = var.agent_pools.encryption_at_host_enabled

  source_image_id  = module.shared_images.image_definition_id
  image_gallery_id = module.shared_image_gallery.gallery_id

  key_vault = {
    id          = azurerm_key_vault.kv_vmss.id
    name        = azurerm_key_vault.kv_vmss.name
    secret_name = var.agent_runtime.key_vault.secret_name
  }

  agent_storage = {
    id             = azurerm_storage_account.sa_vmss.id
    name           = azurerm_storage_account.sa_vmss.name
    container_name = azurerm_storage_container.container.name
  }
}

module "vmss_prod" {
  source = "./modules/ado-agents"

  environment  = "prod"
  location     = var.location
  default_tags = var.default_tags

  vmss = {
    name      = var.agent_pools.environments.prod.name
    size      = var.agent_pools.size
    username  = var.agent_pools.admin_username
    pool_name = var.agent_pools.environments.prod.pool_name
    count     = var.agent_pools.instance_count
  }

  vmss_resource_group_name   = var.agent_pools.environments.prod.resource_group_name
  subnet_id                  = module.networking_prod.subnet_id
  admin_ssh_public_key       = var.agent_pools.admin_ssh_public_key
  ado_organization_url       = var.agent_runtime.organization_url
  encryption_at_host_enabled = var.agent_pools.encryption_at_host_enabled

  source_image_id  = module.shared_images.image_definition_id
  image_gallery_id = module.shared_image_gallery.gallery_id

  key_vault = {
    id          = azurerm_key_vault.kv_vmss.id
    name        = azurerm_key_vault.kv_vmss.name
    secret_name = var.agent_runtime.key_vault.secret_name
  }

  agent_storage = {
    id             = azurerm_storage_account.sa_vmss.id
    name           = azurerm_storage_account.sa_vmss.name
    container_name = azurerm_storage_container.container.name
  }
}
