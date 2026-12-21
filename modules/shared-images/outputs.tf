output "image_definition_id" {
  value       = azurerm_shared_image.shared_image_dif.id
  description = "Image definition id; the VMSS uses it as source_image_id, so it always resolves to the latest version"
}

output "build_resource_group_name" {
  value       = azurerm_resource_group.build_rg.name
  description = "Resource group for Packer's temporary build VM"
}
