output "legacy_vm_id" {
  value = azurerm_windows_virtual_machine.legacy_vm.id
}

output "jump_vm_id" {
  value = var.jump_enable ? azurerm_windows_virtual_machine.jump_vm[0].id : null
}
