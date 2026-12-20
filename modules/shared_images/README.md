# shared_images

镜像定义（Gen2 + Trusted Launch）、Packer 构建用的资源组与子网，以及给构建用的
用户分配标识和它在镜像库上的 Contributor 授权。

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
| [azurerm_resource_group.build-rg](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/resource_group) | resource |
| [azurerm_role_assignment.ig-role-assignment](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/role_assignment) | resource |
| [azurerm_shared_image.shared-image-dif](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/shared_image) | resource |
| [azurerm_subnet.ig-subnet](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/subnet) | resource |
| [azurerm_user_assigned_identity.ig-uai](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/user_assigned_identity) | resource |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_build_resource_group_name"></a> [build\_resource\_group\_name](#input\_build\_resource\_group\_name) | Packer 构建临时 VM 所在的资源组名称 | `string` | n/a | yes |
| <a name="input_default_tags"></a> [default\_tags](#input\_default\_tags) | 默认标签 | `map(string)` | `{}` | no |
| <a name="input_gallery_id"></a> [gallery\_id](#input\_gallery\_id) | Shared Image Gallery 资源 ID，作为构建用标识的角色授权范围 | `string` | n/a | yes |
| <a name="input_gallery_name"></a> [gallery\_name](#input\_gallery\_name) | 镜像定义所属的 Shared Image Gallery 名称 | `string` | n/a | yes |
| <a name="input_gallery_resource_group_name"></a> [gallery\_resource\_group\_name](#input\_gallery\_resource\_group\_name) | Shared Image Gallery 所在资源组名称 | `string` | n/a | yes |
| <a name="input_image_definition_name"></a> [image\_definition\_name](#input\_image\_definition\_name) | 镜像定义名称，Packer 发布镜像版本时必须使用同一个名字 | `string` | n/a | yes |
| <a name="input_location"></a> [location](#input\_location) | 资源所在区域 | `string` | `"chinanorth3"` | no |
| <a name="input_subnet"></a> [subnet](#input\_subnet) | 镜像构建子网 | <pre>object({<br/>    name             = string<br/>    address_prefixes = list(string)<br/>  })</pre> | n/a | yes |
| <a name="input_uai_name"></a> [uai\_name](#input\_uai\_name) | 镜像构建用用户分配标识名称 | `string` | n/a | yes |
| <a name="input_vnet"></a> [vnet](#input\_vnet) | 镜像构建子网所在的已有 VNet | <pre>object({<br/>    resource_group_name  = string<br/>    virtual_network_name = string<br/>  })</pre> | n/a | yes |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_build_resource_group_name"></a> [build\_resource\_group\_name](#output\_build\_resource\_group\_name) | Packer 构建临时 VM 所在的资源组名称 |
| <a name="output_image_definition_id"></a> [image\_definition\_id](#output\_image\_definition\_id) | 镜像定义 ID；VMSS 用它作为 source\_image\_id，即始终取最新版本 |
<!-- END_AUTOMATED_TF_DOCS_BLOCK -->