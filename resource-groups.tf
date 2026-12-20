resource "azurerm_resource_group" "rg-devopstools" {
  name     = var.devops_tools_resource_group_name
  location = var.location
  tags     = var.default_tags
}
