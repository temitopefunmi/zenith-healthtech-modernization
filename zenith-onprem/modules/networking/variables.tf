variable "prefix" {
  description = "Naming prefix for resources"
  type        = string
}

variable "location" {
  description = "Azure region"
  type        = string
}

variable "resource_group_name" {
  description = "Resource group name"
  type        = string
}

variable "tags" {
  description = "Tags to apply to resources"
  type        = map(string)
}

variable "vnet_cidr" {
  description = "CIDR for VNet"
  type        = string
}

variable "subnet_core" {
  description = "CIDR for core subnet"
  type        = string
}

variable "subnet_jump" {
  description = "CIDR for jump subnet"
  type        = string
}

variable "jump_enable" {
  description = "Enable jump subnet and host"
  type        = bool
}

variable "storage_account_id" {
  type = string
}

variable "storage_account_name" {
  type = string
}

variable "client_ip" {
  description = "Public IP of the machine running Terraform"
  type        = string
}