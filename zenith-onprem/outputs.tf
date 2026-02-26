# Jumpbox Public IP actual address
output "jumpbox_public_ip" {
  value = module.networking.jump_pip_ip_address
}

output "legacy_private_ip" {
  value = var.legacy_private_ip
}

output "linux_private_ip" {
  value = var.linux_private_ip
}

output "dc_private_ip" {
  value = var.dc_private_ip
}
