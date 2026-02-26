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

variable "install_sql_path" { type = string }
variable "enable_iis_path" { type = string }
variable "install_nodejs_path" { type = string }
variable "install_sql_linux_path" { type = string }  
variable "deploy_app_path" { type = string }
variable "web_config_path" {
  description = "Path to the generated web.config file"
  type        = string
}
variable "wrapper_path" {
  description = "Path to the wrapper.sh script"
  type        = string
}

variable "node_config_path" {
  description = "Path to the generated config.json file"
  type        = string
}
