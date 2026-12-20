variable "gallery_name" {
  type        = string
  description = "Shared Image Gallery 名称"
}

variable "gallery_rg_name" {
  type        = string
  description = "Shared Image Gallery 所在资源组名称"
}

variable "location" {
  type        = string
  description = "资源所在区域"
  default     = "chinanorth3"
}

variable "description" {
  type        = string
  description = "Shared Image Gallery 描述"
  default     = "Shared Image Gallery for devops agent pool images"
}

variable "default_tags" {
  type        = map(string)
  description = "默认标签"
  default     = {}
}
