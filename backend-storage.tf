# 预留的 state 存储账号。流水线当前使用的 backend（satfstate / satfstateagents）是已存在的
# 存储账号，不由本模块创建；本模块创建的是给后续把 state 迁到自管存储用的目标账号。
module "storage-backend" {
  source                     = "./modules/storage_account"
  name                       = var.backend_sa_name
  resource_group_name        = module.shared_image_gallery.resource_group_name
  location                   = var.location
  private_endpoint_subnet_id = module.networking-vmss-pe.subnet_id
  principal_ids              = var.admin_principal_ids
  default_tags               = var.default_tags
}
