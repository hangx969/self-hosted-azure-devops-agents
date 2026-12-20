# create user assigned identity for vmss
resource "azurerm_user_assigned_identity" "uai-vmss" {
  location            = var.location
  name                = "uai-agents-${var.environment}"
  resource_group_name = azurerm_resource_group.rg-vmss.name
  tags                = var.default_tags
}

# 下载 install.sh：范围收窄到具体的存储账号
resource "azurerm_role_assignment" "sa-vmss-role-assignment-uai" {
  scope                = var.agent_storage.id
  role_definition_name = "Storage Blob Data Reader"
  principal_id         = azurerm_user_assigned_identity.uai-vmss.principal_id

  timeouts {
    create = "20m"
  }
}

# 读取 ADO PAT：范围收窄到具体的 Key Vault
resource "azurerm_role_assignment" "kv-vmss-role-assignment-uai" {
  scope                = var.key_vault.id
  role_definition_name = "Key Vault Secrets User"
  principal_id         = azurerm_user_assigned_identity.uai-vmss.principal_id

  timeouts {
    create = "20m"
  }
}

# 读取镜像：范围收窄到 Shared Image Gallery 本身
resource "azurerm_role_assignment" "image-gallery-vmss-role-assignment-uai" {
  scope                = var.image_gallery_id
  role_definition_name = "Compute Gallery Image Reader"
  principal_id         = azurerm_user_assigned_identity.uai-vmss.principal_id

  timeouts {
    create = "20m"
  }
}
