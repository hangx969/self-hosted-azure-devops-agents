resource "azurerm_private_endpoint" "pe_storage_backend" {
  name                          = "pe-${azurerm_storage_account.sa_backend.name}-blob"
  resource_group_name           = azurerm_storage_account.sa_backend.resource_group_name
  location                      = azurerm_storage_account.sa_backend.location
  subnet_id                     = var.private_endpoint_subnet_id
  custom_network_interface_name = "nic-${azurerm_storage_account.sa_backend.name}-blob"
  tags                          = var.default_tags

  private_service_connection {
    name                           = "psc-${azurerm_storage_account.sa_backend.name}-blob"
    is_manual_connection           = false
    private_connection_resource_id = azurerm_storage_account.sa_backend.id
    subresource_names              = ["blob"]
  }

  # Private DNS zones and the VNet links are manual prerequisites and are not managed in this repository
  lifecycle {
    ignore_changes = [private_dns_zone_group]
  }
}
