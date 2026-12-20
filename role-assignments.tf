# Create a role assignment for the admin account and spn
resource "azurerm_role_assignment" "kv_vmss_role_assignment_admins" {
  count                = length(var.admin_principal_ids)
  scope                = azurerm_key_vault.kv_vmss.id
  role_definition_name = "Key Vault Administrator"
  principal_id         = var.admin_principal_ids[count.index]
  timeouts {
    create = "20m"
  }
  depends_on = [azurerm_key_vault.kv_vmss]
}

# Create a role assignment for the admin account and spn
resource "azurerm_role_assignment" "sa_vmss_role_assignment_admins" {
  count                = length(var.admin_principal_ids)
  scope                = azurerm_storage_account.sa_vmss.id
  role_definition_name = "Storage Blob Data Owner"
  principal_id         = var.admin_principal_ids[count.index]
  timeouts {
    create = "20m"
  }
  depends_on = [azurerm_storage_account.sa_vmss]
}
