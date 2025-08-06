output "private_ip" {
  description = "VMのプライベートIPアドレス"
  value       = azurerm_network_interface.main.private_ip_address
}

output "vm_id" {
  description = "VMのID"
  value       = azurerm_linux_virtual_machine.main.id
}

output "network_interface_id" {
  description = "ネットワークインターフェイスのID"
  value       = azurerm_network_interface.main.id
}