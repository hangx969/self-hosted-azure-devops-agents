output "gallery_name" {
  value       = azurerm_shared_image_gallery.gallery.name
  description = "Shared Image Gallery name"
}

output "gallery_id" {
  value       = azurerm_shared_image_gallery.gallery.id
  description = "Shared Image Gallery resource id"
}

output "resource_group_name" {
  value       = azurerm_resource_group.gallery_rg.name
  description = "Resource group of the Shared Image Gallery"
}

output "resource_group_id" {
  value       = azurerm_resource_group.gallery_rg.id
  description = "Resource group id of the Shared Image Gallery"
}
