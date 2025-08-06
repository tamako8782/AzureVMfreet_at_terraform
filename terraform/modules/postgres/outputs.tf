output "fqdn" {
  description = "PostgreSQL Flexible ServerのFQDN"
  value       = azurerm_postgresql_flexible_server.main.fqdn
}

output "server_id" {
  description = "PostgreSQL Flexible ServerのID"
  value       = azurerm_postgresql_flexible_server.main.id
}

# Private DNS Zone IDは外部で作成されるため削除