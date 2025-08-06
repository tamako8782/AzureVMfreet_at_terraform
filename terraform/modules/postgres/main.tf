# PostgreSQL Flexible Server
resource "azurerm_postgresql_flexible_server" "main" {
  name                   = var.postgres_name
  resource_group_name    = var.resource_group_name
  location               = var.location
  version                = var.postgres_version
  
  # 管理者認証
  administrator_login    = var.postgres_admin_user
  administrator_password = var.postgres_admin_password
  
  # ネットワーク設定（VNet統合、パブリックアクセス無効）
  delegated_subnet_id     = var.delegated_subnet_id
  private_dns_zone_id     = var.private_dns_zone_id
  public_network_access_enabled = false
  
  # SKU設定（コスト最適化）
  sku_name               = var.postgres_sku
  
  # ストレージ設定
  storage_mb             = var.storage_mb
  
  # ゾーン冗長高可用性
  high_availability {
    mode = "ZoneRedundant"
  }
  
  # バックアップ設定
  backup_retention_days        = 7
  geo_redundant_backup_enabled = false
  
  # メンテナンス設定
  maintenance_window {
    day_of_week  = 0
    start_hour   = 2
    start_minute = 0
  }
  
  tags = var.tags
}

# デフォルトデータベース（オプション）
resource "azurerm_postgresql_flexible_server_database" "app" {
  name      = "appdb"
  server_id = azurerm_postgresql_flexible_server.main.id
  collation = "en_US.utf8"
  charset   = "utf8"
}