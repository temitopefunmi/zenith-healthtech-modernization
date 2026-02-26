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

variable "admin_user" {
  description = "Admin username"
  type        = string
}

variable "admin_password" {
  description = "Admin password"
  type        = string
  sensitive   = true
}

# Legacy VM
variable "legacy_subnet_id" {
  description = "Subnet ID for legacy VM NIC"
  type        = string
}

variable "legacy_private_ip" {
  description = "Static private IP for legacy VM"
  type        = string
}
variable "legacy_vm_size" {
  description = "VM size for legacy VM"
  type        = string
}

# ADS VM (domain controller)
variable "dc_subnet_id" {
  description = "Subnet ID for ADS VM NIC"
  type        = string
}
variable "dc_private_ip" {
  description = "Static private IP for ADS VM"
  type        = string
}
variable "dc_vm_size" {
  description = "VM size for ADS VM"    
  type        = string
}

# Jump VM
variable "jump_enable" {
  description = "Provision a jump host with public IP for RDP"
  type        = bool
}
variable "jump_subnet_id" {
  description = "Subnet ID for jump VM NIC"
  type        = string
}
variable "jump_public_ip_id" {
  description = "Public IP ID for jump VM"
  type        = string
}
variable "jump_sku" {
  description = "VM size for jump host"
  type        = string
}

variable "install_sql_url"       { type = string }
variable "enable_iis_url"        { type = string }
variable "web_config_url"        { type = string }


variable "storage_private_endpoint_id" {
  type = string
}

variable "storage_dns_link_id" {
  type = string
}

