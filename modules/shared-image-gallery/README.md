# shared-image-gallery

The gallery itself: a resource group plus a Shared Image Gallery. The `shared-images` module
creates the image definition, and the image-build pipeline publishes image versions with Packer.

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
        	 gallery_name  = 
        	 gallery_rg_name  = 
        
	 # Optional variables
        	 default_tags  = {}
        	 description  = "Shared Image Gallery for devops agent pool images"
        	 location  = "chinanorth3"
}
```
## Resources

| Name | Type |
|------|------|
| [azurerm_resource_group.gallery_rg](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/resource_group) | resource |
| [azurerm_shared_image_gallery.gallery](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/shared_image_gallery) | resource |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_default_tags"></a> [default\_tags](#input\_default\_tags) | Default tags | `map(string)` | `{}` | no |
| <a name="input_description"></a> [description](#input\_description) | Shared Image Gallery description | `string` | `"Shared Image Gallery for devops agent pool images"` | no |
| <a name="input_gallery_name"></a> [gallery\_name](#input\_gallery\_name) | Shared Image Gallery name | `string` | n/a | yes |
| <a name="input_gallery_rg_name"></a> [gallery\_rg\_name](#input\_gallery\_rg\_name) | Resource group of the Shared Image Gallery | `string` | n/a | yes |
| <a name="input_location"></a> [location](#input\_location) | Region for the resources | `string` | `"chinanorth3"` | no |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_gallery_id"></a> [gallery\_id](#output\_gallery\_id) | Shared Image Gallery resource id |
| <a name="output_gallery_name"></a> [gallery\_name](#output\_gallery\_name) | Shared Image Gallery name |
| <a name="output_resource_group_id"></a> [resource\_group\_id](#output\_resource\_group\_id) | Resource group id of the Shared Image Gallery |
| <a name="output_resource_group_name"></a> [resource\_group\_name](#output\_resource\_group\_name) | Resource group of the Shared Image Gallery |
<!-- END_AUTOMATED_TF_DOCS_BLOCK -->