output "identity_principal_id" {
  value       = azurerm_user_assigned_identity.uai_vmss.principal_id
  description = "Principal id of the VMSS user assigned identity"
}

output "identity_client_id" {
  value       = azurerm_user_assigned_identity.uai_vmss.client_id
  description = "Client id of the VMSS user assigned identity"
}
