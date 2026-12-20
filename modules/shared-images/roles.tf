resource "azurerm_user_assigned_identity" "ig_uai" {
  name                = var.uai_name
  location            = var.location
  resource_group_name = var.gallery_resource_group_name
  tags                = var.default_tags
}

resource "azurerm_role_assignment" "ig_role_assignment" {
  scope                = var.gallery_id
  role_definition_name = "Contributor"
  principal_id         = azurerm_user_assigned_identity.ig_uai.principal_id

  timeouts {
    create = "20m"
  }
}
