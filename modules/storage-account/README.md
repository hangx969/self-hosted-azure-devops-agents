# storage-account

Storage account for the Terraform backend: state container, backup container and private endpoint.

<!-- BEGIN_AUTOMATED_TF_DOCS_BLOCK -->
## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.11.0 |
| <a name="requirement_azurerm"></a> [azurerm](#requirement\_azurerm) | >= 4.23.0, < 5.0.0 |
## Usage
Basic usage of this module is as follows:
```terraform
module "example" {
  	 source  = "<module-path>"
        
	 # Required variables
        	 name  = 
        	 private_endpoint_subnet_id  = 
        	 resource_group_name  = 
        
	 # Optional variables
        	 default_tags  = {}
        	 location  = "chinanorth3"
        	 principal_ids  = []
}
```
## Resources

| Name | Type |
|------|------|
| [azurerm_private_endpoint.pe_storage_backend](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/private_endpoint) | resource |
| [azurerm_role_assignment.sa_role_assignment](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/role_assignment) | resource |
| [azurerm_storage_account.sa_backend](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/storage_account) | resource |
| [azurerm_storage_container.container_backend](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/storage_container) | resource |
| [azurerm_storage_container.container_backend_backup](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/storage_container) | resource |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_default_tags"></a> [default\_tags](#input\_default\_tags) | Default tags | `map(string)` | `{}` | no |
| <a name="input_location"></a> [location](#input\_location) | Region for the resources | `string` | `"chinanorth3"` | no |
| <a name="input_name"></a> [name](#input\_name) | Storage account name (unique in the global namespace) | `string` | n/a | yes |
| <a name="input_principal_ids"></a> [principal\_ids](#input\_principal\_ids) | Object ids of the principals granted Storage Blob Data Owner | `list(string)` | `[]` | no |
| <a name="input_private_endpoint_subnet_id"></a> [private\_endpoint\_subnet\_id](#input\_private\_endpoint\_subnet\_id) | Subnet id for the private endpoint | `string` | n/a | yes |
| <a name="input_resource_group_name"></a> [resource\_group\_name](#input\_resource\_group\_name) | Resource group the storage account lives in | `string` | n/a | yes |

## Outputs

No outputs.
<!-- END_AUTOMATED_TF_DOCS_BLOCK -->