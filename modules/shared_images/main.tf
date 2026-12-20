resource "azurerm_resource_group" "build-rg" {
  name     = var.build_resource_group_name
  location = var.location
  tags     = var.default_tags
}

# 镜像定义：Gen2 + Trusted Launch。Gen1 与 Gen2 不能共用同一个定义，所以定义名带 gen2 后缀。
resource "azurerm_shared_image" "shared-image-dif" {
  name                                = var.image_definition_name
  os_type                             = "Linux"
  hyper_v_generation                  = "V2"
  trusted_launch_enabled              = true
  gallery_name                        = var.gallery_name
  resource_group_name                 = var.gallery_resource_group_name
  location                            = var.location
  accelerated_network_support_enabled = true

  identifier {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts-gen2"
  }

  timeouts {
    create = "20m"
  }

  lifecycle {
    ignore_changes = [tags]
  }
}

output "image_definition_id" {
  value       = azurerm_shared_image.shared-image-dif.id
  description = "镜像定义 ID；VMSS 用它作为 source_image_id，即始终取最新版本"
}

output "build_resource_group_name" {
  value       = azurerm_resource_group.build-rg.name
  description = "Packer 构建临时 VM 所在的资源组名称"
}
