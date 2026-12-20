output "subnet_id" {
  value       = azurerm_subnet.subnet_vmss.id
  description = "子网资源 ID"
}
