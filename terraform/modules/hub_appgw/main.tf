# Application Gateway用のパブリックIP（ゾーン冗長）
resource "azurerm_public_ip" "appgw" {
  name                = "pip-appgw-${var.project_name}"
  resource_group_name = var.resource_group_name
  location            = var.location
  allocation_method   = "Static"
  sku                 = "Standard"
  zones               = ["1", "2", "3"]
  
  # FQDN設定（オプション）
  domain_name_label = "appgw-${replace(var.project_name, "_", "-")}-${formatdate("MMDD", timestamp())}"
  
  tags = var.tags
}

# Application Gateway v2（Standard_v2、容量固定）
resource "azurerm_application_gateway" "main" {
  name                = "appgw-${var.project_name}"
  resource_group_name = var.resource_group_name
  location            = var.location
  zones               = ["1", "2", "3"]
  
  tags = var.tags

  # SKU設定（容量固定）
  sku {
    name     = "Standard_v2"
    tier     = "Standard_v2"
    capacity = 2
  }

  # ゲートウェイIP設定
  gateway_ip_configuration {
    name      = "gateway-ip-config"
    subnet_id = var.appgw_subnet_id
  }

  # フロントエンドポート（HTTP/80）
  frontend_port {
    name = "frontend-port-80"
    port = 80
  }

  # フロントエンドIP設定
  frontend_ip_configuration {
    name                 = "frontend-ip-config"
    public_ip_address_id = azurerm_public_ip.appgw.id
  }

  # バックエンドプール（VMのIPアドレスを指定）
  backend_address_pool {
    name         = "backend-pool"
    ip_addresses = var.backend_ip_addresses
  }

  # バックエンドHTTP設定
  backend_http_settings {
    name                  = "backend-http-settings"
    cookie_based_affinity = "Disabled"
    path                  = ""
    port                  = 80
    protocol              = "Http"
    request_timeout       = 60
    
    # ヘルスプローブの関連付け
    probe_name = "health-probe"
  }

  # HTTPリスナー
  http_listener {
    name                           = "http-listener"
    frontend_ip_configuration_name = "frontend-ip-config"
    frontend_port_name             = "frontend-port-80"
    protocol                       = "Http"
  }

  # ルーティングルール
  request_routing_rule {
    name               = "routing-rule"
    rule_type          = "Basic"
    http_listener_name = "http-listener"
    backend_address_pool_name  = "backend-pool"
    backend_http_settings_name = "backend-http-settings"
    priority           = 100
  }

  # ヘルスプローブ（/パスをチェック）
  probe {
    name                = "health-probe"
    protocol            = "Http"
    path                = "/"
    host                = "127.0.0.1"
    interval            = 30
    timeout             = 30
    unhealthy_threshold = 3
    
    match {
      status_code = ["200-399"]
    }
  }
  
  # 自動スケーリング無効（capacityで固定）
  lifecycle {
    ignore_changes = [
      backend_address_pool
    ]
  }
}