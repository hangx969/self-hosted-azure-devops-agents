output "gallery_name" {
  value       = azurerm_shared_image_gallery.gallery.name
  description = "Shared Image Gallery 名称"
}

output "gallery_id" {
  value       = azurerm_shared_image_gallery.gallery.id
  description = "Shared Image Gallery 资源 ID"
}

output "resource_group_name" {
  value       = azurerm_resource_group.gallery_rg.name
  description = "Shared Image Gallery 所在资源组名称"
}

output "resource_group_id" {
  value       = azurerm_resource_group.gallery_rg.id
  description = "Shared Image Gallery 所在资源组 ID"
}
