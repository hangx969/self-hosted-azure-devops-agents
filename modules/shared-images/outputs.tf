output "image_definition_id" {
  value       = azurerm_shared_image.shared_image_dif.id
  description = "镜像定义 ID；VMSS 用它作为 source_image_id，即始终取最新版本"
}

output "build_resource_group_name" {
  value       = azurerm_resource_group.build_rg.name
  description = "Packer 构建临时 VM 所在的资源组名称"
}
