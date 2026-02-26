locals {
  tags = {
    project = "zenith-migrate"
    owner   = "zenith"
  }
}

# --------------------
# Resource Group
# -------------------
resource "azurerm_resource_group" "migrate" {
  name     = "rg-migrate"
  location = var.location
  tags     = local.tags
}

# ------------------
# Networking
# ------------------
data "azurerm_virtual_network" "existing_vnet" {
  name                = "${var.prefix}-vnet-onprem"
  resource_group_name = var.existing_resource_group
}

resource "azurerm_subnet" "subnet_mgmt" {
  name                 = "${var.prefix}-onprem-mgmt"
  resource_group_name  = var.existing_resource_group
  virtual_network_name = data.azurerm_virtual_network.existing_vnet.name
  address_prefixes     = [var.subnet_mgmt]  
}

resource "azurerm_network_interface" "nic" {
  name                = "${var.prefix}-appliance-nic"
  location            = azurerm_resource_group.migrate.location
  resource_group_name = azurerm_resource_group.migrate.name

  ip_configuration {
    name                          = "primary"
    subnet_id                     = azurerm_subnet.subnet_mgmt.id
    private_ip_address_allocation = "Static"
    private_ip_address            = var.private_ip_address
  }
}

# ------------------
# Appliance VM
# ------------------
resource "azurerm_windows_virtual_machine" "appliance" {
  name                  = "${var.prefix}-appliance"
  location              = var.location
  resource_group_name   = azurerm_resource_group.migrate.name
  size                  = "Standard_D2s_v3"
  admin_username        = var.admin_username
  admin_password        = var.admin_password
  network_interface_ids = [azurerm_network_interface.nic.id]
  tags                  = local.tags

  os_disk {
    name                 = "${var.prefix}-appliance-osdisk"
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

  patch_mode = "AutomaticByOS"
}

# -----------------
# Log Analytics Workspace
# ------------------
resource "azurerm_log_analytics_workspace" "zht_workspace" {
  name                = "${var.prefix}-law"
  location            = azurerm_resource_group.migrate.location
  resource_group_name = azurerm_resource_group.migrate.name
  sku                 = "PerGB2018"
  retention_in_days   = 30
  tags                = local.tags  
}

# ------------------
# Migrate project (via external script)
# ------------------
resource "null_resource" "migrate_project" {
  triggers = {
    rg         = azurerm_resource_group.migrate.name   
    location   = var.location
    project    = var.migrate_project_name
    always_run = timestamp()   # forces re-run on each apply
  }

  provisioner "local-exec" {
    command     = "${path.module}/scripts/deploy-migrate-project.sh ${azurerm_resource_group.migrate.name} ${var.location} ${var.migrate_project_name}"
    interpreter = ["/bin/bash", "-c"]
  }
}

# ------------------
# Network Security Group
# ------------------
resource "azurerm_network_security_group" "nsg_mgmt" {
  name                = "${var.prefix}-mgmt-nsg"
  location            = azurerm_resource_group.migrate.location
  resource_group_name = azurerm_resource_group.migrate.name
  tags                = local.tags

  security_rule {
    name                       = "AllowRDP"
    priority                   = 1001
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "3389"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }
  security_rule {
    name                       = "AllowHTTPS-Outbound"
    priority                   = 1002
    direction                  = "Outbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "443"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }
  security_rule {
    name                      = "AllowRDP-from-jump"
    priority                  = 1003
    direction                 = "Inbound"
    access                    = "Allow"
    protocol                  = "Tcp"
    source_port_range         = "*"
    destination_port_range    = "3389"
    source_address_prefix     = var.subnet_jump
    destination_address_prefix = "*"
  }
}

resource "azurerm_network_interface_security_group_association" "nic_nsg_assoc" {
  network_interface_id      = azurerm_network_interface.nic.id
  network_security_group_id = azurerm_network_security_group.nsg_mgmt.id
}