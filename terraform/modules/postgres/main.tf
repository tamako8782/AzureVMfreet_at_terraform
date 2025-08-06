# Private DNS Zone for PostgreSQL
resource "azurerm_private_dns_zone" "postgres" {
  name                = "privatelink.postgres.database.azure.com"
  resource_group_name = var.resource_group_name
  tags                = var.tags
}

# Private DNS Zone Link - スポークVNet
resource "azurerm_private_dns_zone_virtual_network_link" "spoke" {
  name                  = "postgres-dns-link-spoke-${var.postgres_name}"
  resource_group_name   = var.resource_group_name
  private_dns_zone_name = azurerm_private_dns_zone.postgres.name
  virtual_network_id    = var.vnet_id
  tags                  = var.tags
}

# Private DNS Zone Link - ハブVNet
resource "azurerm_private_dns_zone_virtual_network_link" "hub" {
  name                  = "postgres-dns-link-hub-${var.postgres_name}"
  resource_group_name   = var.resource_group_name
  private_dns_zone_name = azurerm_private_dns_zone.postgres.name
  virtual_network_id    = var.hub_vnet_id
  tags                  = var.tags
}

# PostgreSQL Flexible Server
resource "azurerm_postgresql_flexible_server" "main" {
  name                   = var.postgres_name
  resource_group_name    = var.resource_group_name
  location               = var.location
  version                = var.postgres_version
  
  # 管理者認証
  administrator_login    = var.postgres_admin_user
  administrator_password = var.postgres_admin_password
  
  # ネットワーク設定（VNet統合）
  delegated_subnet_id    = var.delegated_subnet_id
  private_dns_zone_id    = azurerm_private_dns_zone.postgres.id
  
  # SKU設定（コスト最適化）
  sku_name               = var.postgres_sku
  
  # ストレージ設定
  storage_mb             = var.storage_mb
  
  # ゾーン冗長高可用性
  high_availability {
    mode = "ZoneRedundant"
  }
  
  # バックアップ設定
  backup_retention_days  = 7
  geo_redundant_backup_enabled = false
  
  # メンテナンス設定
  maintenance_window {
    day_of_week  = 0
    start_hour   = 2
    start_minute = 0
  }
  
  tags = var.tags
  
  depends_on = [
    azurerm_private_dns_zone_virtual_network_link.spoke,
    azurerm_private_dns_zone_virtual_network_link.hub
  ]
}

# デフォルトデータベース（オプション）
resource "azurerm_postgresql_flexible_server_database" "app" {
  name      = "appdb"
  server_id = azurerm_postgresql_flexible_server.main.id
  collation = "en_US.utf8"
  charset   = "utf8"
}