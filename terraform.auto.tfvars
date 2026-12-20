# Terraform 自动加载 *.auto.tfvars，本文件随仓库提交。
# 其余变量都有默认值，见 variables.tf。

tenant_id       = "00000000-0000-0000-0000-000000000000"
subscription_id = "00000000-0000-0000-0000-000000000000"

# 被授予 Key Vault Administrator 与 Storage Blob Data Owner 的主体 object id（管理员账号或 SPN）
admin_principal_ids = []

default_tags = {
  "created-by"  = "terraform"
  "devops-repo" = "self-hosted-azure-devops-agents"
}

# Azure DevOps 组织 URL，实例启动时用它注册 agent
agent_runtime = {
  organization_url = "https://dev.azure.com/myorg"

  # 存放 ADO PAT 的 Key Vault 与存放 install.sh 的存储账号，名称在全局命名空间里唯一
  key_vault = {
    name = "kv-agents"
  }
  storage = {
    name = "saagents"
  }
}

# 需要覆盖默认值时取消注释。
#
# image_gallery = {
#   name                      = "shared_image_gallery_cn3"
#   resource_group_name       = "rg-shared-image-gallery-chinanorth3"
#   image_definition_name     = "Ubuntu_2204_ADOagent_gen2"
#   build_resource_group_name = "rg-image-build-chinanorth3"
#   build_identity_name       = "uai-image"
# }
#
# network = {
#   vnet = {
#     resource_group_name  = "rg-agents"
#     virtual_network_name = "vnet-agents"
#   }
#   subnets = {
#     agents_dev  = { name = "snet-agents-dev", address_prefixes = ["10.0.0.0/28"] }
#     agents_prod = { name = "snet-agents-prod", address_prefixes = ["10.0.0.16/28"] }
#     pe          = { name = "snet-agents-pe", address_prefixes = ["10.0.0.32/28"] }
#     image_build = { name = "snet-image-build", address_prefixes = ["10.0.0.48/28"] }
#   }
#   ssh_source_cidrs = ["10.0.0.0/8"]
# }
#
# 注入 VMSS 的 SSH 公钥（OpenSSH 格式）；留空则不注入，实例没有 SSH 登录路径。
# environments 是必填项，覆盖时必须一起给出。
# agent_pools = {
#   admin_ssh_public_key = "ssh-ed25519 AAAA..."
#   environments = {
#     dev  = { resource_group_name = "rg-agents", name = "vmss-agents", pool_name = "pool_agents" }
#     prod = { resource_group_name = "rg-agents", name = "vmss-agents", pool_name = "pool_agents" }
#   }
# }
