# create new resource group for the VMSS
resource "azurerm_resource_group" "rg-vmss" {
  name     = "${var.vmss_resource_group_name}-${var.environment}"
  location = var.location
  tags     = var.default_tags
}

# create vmss
resource "azurerm_linux_virtual_machine_scale_set" "vmss" {
  resource_group_name         = azurerm_resource_group.rg-vmss.name
  location                    = azurerm_resource_group.rg-vmss.location
  name                        = local.vmss_name
  sku                         = var.vmss.size
  instances                   = var.vmss.count
  admin_username              = var.vmss.username
  single_placement_group      = false
  overprovision               = false
  upgrade_mode                = "Manual"
  platform_fault_domain_count = 1
  custom_data                 = base64encode(file("${path.module}/cloud-init/buildagents-cloud-init.yml"))
  source_image_id             = var.source_image_id
  secure_boot_enabled         = true
  vtpm_enabled                = true
  encryption_at_host_enabled  = var.encryption_at_host_enabled
  tags                        = var.default_tags

  scale_in {
    rule = "OldestVM"
  }

  dynamic "admin_ssh_key" {
    for_each = var.admin_ssh_public_key == null ? [] : [var.admin_ssh_public_key]
    content {
      username   = var.vmss.username
      public_key = admin_ssh_key.value
    }
  }

  identity {
    type         = "UserAssigned"
    identity_ids = [azurerm_user_assigned_identity.uai-vmss.id]
  }

  os_disk {
    storage_account_type = "StandardSSD_LRS"
    caching              = "ReadWrite"
  }

  network_interface {
    name    = "nic-agents"
    primary = true

    ip_configuration {
      name      = "internal"
      primary   = true
      subnet_id = var.subnet_id
    }
  }

  boot_diagnostics {
    storage_account_uri = null
  }

  # 实例数由 autoscaler 伸缩，Terraform 不回写，避免 apply 与 autoscaler 互相覆盖
  lifecycle {
    ignore_changes = [instances]
  }

  depends_on = [azurerm_user_assigned_identity.uai-vmss]
}

# create extension for VMSS
resource "azurerm_virtual_machine_scale_set_extension" "extension-vmss" {
  name                         = "register_agent"
  virtual_machine_scale_set_id = azurerm_linux_virtual_machine_scale_set.vmss.id
  publisher                    = "Microsoft.Azure.Extensions"
  type                         = "CustomScript"
  type_handler_version         = "2.1"

  settings = jsonencode({
    fileUris = ["https://${var.agent_storage.name}.blob.core.chinacloudapi.cn/${var.agent_storage.container_name}/install.sh"]
  })

  protected_settings = jsonencode({
    commandToExecute = join(" ", [
      "bash install.sh",
      var.key_vault.name,
      var.key_vault.secret_name,
      local.pool_name,
      local.vmss_name,
      var.vmss.username,
      var.ado_organization_url,
      azurerm_user_assigned_identity.uai-vmss.client_id,
      "> ${local.log_file}",
    ])
    managedIdentity = {
      clientId = azurerm_user_assigned_identity.uai-vmss.client_id
    }
  })
}
