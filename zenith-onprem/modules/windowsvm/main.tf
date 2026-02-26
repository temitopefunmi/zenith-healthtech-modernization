# ------------------------------------------------------------------
# Legacy VM
# ------------------------------------------------------------------
resource "azurerm_network_interface" "legacy_nic" {
  name                = "${var.prefix}-nic-legacy"
  location            = var.location
  resource_group_name = var.resource_group_name
  tags                = var.tags

  ip_configuration {
    name                          = "internal"
    subnet_id                     = var.legacy_subnet_id
    private_ip_address_allocation = "Static"
    private_ip_address            = var.legacy_private_ip
    # public_ip_address_id          = var.legacy_public_ip_id
  }
}

resource "azurerm_windows_virtual_machine" "legacy_vm" {
  name                  = "${var.prefix}-vm-legacy"
  location              = var.location
  resource_group_name   = var.resource_group_name
  size                  = var.legacy_vm_size
  admin_username        = var.admin_user
  admin_password        = var.admin_password
  network_interface_ids = [azurerm_network_interface.legacy_nic.id]
  tags                  = var.tags

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
    disk_size_gb         = 128
  }

  source_image_reference {
    publisher = "MicrosoftWindowsServer"
    offer     = "WindowsServer"
    sku       = "2016-Datacenter"
    version   = "latest"
  }

}

# ------------------------------------------------------------------
# ADS VM (domain controller)
# ------------------------------------------------------------------
resource "azurerm_network_interface" "dc_nic" {
  name                = "${var.prefix}-nic-dc"
  location            = var.location
  resource_group_name = var.resource_group_name
  tags                = var.tags  

  ip_configuration {
    name                          = "internal"
    subnet_id                     = var.dc_subnet_id
    private_ip_address_allocation = "Static"
    private_ip_address            = var.dc_private_ip
  }
}

resource "azurerm_windows_virtual_machine" "dc_vm" {
  name                  = "${var.prefix}-vm-dc"
  location              = var.location
  resource_group_name   = var.resource_group_name
  size                  = var.dc_vm_size
  admin_username        = var.admin_user
  admin_password        = var.admin_password
  network_interface_ids = [azurerm_network_interface.dc_nic.id]
  tags                  = var.tags

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
    disk_size_gb         = 128
  }

  source_image_reference {
    publisher = "MicrosoftWindowsServer"
    offer     = "WindowsServer"
    sku       = "2016-Datacenter"
    version   = "latest"
  }

}

# ----------------------------------------------------------------
# Jump VM (conditional)
# ------------------------------------------------------------------
resource "azurerm_network_interface" "jump_nic" {
  count               = var.jump_enable ? 1 : 0
  name                = "${var.prefix}-nic-jump"
  location            = var.location
  resource_group_name = var.resource_group_name
  tags                = var.tags

  ip_configuration {
    name                          = "public"
    subnet_id                     = var.jump_subnet_id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = var.jump_public_ip_id
  }
}

resource "azurerm_windows_virtual_machine" "jump_vm" {
  count                 = var.jump_enable ? 1 : 0
  name                  = "${var.prefix}-vm-jump"
  location              = var.location
  resource_group_name   = var.resource_group_name
  size                  = var.jump_sku
  admin_username        = var.admin_user
  admin_password        = var.admin_password
  network_interface_ids = [azurerm_network_interface.jump_nic[0].id]
  tags                  = var.tags

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
    disk_size_gb         = 128
  }

  source_image_reference {
    publisher = "MicrosoftWindowsServer"
    offer     = "WindowsServer"
    sku       = "2019-Datacenter"
    version   = "latest"
  }
}

# ----------------------------------------------------------------
# Custom Script Extensions
# ------------------------------------------------------------------

resource "azurerm_virtual_machine_extension" "legacy_init" {
  name                 = "legacy-init-script"
  virtual_machine_id   = azurerm_windows_virtual_machine.legacy_vm.id
  publisher            = "Microsoft.Compute"
  type                 = "CustomScriptExtension"
  type_handler_version = "1.10"

  settings = <<SETTINGS
{
  "fileUris": [
      "${var.web_config_url}",
      "${var.install_sql_url}",
      "${var.enable_iis_url}"
  ],
  "commandToExecute": "powershell -ExecutionPolicy Unrestricted -Command \"& .\\enable-iis.ps1\""

}
SETTINGS
  depends_on = [ var.storage_private_endpoint_id, var.storage_dns_link_id ]
}



