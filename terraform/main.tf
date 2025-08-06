# リソースグループの作成
resource "azurerm_resource_group" "main" {
  name     = "rg-${var.project_name}"
  location = var.location
  tags     = var.common_tags
}

# ネットワーキングモジュール - ハブとスポークVNet、ピアリング
module "networking" {
  source = "./modules/networking"

  resource_group_name  = azurerm_resource_group.main.name
  location             = var.location
  project_name         = var.project_name
  address_space_hub    = var.address_space_hub
  address_space_spoke1 = var.address_space_spoke1
  address_space_spoke2 = var.address_space_spoke2
  subnet_cidrs         = var.subnet_cidrs
  tags                 = var.common_tags
}

# ハブのApplication Gateway
module "hub_appgw" {
  source = "./modules/hub_appgw"

  resource_group_name = azurerm_resource_group.main.name
  location            = var.location
  project_name        = var.project_name
  vnet_id             = module.networking.hub_vnet_id
  appgw_subnet_id     = module.networking.hub_appgw_subnet_id
  backend_ip_addresses = [
    module.spoke1_vm.private_ip,
    module.spoke2_vm.private_ip
  ]
  tags = var.common_tags

  depends_on = [
    module.networking,
    module.spoke1_vm,
    module.spoke2_vm
  ]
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

# PostgreSQL共有Private DNS Zone
resource "azurerm_private_dns_zone" "postgres" {
  name                = "privatelink.postgres.database.azure.com"
  resource_group_name = azurerm_resource_group.main.name
  tags                = var.common_tags
}

# Private DNS Zone Link - ハブVNet
resource "azurerm_private_dns_zone_virtual_network_link" "postgres_hub" {
  name                  = "postgres-dns-link-hub"
  resource_group_name   = azurerm_resource_group.main.name
  private_dns_zone_name = azurerm_private_dns_zone.postgres.name
  virtual_network_id    = module.networking.hub_vnet_id
  tags                  = var.common_tags
  
  depends_on = [module.networking]
}

# Private DNS Zone Link - スポーク1 VNet
resource "azurerm_private_dns_zone_virtual_network_link" "postgres_spoke1" {
  name                  = "postgres-dns-link-spoke1"
  resource_group_name   = azurerm_resource_group.main.name
  private_dns_zone_name = azurerm_private_dns_zone.postgres.name
  virtual_network_id    = module.networking.spoke1_vnet_id
  tags                  = var.common_tags
  
  depends_on = [module.networking]
}

# Private DNS Zone Link - スポーク2 VNet
resource "azurerm_private_dns_zone_virtual_network_link" "postgres_spoke2" {
  name                  = "postgres-dns-link-spoke2"
  resource_group_name   = azurerm_resource_group.main.name
  private_dns_zone_name = azurerm_private_dns_zone.postgres.name
  virtual_network_id    = module.networking.spoke2_vnet_id
  tags                  = var.common_tags
  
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
  private_dns_zone_id     = azurerm_private_dns_zone.postgres.id
  tags                    = var.common_tags

  depends_on = [
    module.networking,
    azurerm_private_dns_zone_virtual_network_link.postgres_spoke1,
    azurerm_private_dns_zone_virtual_network_link.postgres_hub
  ]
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
  private_dns_zone_id     = azurerm_private_dns_zone.postgres.id
  tags                    = var.common_tags

  depends_on = [
    module.networking,
    azurerm_private_dns_zone_virtual_network_link.postgres_spoke2,
    azurerm_private_dns_zone_virtual_network_link.postgres_hub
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

  depends_on = [module.hub_appgw]
}