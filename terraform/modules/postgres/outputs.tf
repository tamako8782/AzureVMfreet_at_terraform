output "fqdn" {
  description = "PostgreSQL Flexible ServerのFQDN"
  value       = azurerm_postgresql_flexible_server.main.fqdn
}

output "server_id" {
  description = "PostgreSQL Flexible ServerのID"
  value       = azurerm_postgresql_flexible_server.main.id
}

output "private_dns_zone_id" {
  description = "Private DNS ZoneのID"
  value       = azurerm_private_dns_zone.postgres.id
}