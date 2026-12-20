variable "name" {
  type        = string
  description = "存储账号名称（全局唯一命名空间）"
}

variable "resource_group_name" {
  type        = string
  description = "存储账号所在资源组"
}

variable "location" {
  type        = string
  description = "资源所在区域"
  default     = "chinanorth3"
}

variable "private_endpoint_subnet_id" {
  type        = string
  description = "私有终结点所在子网 ID"
}

variable "principal_ids" {
  type        = list(string)
  description = "被授予 Storage Blob Data Owner 的主体 object id"
  default     = []
}

variable "default_tags" {
  type        = map(string)
  description = "默认标签"
  default     = {}
}
