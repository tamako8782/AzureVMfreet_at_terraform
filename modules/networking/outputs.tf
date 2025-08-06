output "hub_vnet_id" {
  description = "ハブVNetのID"
  value       = azurerm_virtual_network.hub.id
}

output "spoke1_vnet_id" {
  description = "スポーク1 VNetのID"
  value       = azurerm_virtual_network.spoke1.id
}

output "spoke2_vnet_id" {
  description = "スポーク2 VNetのID"
  value       = azurerm_virtual_network.spoke2.id
}

output "hub_appgw_subnet_id" {
  description = "ハブApplication Gatewayサブネットのプリック1 VMサブネットのID"
  value       = azurerm_subnet.hub_appgw.id
}

output "spoke1_vm_subnet_id" {
  description = "スポーク1 VMサブネットのID"
  value       = azurerm_subnet.spoke1_vm.id
}

output "spoke1_postgres_subnet_id" {
  description = "スポーク1 PostgreSQLサブネットのID"
  value       = azurerm_subnet.spoke1_postgres.id
}

output "spoke2_vm_subnet_id" {
  description = "スポーク2 VMサブネットのID"
  value       = azurerm_subnet.spoke2_vm.id
}

output "spoke2_postgres_subnet_id" {
  description = "スポーク2 PostgreSQLサブネットのID"
  value       = azurerm_subnet.spoke2_postgres.id
}

output "hub_appgw_subnet_address_prefix" {
  description = "ハブApplication Gatewayサブネットのアドレスプレフィックス"
  value       = azurerm_subnet.hub_appgw.address_prefixes[0]
}