variable "vnet" {
  type = object({
    resource_group_name  = string
    virtual_network_name = string
  })
  description = "子网所在的已有 VNet"
}

variable "subnet" {
  type = object({
    name             = string
    address_prefixes = list(string)
  })
  description = "要创建的子网"
}

variable "location" {
  type        = string
  description = "资源所在区域"
  default     = "chinanorth3"
}

variable "ssh_source_cidrs" {
  type        = list(string)
  description = "允许 SSH 入站的来源网段；空列表表示不创建 SSH 规则"
  default     = []
}

variable "default_tags" {
  type        = map(string)
  description = "默认标签"
  default     = {}
}
