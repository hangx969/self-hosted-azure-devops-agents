# create user assigned identity for vmss
resource "azurerm_user_assigned_identity" "uai_vmss" {
  location            = var.location
  name                = "uai-agents-${var.environment}"
  resource_group_name = azurerm_resource_group.rg_vmss.name
  tags                = var.default_tags
}

# Download install.sh: scoped to the storage account itself
resource "azurerm_role_assignment" "sa_vmss_role_assignment_uai" {
  scope                = var.agent_storage.id
  role_definition_name = "Storage Blob Data Reader"
  principal_id         = azurerm_user_assigned_identity.uai_vmss.principal_id

  timeouts {
    create = "20m"
  }
}

# Read the ADO PAT: scoped to the Key Vault itself
resource "azurerm_role_assignment" "kv_vmss_role_assignment_uai" {
  scope                = var.key_vault.id
  role_definition_name = "Key Vault Secrets User"
  principal_id         = azurerm_user_assigned_identity.uai_vmss.principal_id

  timeouts {
    create = "20m"
  }
}

# Read the image: scoped to the Shared Image Gallery itself
resource "azurerm_role_assignment" "image_gallery_vmss_role_assignment_uai" {
  scope                = var.image_gallery_id
  role_definition_name = "Compute Gallery Image Reader"
  principal_id         = azurerm_user_assigned_identity.uai_vmss.principal_id

  timeouts {
    create = "20m"
  }
}
