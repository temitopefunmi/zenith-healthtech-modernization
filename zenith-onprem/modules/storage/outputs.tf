output "install_sql_url" {
  value = azurerm_storage_blob.install_sql.url
}

output "enable_iis_url" {
  value = azurerm_storage_blob.enable_iis.url
}

output "install_sql_linux_url" {
  value = azurerm_storage_blob.install_sql_linux.url
}

output "deploy_app_url" {
  value = azurerm_storage_blob.deploy_app.url
}

output "web_config_url" {
  value = azurerm_storage_blob.web_config.url
}

output "wrapper_url" {
  value = azurerm_storage_blob.wrapper.url
}

output "storage_account_id" {
  value = azurerm_storage_account.sa.id
}

output "storage_account_name" {
  value = azurerm_storage_account.sa.name
}