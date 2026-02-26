# ------------------------------------------------------------------
# Linux VM
# ------------------------------------------------------------------
resource "azurerm_network_interface" "linux_nic" {
  name                = "${var.prefix}-nic-linux"
  location            = var.location
  resource_group_name = var.resource_group_name
  tags                = var.tags

  ip_configuration {
    name                          = "internal"
    subnet_id                     = var.linux_subnet_id
    private_ip_address_allocation = "Static"
    private_ip_address            = var.linux_private_ip
    # public_ip_address_id          = var.linux_public_ip_id
  }
}

resource "azurerm_linux_virtual_machine" "linux_vm" {
  name                  = "${var.prefix}-vm-linux"
  location              = var.location
  resource_group_name   = var.resource_group_name
  size                  = var.linux_vm_size
  admin_username        = var.admin_user
  network_interface_ids = [azurerm_network_interface.linux_nic.id]
  tags                  = var.tags
  
  admin_ssh_key {
    username   = var.admin_user
    public_key = file(var.ssh_public_key_path)
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
    disk_size_gb         = 64
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-focal"
    sku       = "20_04-lts"
    version   = "latest"
  }


}

# ------------------------------------------------------------------
# Custom Script Extension
# ------------------------------------------------------------------
resource "azurerm_virtual_machine_extension" "linux_init" {
  name                 = "linux-init-script"
  virtual_machine_id   = azurerm_linux_virtual_machine.linux_vm.id
  publisher            = "Microsoft.Azure.Extensions"
  type                 = "CustomScript"
  type_handler_version = "2.1"

  settings = <<SETTINGS
{
  "fileUris": [
    "${var.install_sql_linux_url}",
    "${var.deploy_app_url}",
    "${var.wrapper_url}"
  ],
  "commandToExecute": "bash ./wrapper.sh ${var.sql_sa_password}"
}
SETTINGS
  depends_on = [ var.storage_private_endpoint_id, var.storage_dns_link_id ]
}

