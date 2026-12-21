# Image build subnet: Packer starts its temporary VM here, and the self-hosted agent running the
# pipeline SSHes in over the private network to install software.
# This subnet has no NSG (kept as is); access control relies on the VNet boundary.
resource "azurerm_subnet" "ig_subnet" {
  name                 = var.subnet.name
  resource_group_name  = var.vnet.resource_group_name
  virtual_network_name = var.vnet.virtual_network_name
  address_prefixes     = var.subnet.address_prefixes
}
