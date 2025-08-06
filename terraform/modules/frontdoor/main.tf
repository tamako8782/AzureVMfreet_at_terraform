# Front Door プロファイル（Standard）
resource "azurerm_cdn_frontdoor_profile" "main" {
  name                = "frontdoor-${var.project_name}"
  resource_group_name = var.resource_group_name
  sku_name            = "Standard_AzureFrontDoor"
  tags                = var.tags
}

# Front Door エンドポイント
resource "azurerm_cdn_frontdoor_endpoint" "main" {
  name                     = "endpoint-${replace(var.project_name, "_", "-")}"
  cdn_frontdoor_profile_id = azurerm_cdn_frontdoor_profile.main.id
  tags                     = var.tags
}

# オリジングループ（Application Gateway）
resource "azurerm_cdn_frontdoor_origin_group" "main" {
  name                     = "origin-group-appgw"
  cdn_frontdoor_profile_id = azurerm_cdn_frontdoor_profile.main.id
  
  # セッションアフィニティは無効
  session_affinity_enabled = false
  
  # ロードバランシング設定
  load_balancing {
    additional_latency_in_milliseconds = 50
    sample_size                        = 4
    successful_samples_required        = 3
  }
  
  # ヘルスプローブ（/パス）
  health_probe {
    interval_in_seconds = 100
    path                = "/"
    protocol            = "Http"
    request_type        = "HEAD"
  }
}

# オリジン（Application Gateway）
resource "azurerm_cdn_frontdoor_origin" "appgw" {
  name                          = "origin-appgw"
  cdn_frontdoor_origin_group_id = azurerm_cdn_frontdoor_origin_group.main.id
  
  enabled                        = true
  host_name                      = var.origin_fqdn
  http_port                      = 80
  https_port                     = 443
  origin_host_header             = var.origin_fqdn
  priority                       = 1
  weight                         = 1000
  
  certificate_name_check_enabled = false
}

# Front Door ルート（メインルーティング）
resource "azurerm_cdn_frontdoor_route" "main" {
  name                          = "route-main"
  cdn_frontdoor_endpoint_id     = azurerm_cdn_frontdoor_endpoint.main.id
  cdn_frontdoor_origin_group_id = azurerm_cdn_frontdoor_origin_group.main.id
  cdn_frontdoor_origin_ids      = [azurerm_cdn_frontdoor_origin.appgw.id]
  
  enabled                = true
  forwarding_protocol    = "HttpOnly"
  https_redirect_enabled = false
  patterns_to_match      = ["/*"]
  supported_protocols    = ["Http"]
  
  cdn_frontdoor_origin_path = ""
  link_to_default_domain    = true
}