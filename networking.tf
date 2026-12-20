# agent 子网（dev / prod）与私有终结点子网，都建在已有的 VNet 里
module "networking-vmss-dev" {
  source           = "./modules/networking"
  subnet           = var.subnets["agents_dev"]
  vnet             = var.vnet
  location         = var.location
  default_tags     = var.default_tags
  ssh_source_cidrs = var.ssh_source_cidrs
}

module "networking-vmss-prod" {
  source           = "./modules/networking"
  subnet           = var.subnets["agents_prod"]
  vnet             = var.vnet
  location         = var.location
  default_tags     = var.default_tags
  ssh_source_cidrs = var.ssh_source_cidrs
}

# 私有终结点子网里没有 VM，不需要 SSH 规则
module "networking-vmss-pe" {
  source           = "./modules/networking"
  subnet           = var.subnets["pe"]
  vnet             = var.vnet
  location         = var.location
  default_tags     = var.default_tags
  ssh_source_cidrs = []
}

# Create private endpoint for Key Vault
resource "azurerm_private_endpoint" "keyvault" {
  name                = "pe-${var.kv_name}-keyvault"
  location            = var.location
  resource_group_name = azurerm_key_vault.kv-vmss.resource_group_name
  subnet_id           = module.networking-vmss-pe.subnet_id
  tags                = var.default_tags

  private_service_connection {
    name                           = "pesc-${var.kv_name}-keyvault"
    private_connection_resource_id = azurerm_key_vault.kv-vmss.id
    is_manual_connection           = false
    subresource_names              = ["vault"]
  }

  lifecycle {
    ignore_changes = [private_dns_zone_group]
  }
  depends_on = [azurerm_key_vault.kv-vmss]
}

# Create private endpoint for storage account
resource "azurerm_private_endpoint" "pe-storage" {
  resource_group_name           = azurerm_storage_account.sa-vmss.resource_group_name
  location                      = azurerm_storage_account.sa-vmss.location
  name                          = "pe-${azurerm_storage_account.sa-vmss.name}-blob"
  custom_network_interface_name = "nic-${azurerm_storage_account.sa-vmss.name}-blob"
  subnet_id                     = module.networking-vmss-pe.subnet_id
  tags                          = var.default_tags

  private_service_connection {
    name                           = "psc-${azurerm_storage_account.sa-vmss.name}-blob"
    is_manual_connection           = false
    private_connection_resource_id = azurerm_storage_account.sa-vmss.id
    subresource_names              = ["blob"]
  }

  lifecycle {
    ignore_changes = [private_dns_zone_group]
  }
  depends_on = [azurerm_storage_account.sa-vmss]
}
