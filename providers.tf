provider "azurerm" {
  features {}
  environment                     = "china"
  tenant_id                       = var.tenant_id
  subscription_id                 = var.subscription_id
  resource_provider_registrations = "none"
}
