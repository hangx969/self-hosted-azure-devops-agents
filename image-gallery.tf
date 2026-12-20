module "shared_image_gallery" {
  source          = "./modules/shared-image-gallery"
  gallery_name    = var.image_gallery.name
  gallery_rg_name = var.image_gallery.resource_group_name
  location        = var.location
  default_tags    = var.default_tags
}
