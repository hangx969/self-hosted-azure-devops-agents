# 存放 Key Vault、install.sh 存储账号与私有终结点的资源组
resource "azurerm_resource_group" "rg_devopstools" {
  name     = var.agent_runtime.resource_group_name
  location = var.location
  tags     = var.default_tags
}
