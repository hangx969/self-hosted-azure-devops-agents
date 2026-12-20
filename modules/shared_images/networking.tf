# 镜像构建子网：Packer 在这里起临时 VM，流水线所在的自托管 agent 通过内网 SSH 进去装软件。
# 这个子网没有 NSG（保持现状），访问控制依赖 VNet 边界。
resource "azurerm_subnet" "ig-subnet" {
  name                 = var.subnet.name
  resource_group_name  = var.vnet.resource_group_name
  virtual_network_name = var.vnet.virtual_network_name
  address_prefixes     = var.subnet.address_prefixes
}
