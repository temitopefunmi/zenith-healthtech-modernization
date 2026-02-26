# ------------------------------------------------------------------
# Storage Account + Script Blobs
# ------------------------------------------------------------------
resource "random_string" "suffix" { 
  length  = 4
  upper   = false
  numeric = true
  special = false
}

resource "azurerm_storage_account" "sa" {
  name                     = lower("${var.prefix}sa${random_string.suffix.result}")
  resource_group_name      = var.resource_group_name
  location                 = var.location
  account_tier             = "Standard"
  account_replication_type = "LRS"
  tags                     = var.tags
}

resource "azurerm_storage_container" "labfiles" {
  name                  = "labfiles"
  storage_account_id    = azurerm_storage_account.sa.id
  container_access_type = "blob"
}

resource "azurerm_storage_blob" "install_sql" {
  name                   = "install-sql.ps1"
  storage_account_name   = azurerm_storage_account.sa.name
  storage_container_name = azurerm_storage_container.labfiles.name
  type                   = "Block"
  source                 = var.install_sql_path
}

resource "azurerm_storage_blob" "enable_iis" {
  name                   = "enable-iis.ps1"
  storage_account_name   = azurerm_storage_account.sa.name
  storage_container_name = azurerm_storage_container.labfiles.name
  type                   = "Block"
  source                 = var.enable_iis_path
}

resource "azurerm_storage_blob" "wrapper" {
  name                   = "wrapper.sh"
  storage_account_name   = azurerm_storage_account.sa.name
  storage_container_name = azurerm_storage_container.labfiles.name
  type                   = "Block"
  source                 = var.wrapper_path
}

resource "azurerm_storage_blob" "install_sql_linux" {
  name                   = "install-sql-linux.sh"
  storage_account_name   = azurerm_storage_account.sa.name
  storage_container_name = azurerm_storage_container.labfiles.name
  type                   = "Block"
  source                 = var.install_sql_linux_path
}

resource "azurerm_storage_blob" "deploy_app" {
  name                   = "deploy-app.sh"
  storage_account_name   = azurerm_storage_account.sa.name
  storage_container_name = azurerm_storage_container.labfiles.name
  type                   = "Block"
  source                 = var.deploy_app_path
}

resource "azurerm_storage_blob" "web_config" {
  name                   = "web.config"
  storage_account_name   = azurerm_storage_account.sa.name
  storage_container_name = azurerm_storage_container.labfiles.name
  type                   = "Block"
  source                 = var.web_config_path
}

resource "azurerm_storage_blob" "node_config" {
  name                   = "config.json"
  storage_account_name   = azurerm_storage_account.sa.name
  storage_container_name = azurerm_storage_container.labfiles.name
  type                   = "Block"
  source                 = var.node_config_path
}