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

variable "ssh_public_key_path" {
  description = "Path to the SSH public key file"
  type        = string
}

# Legacy VM
variable "linux_subnet_id" {
  description = "Subnet ID for linux VM NIC"
  type        = string
}

variable "linux_private_ip" {
  description = "Static private IP for linux VM"
  type        = string
}
variable "linux_vm_size" {
  description = "VM size for linux VM"
  type        = string
}

variable "sql_sa_password" {
  type        = string
  sensitive   = true
}

variable "app_repo_url" {
  description = "GitHub repo URL for Node.js app"
  type        = string
}


# Script blob URLs
variable "deploy_app_url" { type = string }
variable "install_sql_linux_url" { type = string }
variable "wrapper_url" { type = string }

variable "storage_private_endpoint_id" {
  type = string
}

variable "storage_dns_link_id" {
  type = string
}

