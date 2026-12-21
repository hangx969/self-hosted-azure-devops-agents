variable "gallery_name" {
  type        = string
  description = "Shared Image Gallery name"
}

variable "gallery_rg_name" {
  type        = string
  description = "Resource group of the Shared Image Gallery"
}

variable "location" {
  type        = string
  description = "Region for the resources"
  default     = "chinanorth3"
}

variable "description" {
  type        = string
  description = "Shared Image Gallery description"
  default     = "Shared Image Gallery for devops agent pool images"
}

variable "default_tags" {
  type        = map(string)
  description = "Default tags"
  default     = {}
}
