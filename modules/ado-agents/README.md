# ado-agents

One set of agents per environment: resource group, VMSS, user assigned identity, role
assignments, and the CustomScript extension that registers instances into
`<agent_pool_name>-<environment>`. On boot an instance reads the PAT from Key Vault, runs
`config.sh --unattended` and starts the agent service.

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
| [azurerm_resource_group.rg_vmss](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/resource_group) | resource |
| [azurerm_role_assignment.image_gallery_vmss_role_assignment_uai](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/role_assignment) | resource |
| [azurerm_role_assignment.kv_vmss_role_assignment_uai](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/role_assignment) | resource |
| [azurerm_role_assignment.sa_vmss_role_assignment_uai](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/role_assignment) | resource |
| [azurerm_user_assigned_identity.uai_vmss](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/user_assigned_identity) | resource |
| [azurerm_virtual_machine_scale_set_extension.extension_vmss](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/virtual_machine_scale_set_extension) | resource |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_admin_ssh_public_key"></a> [admin\_ssh\_public\_key](#input\_admin\_ssh\_public\_key) | SSH public key injected into the instances (OpenSSH format); null injects nothing | `string` | `null` | no |
| <a name="input_ado_organization_url"></a> [ado\_organization\_url](#input\_ado\_organization\_url) | Azure DevOps organization URL, for example https://dev.azure.com/myorg | `string` | n/a | yes |
| <a name="input_agent_storage"></a> [agent\_storage](#input\_agent\_storage) | Storage account and container that hold install.sh | <pre>object({<br/>    id             = string<br/>    name           = string<br/>    container_name = string<br/>  })</pre> | n/a | yes |
| <a name="input_default_tags"></a> [default\_tags](#input\_default\_tags) | Default tags | `map(string)` | `{}` | no |
| <a name="input_encryption_at_host_enabled"></a> [encryption\_at\_host\_enabled](#input\_encryption\_at\_host\_enabled) | Whether to enable encryption at host; the subscription needs the EncryptionAtHost feature registered | `bool` | `true` | no |
| <a name="input_environment"></a> [environment](#input\_environment) | Environment suffix used in resource names and the ADO agent pool name | `string` | `"dev"` | no |
| <a name="input_image_gallery_id"></a> [image\_gallery\_id](#input\_image\_gallery\_id) | Shared Image Gallery resource id, the scope of the role assignment that lets the VMSS identity read images | `string` | n/a | yes |
| <a name="input_key_vault"></a> [key\_vault](#input\_key\_vault) | Key Vault that holds the ADO PAT | <pre>object({<br/>    id          = string<br/>    name        = string<br/>    secret_name = string<br/>  })</pre> | n/a | yes |
| <a name="input_location"></a> [location](#input\_location) | Region for the resources | `string` | `"chinanorth3"` | no |
| <a name="input_source_image_id"></a> [source\_image\_id](#input\_source\_image\_id) | Shared Image Gallery image definition id; always resolves to the latest version | `string` | n/a | yes |
| <a name="input_subnet_id"></a> [subnet\_id](#input\_subnet\_id) | Subnet id for the VMSS network interface | `string` | n/a | yes |
| <a name="input_vmss"></a> [vmss](#input\_vmss) | VMSS size and the ADO agent pool name prefix the instances register into | <pre>object({<br/>    name      = string<br/>    size      = string<br/>    username  = string<br/>    pool_name = string<br/>    count     = number<br/>  })</pre> | n/a | yes |
| <a name="input_vmss_resource_group_name"></a> [vmss\_resource\_group\_name](#input\_vmss\_resource\_group\_name) | VMSS resource group name prefix; the real name is <prefix>-<environment> | `string` | `"rg-agents"` | no |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_identity_client_id"></a> [identity\_client\_id](#output\_identity\_client\_id) | Client id of the VMSS user assigned identity |
| <a name="output_identity_principal_id"></a> [identity\_principal\_id](#output\_identity\_principal\_id) | Principal id of the VMSS user assigned identity |
<!-- END_AUTOMATED_TF_DOCS_BLOCK -->