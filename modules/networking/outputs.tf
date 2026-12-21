output "subnet_id" {
  value       = azurerm_subnet.subnet_vmss.id
  description = "Subnet resource id"
}
