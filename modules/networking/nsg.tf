resource "azurerm_network_security_group" "nsg-subnet" {
  name                = "nsg-${azurerm_subnet.subnet-vmss.name}"
  location            = var.location
  resource_group_name = azurerm_subnet.subnet-vmss.resource_group_name
  tags                = var.default_tags
}

# 只保留 SSH 入站一条规则；子网内部互通由 NSG 默认的 AllowVnetInBound 覆盖，无需显式放行。
resource "azurerm_network_security_rule" "allow_ssh" {
  count = length(var.ssh_source_cidrs) > 0 ? 1 : 0

  network_security_group_name = azurerm_network_security_group.nsg-subnet.name
  resource_group_name         = azurerm_subnet.subnet-vmss.resource_group_name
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

resource "azurerm_subnet_network_security_group_association" "bound-nsg-subnet-vmss" {
  subnet_id                 = azurerm_subnet.subnet-vmss.id
  network_security_group_id = azurerm_network_security_group.nsg-subnet.id
}
