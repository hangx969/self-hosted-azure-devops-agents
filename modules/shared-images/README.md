# shared-images

The image definition (Gen2 + Trusted Launch), the resource group and subnet Packer builds in,
and the user assigned identity used for the build with its Contributor role on the gallery.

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
        	 build_resource_group_name  = 
        	 gallery_id  = 
        	 gallery_name  = 
        	 gallery_resource_group_name  = 
        	 image_definition_name  = 
        	 subnet  = 
        	 uai_name  = 
        	 vnet  = 
        
	 # Optional variables
        	 default_tags  = {}
        	 location  = "chinanorth3"
}
```
## Resources

| Name | Type |
|------|------|
| [azurerm_resource_group.build_rg](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/resource_group) | resource |
| [azurerm_role_assignment.ig_role_assignment](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/role_assignment) | resource |
| [azurerm_shared_image.shared_image_dif](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/shared_image) | resource |
| [azurerm_subnet.ig_subnet](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/subnet) | resource |
| [azurerm_user_assigned_identity.ig_uai](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/user_assigned_identity) | resource |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_build_resource_group_name"></a> [build\_resource\_group\_name](#input\_build\_resource\_group\_name) | Resource group for Packer's temporary build VM | `string` | n/a | yes |
| <a name="input_default_tags"></a> [default\_tags](#input\_default\_tags) | Default tags | `map(string)` | `{}` | no |
| <a name="input_gallery_id"></a> [gallery\_id](#input\_gallery\_id) | Shared Image Gallery resource id, the scope of the role assignment for the build identity | `string` | n/a | yes |
| <a name="input_gallery_name"></a> [gallery\_name](#input\_gallery\_name) | Name of the Shared Image Gallery that owns the image definition | `string` | n/a | yes |
| <a name="input_gallery_resource_group_name"></a> [gallery\_resource\_group\_name](#input\_gallery\_resource\_group\_name) | Resource group of the Shared Image Gallery | `string` | n/a | yes |
| <a name="input_image_definition_name"></a> [image\_definition\_name](#input\_image\_definition\_name) | Image definition name; Packer has to publish image versions under the same name | `string` | n/a | yes |
| <a name="input_location"></a> [location](#input\_location) | Region for the resources | `string` | `"chinanorth3"` | no |
| <a name="input_subnet"></a> [subnet](#input\_subnet) | Image build subnet | <pre>object({<br/>    name             = string<br/>    address_prefixes = list(string)<br/>  })</pre> | n/a | yes |
| <a name="input_uai_name"></a> [uai\_name](#input\_uai\_name) | Name of the user assigned identity used for the image build | `string` | n/a | yes |
| <a name="input_vnet"></a> [vnet](#input\_vnet) | The existing VNet the image build subnet lives in | <pre>object({<br/>    resource_group_name  = string<br/>    virtual_network_name = string<br/>  })</pre> | n/a | yes |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_build_resource_group_name"></a> [build\_resource\_group\_name](#output\_build\_resource\_group\_name) | Resource group for Packer's temporary build VM |
| <a name="output_image_definition_id"></a> [image\_definition\_id](#output\_image\_definition\_id) | Image definition id; the VMSS uses it as source\_image\_id, so it always resolves to the latest version |
<!-- END_AUTOMATED_TF_DOCS_BLOCK -->