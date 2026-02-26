# ------------------------------------------------------------------
# Virtual Network & Subnets
# ------------------------------------------------------------------
resource "azurerm_virtual_network" "vnet" {
  name                = "${var.prefix}-vnet-onprem"
  location            = var.location
  resource_group_name = var.resource_group_name
  address_space       = [var.vnet_cidr]
  tags                = var.tags
}

resource "azurerm_subnet" "core" {
  name                 = "subnet-onprem-core"
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.vnet.name
  address_prefixes     = [var.subnet_core]
  service_endpoints = ["Microsoft.Storage"]
}

resource "azurerm_subnet" "jump" {
  count                = var.jump_enable ? 1 : 0
  name                 = "subnet-jump"
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.vnet.name
  address_prefixes     = [var.subnet_jump]
}

# ------------------------------------------------------------------
# Network Security Groups
# ------------------------------------------------------------------
resource "azurerm_network_security_group" "nsg_core" {
  name                = "${var.prefix}-nsg-core"
  location            = var.location
  resource_group_name = var.resource_group_name
  tags                = var.tags

  # Allow RDP/SSH from jump subnet
  security_rule {
    name                       = "Allow-RDP-from-Jump"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*" 
    destination_port_range     = "3389"
    source_address_prefix      = var.jump_enable ? azurerm_subnet.jump[0].address_prefixes[0] : "*"
    destination_address_prefix = "*"
  }

  security_rule {
    name                       = "Allow-SSH-from-Jump"
    priority                   = 110
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*" 
    destination_port_range     = "22"
    source_address_prefix      = var.jump_enable ? azurerm_subnet.jump[0].address_prefixes[0] : "*"
    destination_address_prefix = "*"
  }

  # Allow App traffic from jump
  security_rule {
    name                       = "Allow-App-from-Jump"
    priority                   = 140
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*" 
    destination_port_range     = "3000"
    source_address_prefix      = var.jump_enable ? azurerm_subnet.jump[0].address_prefixes[0] : "*"
    destination_address_prefix = "*"
  }

  # Allow outbound HTTPS
  security_rule {
    name                       = "Allow-Outbound-HTTPS"
    priority                   = 150
    direction                  = "Outbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*" 
    destination_port_range     = "443"
    source_address_prefix      = "*"
    destination_address_prefix = "Internet"
  }
}

resource "azurerm_network_security_group" "nsg_jump" {
  count               = var.jump_enable ? 1 : 0
  name                = "${var.prefix}-nsg-jump"
  location            = var.location
  resource_group_name = var.resource_group_name
  tags                = var.tags

  security_rule {
    name                       = "Allow-RDP-from-IP"
    priority                   = 160
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*" 
    destination_port_range     = "3389"
    source_address_prefix      = var.client_ip
    destination_address_prefix = var.jump_enable ? azurerm_subnet.jump[0].address_prefixes[0] : "None"
  }
}

# ------------------------------------------------------------------
# NSG Associations
# ------------------------------------------------------------------
resource "azurerm_subnet_network_security_group_association" "core_assoc" {
  subnet_id                 = azurerm_subnet.core.id
  network_security_group_id = azurerm_network_security_group.nsg_core.id
}

resource "azurerm_subnet_network_security_group_association" "jump_assoc" {
  count                     = var.jump_enable ? 1 : 0
  subnet_id                 = azurerm_subnet.jump[0].id
  network_security_group_id = azurerm_network_security_group.nsg_jump[0].id
}

# ------------------------------------------------------------------
# Public IPs (only Jump host)
# ------------------------------------------------------------------

resource "azurerm_public_ip" "jump" {
  count               = var.jump_enable ? 1 : 0
  name                = "${var.prefix}-jump-pip"
  resource_group_name = var.resource_group_name
  location            = var.location
  allocation_method   = "Static"
  sku                 = "Standard"
}

# ------------------------------------------------------------------
# Private Endpoint for Storage
# ------------------------------------------------------------------
resource "azurerm_private_endpoint" "storage_pe" {
  name                = "${var.prefix}-storage-pe"
  location            = var.location
  resource_group_name = var.resource_group_name
  subnet_id           = azurerm_subnet.core.id

  private_service_connection {
    name                           = "${var.prefix}-storage-connection"
    private_connection_resource_id = var.storage_account_id
    subresource_names              = ["blob"]
    is_manual_connection           = false
  }
}

resource "azurerm_private_dns_zone" "storage_dns" {
  name                = "privatelink.blob.core.windows.net"
  resource_group_name = var.resource_group_name
}

resource "azurerm_private_dns_zone_virtual_network_link" "storage_dns_link" {
  name                  = "${var.prefix}-storage-dns-link"
  resource_group_name   = var.resource_group_name
  private_dns_zone_name = azurerm_private_dns_zone.storage_dns.name
  virtual_network_id    = azurerm_virtual_network.vnet.id
}

resource "azurerm_private_dns_a_record" "storage_record" {
  name                = var.storage_account_name
  zone_name           = azurerm_private_dns_zone.storage_dns.name
  resource_group_name = var.resource_group_name
  ttl                 = 300
  records             = [
    azurerm_private_endpoint.storage_pe.private_service_connection[0].private_ip_address
  ]
}


# ------------------------------------------------------------------
# Storage Account Network Rules (lock down to Private Endpoint)
# ------------------------------------------------------------------
resource "azurerm_storage_account_network_rules" "storage_rules" {
  storage_account_id = var.storage_account_id

  default_action     = "Deny"
  bypass             = ["AzureServices"]

  ip_rules = [var.client_ip]

  virtual_network_subnet_ids = [
    azurerm_subnet.core.id
  ]
}

