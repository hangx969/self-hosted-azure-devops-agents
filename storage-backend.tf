# Reserved state storage account. The backend the pipelines use today (satfstateagents)
# already exists and is not created here; this module creates the target account for
# moving the state to self-managed storage later.
module "storage_backend" {
  source                     = "./modules/storage-account"
  name                       = var.state_storage.account_name
  resource_group_name        = module.shared_image_gallery.resource_group_name
  location                   = var.location
  private_endpoint_subnet_id = module.networking_pe.subnet_id
  principal_ids              = var.admin_principal_ids
  default_tags               = var.default_tags
}
