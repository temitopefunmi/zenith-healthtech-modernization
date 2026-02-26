output "vnet_id" {
  value = azurerm_virtual_network.vnet.id
}

output "subnet_core_id" {
  value = azurerm_subnet.core.id
}

output "subnet_jump_id" {
  value = var.jump_enable ? azurerm_subnet.jump[0].id : null
}

output "jump_pip_id" {
  value = var.jump_enable ? azurerm_public_ip.jump[0].id : null
}

# Jumpbox Public IP actual address
output "jump_pip_ip_address" {
  value = var.jump_enable ? azurerm_public_ip.jump[0].ip_address : null
}

output "storage_private_endpoint_id" { 
  value = azurerm_private_endpoint.storage_pe.id 
}

output "storage_dns_link_id" {
  value = azurerm_private_dns_zone_virtual_network_link.storage_dns_link.id
}
