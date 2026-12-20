resource "azurerm_private_endpoint" "pe-storage-backend" {
  name                          = "pe-${azurerm_storage_account.sa-backend.name}-blob"
  resource_group_name           = azurerm_storage_account.sa-backend.resource_group_name
  location                      = azurerm_storage_account.sa-backend.location
  subnet_id                     = var.private_endpoint_subnet_id
  custom_network_interface_name = "nic-${azurerm_storage_account.sa-backend.name}-blob"
  tags                          = var.default_tags

  private_service_connection {
    name                           = "psc-${azurerm_storage_account.sa-backend.name}-blob"
    is_manual_connection           = false
    private_connection_resource_id = azurerm_storage_account.sa-backend.id
    subresource_names              = ["blob"]
  }

  # 私有 DNS zone 与 VNet 链接是手工前置条件，不在本仓库里管理
  lifecycle {
    ignore_changes = [private_dns_zone_group]
  }
}
