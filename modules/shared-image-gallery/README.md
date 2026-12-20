# shared-image-gallery

镜像库本体：资源组加一个 Shared Image Gallery。镜像定义由 `shared-images` 模块创建，
镜像版本由 image-build 流水线用 Packer 发布。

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
| <a name="input_default_tags"></a> [default\_tags](#input\_default\_tags) | 默认标签 | `map(string)` | `{}` | no |
| <a name="input_description"></a> [description](#input\_description) | Shared Image Gallery 描述 | `string` | `"Shared Image Gallery for devops agent pool images"` | no |
| <a name="input_gallery_name"></a> [gallery\_name](#input\_gallery\_name) | Shared Image Gallery 名称 | `string` | n/a | yes |
| <a name="input_gallery_rg_name"></a> [gallery\_rg\_name](#input\_gallery\_rg\_name) | Shared Image Gallery 所在资源组名称 | `string` | n/a | yes |
| <a name="input_location"></a> [location](#input\_location) | 资源所在区域 | `string` | `"chinanorth3"` | no |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_gallery_id"></a> [gallery\_id](#output\_gallery\_id) | Shared Image Gallery 资源 ID |
| <a name="output_gallery_name"></a> [gallery\_name](#output\_gallery\_name) | Shared Image Gallery 名称 |
| <a name="output_resource_group_id"></a> [resource\_group\_id](#output\_resource\_group\_id) | Shared Image Gallery 所在资源组 ID |
| <a name="output_resource_group_name"></a> [resource\_group\_name](#output\_resource\_group\_name) | Shared Image Gallery 所在资源组名称 |
<!-- END_AUTOMATED_TF_DOCS_BLOCK -->