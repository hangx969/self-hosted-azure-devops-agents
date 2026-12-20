# 引用已有的 VNet，不创建
data "azurerm_virtual_network" "vnet_vmss" {
  resource_group_name = var.vnet.resource_group_name
  name                = var.vnet.virtual_network_name
}

resource "azurerm_subnet" "subnet_vmss" {
  name                 = var.subnet.name
  resource_group_name  = var.vnet.resource_group_name
  virtual_network_name = data.azurerm_virtual_network.vnet_vmss.name
  address_prefixes     = var.subnet.address_prefixes
}
