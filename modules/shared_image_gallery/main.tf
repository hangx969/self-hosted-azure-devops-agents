resource "azurerm_resource_group" "gallery_rg" {
  name     = var.gallery_rg_name
  location = var.location
  tags     = var.default_tags

  lifecycle {
    ignore_changes = [tags]
  }
}

resource "azurerm_shared_image_gallery" "gallery" {
  name                = var.gallery_name
  resource_group_name = azurerm_resource_group.gallery_rg.name
  location            = var.location
  description         = var.description
  tags                = var.default_tags

  lifecycle {
    ignore_changes = [tags]
  }
}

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
