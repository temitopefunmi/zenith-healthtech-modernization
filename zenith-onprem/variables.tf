variable "location" {
  description = "Region"
  type = string
}

variable "prefix" {
  description = "Naming prefix for resources"
  type = string
}

variable "rg_name" {
  description = "Name of Resource Group"
  type = string
}

variable "vnet_cidr" {
  description = "VNet CIDR"
  type        = string
}

variable "subnet_core" {
  description = "Core subnet for legacy server"
  type = string
}

variable "subnet_jump" {
  description = "Subnet for jump host"
  type        = string
}

variable "admin_user" {
  description = "VM admin username"
  type = string
}

variable "admin_password" {
  description = "VM admin password" //use tfvars or env var for real deployment
  type = string
  sensitive = true
}

variable "ssh_public_key_path" {
  description = "Path to the SSH public key file"
  type        = string
}

variable "sql_sa_password" {
  description = "SA password for SQL Server on Linux"
  type        = string
  sensitive   = true
}

variable "win_sql_password" {
  description = "SA password for SQL Server on Windows"
  type        = string
  sensitive   = true
}

variable "legacy_private_ip" {
  description = "Static private IP for legacy server"
  type = string
}

variable "legacy_vm_size" {
  description = "VM size for legacy server"
  type = string
}

variable "dc_private_ip" {
  description = "Static private IP for AD DS server"
  type = string
}

variable "dc_vm_size" {
  description = "VM size for AD DS server"
  type = string
}

variable "file_server_private_ip" {
  description = "Reserved for future if you decide to split file server"
  type = string
  default = "10.10.1.11"
}

variable "linux_private_ip" {
  description = "Private IP for linux VM"
  type = string
}

variable "linux_vm_size" {
  description = "VM size for linux VM"
  type = string
}


variable "jump_enable" {
  description = "Provision a jump host with public IP for RDP (true/false). Set false to avoid public IPs."
  type        = bool
  default     = true
}

variable "jump_sku" {
  description = "VM size for jump host"
  type        = string
}

variable "app_repo_url" {
  description = "GitHub repo URL for Node.js app"
  type        = string
}

variable "client_ip" {
  description = "Public IP of the machine running Terraform"
  type        = string
}
