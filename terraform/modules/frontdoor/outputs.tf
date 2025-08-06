output "endpoint_hostname" {
  description = "Front Doorエンドポイントのホスト名"
  value       = azurerm_cdn_frontdoor_endpoint.main.host_name
}

output "profile_id" {
  description = "Front DoorプロファイルのID"
  value       = azurerm_cdn_frontdoor_profile.main.id
}

output "endpoint_id" {
  description = "Front DoorエンドポイントのID"
  value       = azurerm_cdn_frontdoor_endpoint.main.id
}