# リソースグループの作成
resource "azurerm_resource_group" "main" {
  name     = "rg-${var.project_name}"
  location = var.location
  tags     = var.common_tags
}

# ネットワーキングモジュール - ハブとスポークVNet、ピアリング
module "networking" {
  source = "./modules/networking"
  
  resource_group_name    = azurerm_resource_group.main.name
  location               = var.location
  project_name           = var.project_name
  address_space_hub      = var.address_space_hub
  address_space_spoke1   = var.address_space_spoke1
  address_space_spoke2   = var.address_space_spoke2
  subnet_cidrs           = var.subnet_cidrs
  tags                   = var.common_tags
}

# ハブのApplication Gateway
module "hub_appgw" {
  source = "./modules/hub_appgw"
  
  resource_group_name     = azurerm_resource_group.main.name
  location                = var.location
  project_name            = var.project_name
  vnet_id                 = module.networking.hub_vnet_id
  appgw_subnet_id         = module.networking.hub_appgw_subnet_id
  tags                    = var.common_tags
  
  depends_on = [module.networking]
}

# スポーク1のVM
module "spoke1_vm" {
  source = "./modules/vm"
  
  resource_group_name = azurerm_resource_group.main.name
  location            = var.location
  project_name        = var.project_name
  vm_name             = "vm-spoke1"
  subnet_id           = module.networking.spoke1_vm_subnet_id
  admin_username      = var.admin_username
  ssh_public_key      = var.ssh_public_key
  spoke_number        = "1"
  tags                = var.common_tags
  
  depends_on = [module.networking]
}

# スポーク2のVM
module "spoke2_vm" {
  source = "./modules/vm"
  
  resource_group_name = azurerm_resource_group.main.name
  location            = var.location
  project_name        = var.project_name
  vm_name             = "vm-spoke2"
  subnet_id           = module.networking.spoke2_vm_subnet_id
  admin_username      = var.admin_username
  ssh_public_key      = var.ssh_public_key
  spoke_number        = "2"
  tags                = var.common_tags
  
  depends_on = [module.networking]
}

# スポーク1のPostgreSQL
module "spoke1_postgres" {
  source = "./modules/postgres"
  
  resource_group_name     = azurerm_resource_group.main.name
  location                = var.location
  project_name            = var.project_name
  postgres_name           = "postgres-spoke1"
  delegated_subnet_id     = module.networking.spoke1_postgres_subnet_id
  postgres_admin_user     = var.postgres_admin_user
  postgres_admin_password = var.postgres_admin_password
  vnet_id                 = module.networking.spoke1_vnet_id
  hub_vnet_id             = module.networking.hub_vnet_id
  tags                    = var.common_tags
  
  depends_on = [module.networking]
}

# スポーク2のPostgreSQL
module "spoke2_postgres" {
  source = "./modules/postgres"
  
  resource_group_name     = azurerm_resource_group.main.name
  location                = var.location
  project_name            = var.project_name
  postgres_name           = "postgres-spoke2"
  delegated_subnet_id     = module.networking.spoke2_postgres_subnet_id
  postgres_admin_user     = var.postgres_admin_user
  postgres_admin_password = var.postgres_admin_password
  vnet_id                 = module.networking.spoke2_vnet_id
  hub_vnet_id             = module.networking.hub_vnet_id
  tags                    = var.common_tags
  
  depends_on = [module.networking]
}

# Application Gatewayのバックエンドプール設定
resource "azurerm_application_gateway_backend_address_pool_address" "spoke1_vm" {
  name                    = "spoke1-vm-backend"
  backend_address_pool_id = "${module.hub_appgw.application_gateway_id}/backendAddressPools/backend-pool"
  ip_address             = module.spoke1_vm.private_ip
  
  depends_on = [
    module.hub_appgw,
    module.spoke1_vm
  ]
}

resource "azurerm_application_gateway_backend_address_pool_address" "spoke2_vm" {
  name                    = "spoke2-vm-backend"
  backend_address_pool_id = "${module.hub_appgw.application_gateway_id}/backendAddressPools/backend-pool"
  ip_address             = module.spoke2_vm.private_ip
  
  depends_on = [
    module.hub_appgw,
    module.spoke2_vm
  ]
}

# Front Door
module "frontdoor" {
  source = "./modules/frontdoor"
  
  resource_group_name = azurerm_resource_group.main.name
  location            = var.location
  project_name        = var.project_name
  origin_fqdn         = module.hub_appgw.public_fqdn
  tags                = var.common_tags
  
  depends_on = [
    module.hub_appgw,
    azurerm_application_gateway_backend_address_pool_address.spoke1_vm,
    azurerm_application_gateway_backend_address_pool_address.spoke2_vm
  ]
}