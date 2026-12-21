resource "azurerm_network_security_group" "nsg_subnet" {
  name                = "nsg-${azurerm_subnet.subnet_vmss.name}"
  location            = var.location
  resource_group_name = azurerm_subnet.subnet_vmss.resource_group_name
  tags                = var.default_tags
}

# Only one inbound rule, for SSH; traffic inside the subnet is covered by the NSG's default AllowVnetInBound, so it needs no explicit rule.
resource "azurerm_network_security_rule" "allow_ssh" {
  count = length(var.ssh_source_cidrs) > 0 ? 1 : 0

  network_security_group_name = azurerm_network_security_group.nsg_subnet.name
  resource_group_name         = azurerm_subnet.subnet_vmss.resource_group_name
  name                        = "AllowSshInbound"
  direction                   = "Inbound"
  access                      = "Allow"
  priority                    = 200
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = "22"
  source_address_prefixes     = var.ssh_source_cidrs
  destination_address_prefix  = "*"
}

resource "azurerm_subnet_network_security_group_association" "bound_nsg_subnet_vmss" {
  subnet_id                 = azurerm_subnet.subnet_vmss.id
  network_security_group_id = azurerm_network_security_group.nsg_subnet.id
}
