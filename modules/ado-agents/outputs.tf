output "identity_principal_id" {
  value       = azurerm_user_assigned_identity.uai-vmss.principal_id
  description = "VMSS 用户分配标识的 principal id"
}

output "identity_client_id" {
  value       = azurerm_user_assigned_identity.uai-vmss.client_id
  description = "VMSS 用户分配标识的 client id"
}
