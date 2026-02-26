locals {
  tags = {
    project = "zenith-onprem-sim"
    owner   = "zenith"
  }
}

# ------------------------------------------------------------------
# Resource Group
# ------------------------------------------------------------------
resource "azurerm_resource_group" "rg" {
  name     = var.rg_name
  location = var.location
  tags     = local.tags
}

# ------------------------------------------------------------------
# Call Storage module
# ------------------------------------------------------------------
module "storage" {
  source              = "./modules/storage"
  prefix              = var.prefix
  location            = var.location
  resource_group_name = azurerm_resource_group.rg.name
  tags                = local.tags

  install_sql_path       = "${path.root}/scripts/install-sql.ps1"
  enable_iis_path        = "${path.root}/scripts/enable-iis.ps1"
  install_nodejs_path    = "${path.root}/scripts/install-nodejs.sh"
  install_sql_linux_path = "${path.root}/scripts/install-sql-linux.sh"
  deploy_app_path        = "${path.root}/scripts/deploy-app.sh"
  wrapper_path           = "${path.root}/scripts/wrapper.sh"

  web_config_path        = local_file.web_config.filename
  node_config_path       = local_file.node_config.filename  
}

# --------------------------------------------------
# Call Networking module
# --------------------------------------------------
module "networking" {
  source              = "./modules/networking"
  prefix              = var.prefix
  location            = var.location
  resource_group_name = azurerm_resource_group.rg.name
  vnet_cidr           = var.vnet_cidr
  subnet_core         = var.subnet_core
  subnet_jump         = var.subnet_jump
  jump_enable         = var.jump_enable
  storage_account_id  = module.storage.storage_account_id
  storage_account_name= module.storage.storage_account_name
  client_ip           = var.client_ip
  tags                = local.tags   
}

# ------------------------------------------------------------------
# Call Windows VM module
# ------------------------------------------------------------------
module "windows_vm" {
  source              = "./modules/windowsvm"
  prefix              = var.prefix
  location            = var.location
  resource_group_name = azurerm_resource_group.rg.name
  tags                = local.tags

  # Networking inputs
  legacy_subnet_id    = module.networking.subnet_core_id
  legacy_private_ip   = var.legacy_private_ip
  legacy_vm_size      = var.legacy_vm_size
  dc_subnet_id      = module.networking.subnet_core_id
  dc_private_ip      = var.dc_private_ip
  dc_vm_size         = var.dc_vm_size
  jump_enable        = var.jump_enable
  jump_subnet_id     = module.networking.subnet_jump_id
  jump_public_ip_id  = module.networking.jump_pip_id
  jump_sku           = var.jump_sku

  admin_user         = var.admin_user
  admin_password     = var.admin_password
  
  # Pass storage private endpoint IDs into module
  storage_private_endpoint_id = module.networking.storage_private_endpoint_id
  storage_dns_link_id         = module.networking.storage_dns_link_id

  # Pass storage blob URLs into module
  install_sql_url       = module.storage.install_sql_url
  enable_iis_url        = module.storage.enable_iis_url
  web_config_url  = module.storage.web_config_url
}

# ------------------------------------------------------------------
# Call Linux VM module
# ------------------------------------------------------------------
module "linux_vm" {
  source              = "./modules/linuxvm"
  prefix              = var.prefix
  location            = var.location
  resource_group_name = azurerm_resource_group.rg.name
  tags                = local.tags

  linux_subnet_id     = module.networking.subnet_core_id
  linux_private_ip    = var.linux_private_ip
  linux_vm_size       = var.linux_vm_size

  admin_user          = var.admin_user
  ssh_public_key_path = var.ssh_public_key_path

  # Pass storage private endpoint IDs into module
  storage_private_endpoint_id = module.networking.storage_private_endpoint_id
  storage_dns_link_id         = module.networking.storage_dns_link_id

  install_sql_linux_url = module.storage.install_sql_linux_url
  deploy_app_url        = module.storage.deploy_app_url
  wrapper_url    = module.storage.wrapper_url

  sql_sa_password     = var.sql_sa_password
  app_repo_url        = var.app_repo_url

}

# ------------------------------------------------------------------
# Call IIS web config template
# ------------------------------------------------------------------
resource "local_file" "web_config" {
  content  = templatefile("${path.module}/web.config.tpl", {
    win_sql_ip      = var.legacy_private_ip
    linux_sql_ip    = var.linux_private_ip
    sql_sa_password = var.sql_sa_password
  })
  filename = "${path.module}/web.config"
}

# ------------------------------------------------------------------
# Call Node.js config template
# ------------------------------------------------------------------
resource "local_file" "node_config" {
  content  = templatefile("${path.module}/config.json.tpl", {
    win_sql_ip        = var.legacy_private_ip
    win_sql_password  = var.win_sql_password
    linux_sql_ip      = var.linux_private_ip
    sql_sa_password   = var.sql_sa_password
    app_repo_url      = var.app_repo_url
  })
  filename = "${path.module}/config.json"
  
}

