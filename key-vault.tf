# 存放 ADO PAT 的 Key Vault：关掉公网访问与 access key，只能在 VNet 内用 RBAC 写 secret
resource "azurerm_key_vault" "kv_vmss" {
  name                          = var.agent_runtime.key_vault.name
  location                      = var.location
  resource_group_name           = azurerm_resource_group.rg_devopstools.name
  tenant_id                     = var.tenant_id
  sku_name                      = "standard"
  soft_delete_retention_days    = 7
  purge_protection_enabled      = true
  public_network_access_enabled = false
  rbac_authorization_enabled    = true
  tags                          = var.default_tags

  network_acls {
    default_action = "Deny"
    bypass         = "AzureServices"
  }
}
