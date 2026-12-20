module "shared_image" {
  source                      = "./modules/shared_images"
  image_definition_name       = var.image_definition_name
  build_resource_group_name   = var.image_build_resource_group_name
  uai_name                    = var.image_build_identity_name
  gallery_name                = module.shared_image_gallery.gallery_name
  gallery_id                  = module.shared_image_gallery.gallery_id
  gallery_resource_group_name = module.shared_image_gallery.resource_group_name
  vnet                        = var.vnet
  subnet                      = var.subnets["image_build"]
  location                    = var.location
  default_tags                = var.default_tags
}
