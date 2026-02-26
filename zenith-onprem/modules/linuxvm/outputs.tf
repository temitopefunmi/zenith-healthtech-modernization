# VM ID (useful if other resources need to attach to the VM)
output "linux_vm_id" {
  value = azurerm_linux_virtual_machine.linux_vm.id
}

# VM Name
output "linux_vm_name" {
  value = azurerm_linux_virtual_machine.linux_vm.name
}

# NIC ID
output "linux_nic_id" {
  value = azurerm_network_interface.linux_nic.id
}

# Private IP
output "linux_private_ip" {
  value = azurerm_network_interface.linux_nic.ip_configuration[0].private_ip_address
}


