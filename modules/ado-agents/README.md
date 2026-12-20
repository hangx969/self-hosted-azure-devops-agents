# ado-agents

一个环境一套 agent：资源组、VMSS、用户分配标识、角色授权，以及把实例注册进
`<agent_pool_name>-<environment>` 的 CustomScript 扩展。实例开机后自己从 Key Vault
取 PAT、跑 `config.sh --unattended` 并启动 agent 服务。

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
        	 ado_organization_url  = 
        	 agent_storage  = 
        	 image_gallery_id  = 
        	 key_vault  = 
        	 source_image_id  = 
        	 subnet_id  = 
        	 vmss  = 
        
	 # Optional variables
        	 admin_ssh_public_key  = null
        	 default_tags  = {}
        	 encryption_at_host_enabled  = true
        	 environment  = "dev"
        	 location  = "chinanorth3"
        	 vmss_resource_group_name  = "rg-agents"
}
```
## Resources

| Name | Type |
|------|------|
| [azurerm_linux_virtual_machine_scale_set.vmss](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/linux_virtual_machine_scale_set) | resource |
| [azurerm_resource_group.rg-vmss](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/resource_group) | resource |
| [azurerm_role_assignment.image-gallery-vmss-role-assignment-uai](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/role_assignment) | resource |
| [azurerm_role_assignment.kv-vmss-role-assignment-uai](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/role_assignment) | resource |
| [azurerm_role_assignment.sa-vmss-role-assignment-uai](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/role_assignment) | resource |
| [azurerm_user_assigned_identity.uai-vmss](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/user_assigned_identity) | resource |
| [azurerm_virtual_machine_scale_set_extension.extension-vmss](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/virtual_machine_scale_set_extension) | resource |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_admin_ssh_public_key"></a> [admin\_ssh\_public\_key](#input\_admin\_ssh\_public\_key) | 注入的 SSH 公钥（OpenSSH 格式）；null 表示不注入 | `string` | `null` | no |
| <a name="input_ado_organization_url"></a> [ado\_organization\_url](#input\_ado\_organization\_url) | Azure DevOps 组织 URL，例如 https://dev.azure.com/myorg | `string` | n/a | yes |
| <a name="input_agent_storage"></a> [agent\_storage](#input\_agent\_storage) | 存放 install.sh 的存储账号与容器 | <pre>object({<br/>    id             = string<br/>    name           = string<br/>    container_name = string<br/>  })</pre> | n/a | yes |
| <a name="input_default_tags"></a> [default\_tags](#input\_default\_tags) | 默认标签 | `map(string)` | `{}` | no |
| <a name="input_encryption_at_host_enabled"></a> [encryption\_at\_host\_enabled](#input\_encryption\_at\_host\_enabled) | 是否开启主机加密；需要订阅已注册 EncryptionAtHost 功能 | `bool` | `true` | no |
| <a name="input_environment"></a> [environment](#input\_environment) | 环境后缀，用于资源名与 ADO agent pool 名 | `string` | `"dev"` | no |
| <a name="input_image_gallery_id"></a> [image\_gallery\_id](#input\_image\_gallery\_id) | Shared Image Gallery 资源 ID，作为 VMSS 标识读取镜像的角色授权范围 | `string` | n/a | yes |
| <a name="input_key_vault"></a> [key\_vault](#input\_key\_vault) | 存放 ADO PAT 的 Key Vault | <pre>object({<br/>    id          = string<br/>    name        = string<br/>    secret_name = string<br/>  })</pre> | n/a | yes |
| <a name="input_location"></a> [location](#input\_location) | 资源所在区域 | `string` | `"chinanorth3"` | no |
| <a name="input_source_image_id"></a> [source\_image\_id](#input\_source\_image\_id) | Shared Image Gallery 镜像定义 ID，始终取最新版本 | `string` | n/a | yes |
| <a name="input_subnet_id"></a> [subnet\_id](#input\_subnet\_id) | VMSS 网卡所在子网 ID | `string` | n/a | yes |
| <a name="input_vmss"></a> [vmss](#input\_vmss) | VMSS 规格与注册到的 ADO agent pool 名前缀 | <pre>object({<br/>    name      = string<br/>    size      = string<br/>    username  = string<br/>    pool_name = string<br/>    count     = number<br/>  })</pre> | n/a | yes |
| <a name="input_vmss_resource_group_name"></a> [vmss\_resource\_group\_name](#input\_vmss\_resource\_group\_name) | VMSS 资源组名前缀，实际名字为 <前缀>-<environment> | `string` | `"rg-agents"` | no |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_identity_client_id"></a> [identity\_client\_id](#output\_identity\_client\_id) | VMSS 用户分配标识的 client id |
| <a name="output_identity_principal_id"></a> [identity\_principal\_id](#output\_identity\_principal\_id) | VMSS 用户分配标识的 principal id |
<!-- END_AUTOMATED_TF_DOCS_BLOCK -->