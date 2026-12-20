module "shared_image_gallery" {
  source          = "./modules/shared_image_gallery"
  gallery_name    = var.gallery_name
  gallery_rg_name = var.gallery_resource_group_name
  location        = var.location
  default_tags    = var.default_tags
}
