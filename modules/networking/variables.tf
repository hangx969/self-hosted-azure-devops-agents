variable "vnet" {
  type = object({
    resource_group_name  = string
    virtual_network_name = string
  })
  description = "The existing VNet the subnet lives in"
}

variable "subnet" {
  type = object({
    name             = string
    address_prefixes = list(string)
  })
  description = "The subnet to create"
}

variable "location" {
  type        = string
  description = "Region for the resources"
  default     = "chinanorth3"
}

variable "ssh_source_cidrs" {
  type        = list(string)
  description = "Source ranges allowed to SSH in; an empty list creates no SSH rule"
  default     = []
}

variable "default_tags" {
  type        = map(string)
  description = "Default tags"
  default     = {}
}
