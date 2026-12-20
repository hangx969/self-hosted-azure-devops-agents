# networking

在已有的 VNet 里建一个子网并绑定 NSG。`ssh_source_cidrs` 传空列表时不建 SSH 规则，
私有终结点子网就是这样用的。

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
| <a name="input_default_tags"></a> [default\_tags](#input\_default\_tags) | 默认标签 | `map(string)` | `{}` | no |
| <a name="input_location"></a> [location](#input\_location) | 资源所在区域 | `string` | `"chinanorth3"` | no |
| <a name="input_ssh_source_cidrs"></a> [ssh\_source\_cidrs](#input\_ssh\_source\_cidrs) | 允许 SSH 入站的来源网段；空列表表示不创建 SSH 规则 | `list(string)` | `[]` | no |
| <a name="input_subnet"></a> [subnet](#input\_subnet) | 要创建的子网 | <pre>object({<br/>    name             = string<br/>    address_prefixes = list(string)<br/>  })</pre> | n/a | yes |
| <a name="input_vnet"></a> [vnet](#input\_vnet) | 子网所在的已有 VNet | <pre>object({<br/>    resource_group_name  = string<br/>    virtual_network_name = string<br/>  })</pre> | n/a | yes |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_subnet_id"></a> [subnet\_id](#output\_subnet\_id) | 子网资源 ID |
<!-- END_AUTOMATED_TF_DOCS_BLOCK -->