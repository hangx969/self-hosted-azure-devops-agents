variable "image_definition_name" {
  type        = string
  description = "Image definition name; Packer has to publish image versions under the same name"
}

variable "gallery_name" {
  type        = string
  description = "Name of the Shared Image Gallery that owns the image definition"
}

variable "gallery_id" {
  type        = string
  description = "Shared Image Gallery resource id, the scope of the role assignment for the build identity"
}

variable "gallery_resource_group_name" {
  type        = string
  description = "Resource group of the Shared Image Gallery"
}

variable "build_resource_group_name" {
  type        = string
  description = "Resource group for Packer's temporary build VM"
}

variable "uai_name" {
  type        = string
  description = "Name of the user assigned identity used for the image build"
}

variable "vnet" {
  type = object({
    resource_group_name  = string
    virtual_network_name = string
  })
  description = "The existing VNet the image build subnet lives in"
}

variable "subnet" {
  type = object({
    name             = string
    address_prefixes = list(string)
  })
  description = "Image build subnet"
}

variable "location" {
  type        = string
  description = "Region for the resources"
  default     = "chinanorth3"
}

variable "default_tags" {
  type        = map(string)
  description = "Default tags"
  default     = {}
}
