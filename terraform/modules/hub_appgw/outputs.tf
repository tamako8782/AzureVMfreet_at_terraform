output "public_ip_address" {
  description = "Application GatewayのパブリックIPアドレス"
  value       = azurerm_public_ip.appgw.ip_address
}

output "public_fqdn" {
  description = "Application GatewayのパブリックFQDN"
  value       = azurerm_public_ip.appgw.fqdn
}

output "application_gateway_id" {
  description = "Application GatewayのID"
  value       = azurerm_application_gateway.main.id
}

output "backend_pool_name" {
  description = "バックエンドプール名"
  value       = "backend-pool"
}