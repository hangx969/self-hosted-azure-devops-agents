# networking

Creates one subnet inside the existing VNet and binds an NSG to it. An empty `ssh_source_cidrs`
list creates no SSH rule, which is how the private endpoint subnet is set up.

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
        	 subnet  = 
        	 vnet  = 
        
	 # Optional variables
        	 default_tags  = {}
        	 location  = "chinanorth3"
        	 ssh_source_cidrs  = []
}
```
## Resources

| Name | Type |
|------|------|
| [azurerm_network_security_group.nsg_subnet](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/network_security_group) | resource |
| [azurerm_network_security_rule.allow_ssh](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/network_security_rule) | resource |
| [azurerm_subnet.subnet_vmss](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/subnet) | resource |
| [azurerm_subnet_network_security_group_association.bound_nsg_subnet_vmss](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/subnet_network_security_group_association) | resource |
| [azurerm_virtual_network.vnet_vmss](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/data-sources/virtual_network) | data source |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_default_tags"></a> [default\_tags](#input\_default\_tags) | Default tags | `map(string)` | `{}` | no |
| <a name="input_location"></a> [location](#input\_location) | Region for the resources | `string` | `"chinanorth3"` | no |
| <a name="input_ssh_source_cidrs"></a> [ssh\_source\_cidrs](#input\_ssh\_source\_cidrs) | Source ranges allowed to SSH in; an empty list creates no SSH rule | `list(string)` | `[]` | no |
| <a name="input_subnet"></a> [subnet](#input\_subnet) | The subnet to create | <pre>object({<br/>    name             = string<br/>    address_prefixes = list(string)<br/>  })</pre> | n/a | yes |
| <a name="input_vnet"></a> [vnet](#input\_vnet) | The existing VNet the subnet lives in | <pre>object({<br/>    resource_group_name  = string<br/>    virtual_network_name = string<br/>  })</pre> | n/a | yes |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_subnet_id"></a> [subnet\_id](#output\_subnet\_id) | Subnet resource id |
<!-- END_AUTOMATED_TF_DOCS_BLOCK -->