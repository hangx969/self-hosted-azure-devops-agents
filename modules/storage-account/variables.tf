variable "name" {
  type        = string
  description = "Storage account name (unique in the global namespace)"
}

variable "resource_group_name" {
  type        = string
  description = "Resource group the storage account lives in"
}

variable "location" {
  type        = string
  description = "Region for the resources"
  default     = "chinanorth3"
}

variable "private_endpoint_subnet_id" {
  type        = string
  description = "Subnet id for the private endpoint"
}

variable "principal_ids" {
  type        = list(string)
  description = "Object ids of the principals granted Storage Blob Data Owner"
  default     = []
}

variable "default_tags" {
  type        = map(string)
  description = "Default tags"
  default     = {}
}
