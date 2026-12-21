# Resource group for the Key Vault, the install.sh storage account and the private endpoints
resource "azurerm_resource_group" "rg_devopstools" {
  name     = var.agent_runtime.resource_group_name
  location = var.location
  tags     = var.default_tags
}
