variable "image_definition_name" {
  type        = string
  description = "镜像定义名称，Packer 发布镜像版本时必须使用同一个名字"
}

variable "gallery_name" {
  type        = string
  description = "镜像定义所属的 Shared Image Gallery 名称"
}

variable "gallery_id" {
  type        = string
  description = "Shared Image Gallery 资源 ID，作为构建用标识的角色授权范围"
}

variable "gallery_resource_group_name" {
  type        = string
  description = "Shared Image Gallery 所在资源组名称"
}

variable "build_resource_group_name" {
  type        = string
  description = "Packer 构建临时 VM 所在的资源组名称"
}

variable "uai_name" {
  type        = string
  description = "镜像构建用用户分配标识名称"
}

variable "vnet" {
  type = object({
    resource_group_name  = string
    virtual_network_name = string
  })
  description = "镜像构建子网所在的已有 VNet"
}

variable "subnet" {
  type = object({
    name             = string
    address_prefixes = list(string)
  })
  description = "镜像构建子网"
}

variable "location" {
  type        = string
  description = "资源所在区域"
  default     = "chinanorth3"
}

variable "default_tags" {
  type        = map(string)
  description = "默认标签"
  default     = {}
}
