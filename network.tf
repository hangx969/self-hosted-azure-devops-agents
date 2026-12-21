# Agent subnets (dev / prod) and the private endpoint subnet, all created inside the existing VNet
module "networking_dev" {
  source           = "./modules/networking"
  subnet           = var.network.subnets["agents_dev"]
  vnet             = var.network.vnet
  location         = var.location
  default_tags     = var.default_tags
  ssh_source_cidrs = var.network.ssh_source_cidrs
}

module "networking_prod" {
  source           = "./modules/networking"
  subnet           = var.network.subnets["agents_prod"]
  vnet             = var.network.vnet
  location         = var.location
  default_tags     = var.default_tags
  ssh_source_cidrs = var.network.ssh_source_cidrs
}

# The private endpoint subnet has no VMs, so it needs no SSH rule
module "networking_pe" {
  source           = "./modules/networking"
  subnet           = var.network.subnets["pe"]
  vnet             = var.network.vnet
  location         = var.location
  default_tags     = var.default_tags
  ssh_source_cidrs = []
}

# Create private endpoint for Key Vault
resource "azurerm_private_endpoint" "keyvault" {
  name                = "pe-${azurerm_key_vault.kv_vmss.name}-keyvault"
  location            = var.location
  resource_group_name = azurerm_key_vault.kv_vmss.resource_group_name
  subnet_id           = module.networking_pe.subnet_id
  tags                = var.default_tags

  private_service_connection {
    name                           = "pesc-${azurerm_key_vault.kv_vmss.name}-keyvault"
    private_connection_resource_id = azurerm_key_vault.kv_vmss.id
    is_manual_connection           = false
    subresource_names              = ["vault"]
  }

  lifecycle {
    ignore_changes = [private_dns_zone_group]
  }
  depends_on = [azurerm_key_vault.kv_vmss]
}

# Create private endpoint for storage account
resource "azurerm_private_endpoint" "pe_storage" {
  resource_group_name           = azurerm_storage_account.sa_vmss.resource_group_name
  location                      = azurerm_storage_account.sa_vmss.location
  name                          = "pe-${azurerm_storage_account.sa_vmss.name}-blob"
  custom_network_interface_name = "nic-${azurerm_storage_account.sa_vmss.name}-blob"
  subnet_id                     = module.networking_pe.subnet_id
  tags                          = var.default_tags

  private_service_connection {
    name                           = "psc-${azurerm_storage_account.sa_vmss.name}-blob"
    is_manual_connection           = false
    private_connection_resource_id = azurerm_storage_account.sa_vmss.id
    subresource_names              = ["blob"]
  }

  lifecycle {
    ignore_changes = [private_dns_zone_group]
  }
  depends_on = [azurerm_storage_account.sa_vmss]
}
