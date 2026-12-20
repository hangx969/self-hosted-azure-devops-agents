# 两个环境各一个 VMSS，实例启动后把自己注册进 <agent_pool_name>-<environment>
module "vmss-dev" {
  source = "./modules/ado-agents"

  environment  = "dev"
  location     = var.location
  default_tags = var.default_tags

  vmss = {
    name      = var.vmss_name
    size      = var.vmss_size
    username  = var.vmss_admin_username
    pool_name = var.agent_pool_name
    count     = var.vmss_instance_count
  }

  vmss_resource_group_name   = var.vmss_resource_group_name
  subnet_id                  = module.networking-vmss-dev.subnet_id
  admin_ssh_public_key       = var.admin_ssh_public_key
  ado_organization_url       = var.ado_organization_url
  encryption_at_host_enabled = var.vmss_encryption_at_host_enabled

  source_image_id  = module.shared_image.image_definition_id
  image_gallery_id = module.shared_image_gallery.gallery_id

  key_vault = {
    id          = azurerm_key_vault.kv-vmss.id
    name        = azurerm_key_vault.kv-vmss.name
    secret_name = var.kv_secret_name
  }

  agent_storage = {
    id             = azurerm_storage_account.sa-vmss.id
    name           = azurerm_storage_account.sa-vmss.name
    container_name = azurerm_storage_container.container.name
  }
}

module "vmss-prod" {
  source = "./modules/ado-agents"

  environment  = "prod"
  location     = var.location
  default_tags = var.default_tags

  vmss = {
    name      = var.vmss_name
    size      = var.vmss_size
    username  = var.vmss_admin_username
    pool_name = var.agent_pool_name
    count     = var.vmss_instance_count
  }

  vmss_resource_group_name   = var.vmss_resource_group_name
  subnet_id                  = module.networking-vmss-prod.subnet_id
  admin_ssh_public_key       = var.admin_ssh_public_key
  ado_organization_url       = var.ado_organization_url
  encryption_at_host_enabled = var.vmss_encryption_at_host_enabled

  source_image_id  = module.shared_image.image_definition_id
  image_gallery_id = module.shared_image_gallery.gallery_id

  key_vault = {
    id          = azurerm_key_vault.kv-vmss.id
    name        = azurerm_key_vault.kv-vmss.name
    secret_name = var.kv_secret_name
  }

  agent_storage = {
    id             = azurerm_storage_account.sa-vmss.id
    name           = azurerm_storage_account.sa-vmss.name
    container_name = azurerm_storage_container.container.name
  }
}
