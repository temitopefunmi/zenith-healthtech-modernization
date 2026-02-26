variable "location" {
  description = "Region"
  type = string
}

variable "prefix" {
  description = "Prefix for resource names"
  type = string
}

variable "existing_resource_group" {
  description = "Name of existing resource group to use (optional)"
  type = string
}

variable "migrate_project_name" {
  description = "Name of the Migrate project to create"
  type = string
}

variable "admin_username" {
  description = "VM admin username"
  type = string
}

variable "admin_password" {
  description = "VM admin password" //use tfvars or env var for real deployment
  type = string
  sensitive = true
}

variable "subnet_mgmt" {
  description = "Management subnet for migrate appliance"
  type        = string
}

variable "subnet_jump" {
  description = "Subnet for jump host"
  type        = string
}

variable "private_ip_address" {
  description = "Static private IP address for the appliance VM"
  type        = string
}