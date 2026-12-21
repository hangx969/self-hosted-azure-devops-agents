resource "azurerm_resource_group" "build_rg" {
  name     = var.build_resource_group_name
  location = var.location
  tags     = var.default_tags
}

# Image definition: Gen2 + Trusted Launch. Gen1 and Gen2 cannot share a definition, hence the gen2 suffix in the name.
resource "azurerm_shared_image" "shared_image_dif" {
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
