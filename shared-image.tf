module "shared_images" {
  source                      = "./modules/shared-images"
  image_definition_name       = var.image_gallery.image_definition_name
  build_resource_group_name   = var.image_gallery.build_resource_group_name
  uai_name                    = var.image_gallery.build_identity_name
  gallery_name                = module.shared_image_gallery.gallery_name
  gallery_id                  = module.shared_image_gallery.gallery_id
  gallery_resource_group_name = module.shared_image_gallery.resource_group_name
  vnet                        = var.network.vnet
  subnet                      = var.network.subnets["image_build"]
  location                    = var.location
  default_tags                = var.default_tags
}
