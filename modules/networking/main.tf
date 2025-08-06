# ハブVNet
resource "azurerm_virtual_network" "hub" {
  name                = "vnet-hub-${var.project_name}"
  location            = var.location
  resource_group_name = var.resource_group_name
  address_space       = var.address_space_hub
  tags                = var.tags
}

# ハブVNet - Application Gatewayサブネット
resource "azurerm_subnet" "hub_appgw" {
  name                 = "subnet-appgw"
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.hub.name
  address_prefixes     = [var.subnet_cidrs.hub_appgw]
}

# スポーク1 VNet
resource "azurerm_virtual_network" "spoke1" {
  name                = "vnet-spoke1-${var.project_name}"
  location            = var.location
  resource_group_name = var.resource_group_name
  address_space       = var.address_space_spoke1
  tags                = var.tags
}

# スポーク1 - VMサブネット
resource "azurerm_subnet" "spoke1_vm" {
  name                 = "subnet-vm-spoke1"
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.spoke1.name
  address_prefixes     = [var.subnet_cidrs.spoke1_vm]
}

# スポーク1 - PostgreSQL委任サブネット
resource "azurerm_subnet" "spoke1_postgres" {
  name                 = "subnet-postgres-spoke1"
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.spoke1.name
  address_prefixes     = [var.subnet_cidrs.spoke1_postgres]
  
  delegation {
    name = "postgres-delegation"
    service_delegation {
      name    = "Microsoft.DBforPostgreSQL/flexibleServers"
      actions = [
        "Microsoft.Network/virtualNetworks/subnets/join/action"
      ]
    }
  }
}

# スポーク2 VNet
resource "azurerm_virtual_network" "spoke2" {
  name                = "vnet-spoke2-${var.project_name}"
  location            = var.location
  resource_group_name = var.resource_group_name
  address_space       = var.address_space_spoke2
  tags                = var.tags
}

# スポーク2 - VMサブネット
resource "azurerm_subnet" "spoke2_vm" {
  name                 = "subnet-vm-spoke2"
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.spoke2.name
  address_prefixes     = [var.subnet_cidrs.spoke2_vm]
}

# スポーク2 - PostgreSQL委任サブネット
resource "azurerm_subnet" "spoke2_postgres" {
  name                 = "subnet-postgres-spoke2"
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.spoke2.name
  address_prefixes     = [var.subnet_cidrs.spoke2_postgres]
  
  delegation {
    name = "postgres-delegation"
    service_delegation {
      name    = "Microsoft.DBforPostgreSQL/flexibleServers"
      actions = [
        "Microsoft.Network/virtualNetworks/subnets/join/action"
      ]
    }
  }
}

# NSG - スポーク1 VM
resource "azurerm_network_security_group" "spoke1_vm" {
  name                = "nsg-vm-spoke1-${var.project_name}"
  location            = var.location
  resource_group_name = var.resource_group_name
  tags                = var.tags

  # Application GatewayサブネットからのHTTP(80)を許可
  security_rule {
    name                       = "AllowAppGwHttpInbound"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "80"
    source_address_prefix      = var.subnet_cidrs.hub_appgw
    destination_address_prefix = "*"
  }

  # その他のインバウンド通信を拒否（既定ルールで拒否されるが明示）
  security_rule {
    name                       = "DenyAllOtherInbound"
    priority                   = 4000
    direction                  = "Inbound"
    access                     = "Deny"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }
}

# NSG - スポーク2 VM
resource "azurerm_network_security_group" "spoke2_vm" {
  name                = "nsg-vm-spoke2-${var.project_name}"
  location            = var.location
  resource_group_name = var.resource_group_name
  tags                = var.tags

  # Application GatewayサブネットからのHTTP(80)を許可
  security_rule {
    name                       = "AllowAppGwHttpInbound"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "80"
    source_address_prefix      = var.subnet_cidrs.hub_appgw
    destination_address_prefix = "*"
  }

  # その他のインバウンド通信を拒否
  security_rule {
    name                       = "DenyAllOtherInbound"
    priority                   = 4000
    direction                  = "Inbound"
    access                     = "Deny"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }
}

# NSGとサブネットの関連付け
resource "azurerm_subnet_network_security_group_association" "spoke1_vm" {
  subnet_id                 = azurerm_subnet.spoke1_vm.id
  network_security_group_id = azurerm_network_security_group.spoke1_vm.id
}

resource "azurerm_subnet_network_security_group_association" "spoke2_vm" {
  subnet_id                 = azurerm_subnet.spoke2_vm.id
  network_security_group_id = azurerm_network_security_group.spoke2_vm.id
}

# VNetピアリング: ハブ → スポーク1
resource "azurerm_virtual_network_peering" "hub_to_spoke1" {
  name                      = "peer-hub-to-spoke1"
  resource_group_name       = var.resource_group_name
  virtual_network_name      = azurerm_virtual_network.hub.name
  remote_virtual_network_id = azurerm_virtual_network.spoke1.id
  
  allow_virtual_network_access = true
  allow_forwarded_traffic      = true
  allow_gateway_transit        = false
  use_remote_gateways          = false
}

# VNetピアリング: スポーク1 → ハブ
resource "azurerm_virtual_network_peering" "spoke1_to_hub" {
  name                      = "peer-spoke1-to-hub"
  resource_group_name       = var.resource_group_name
  virtual_network_name      = azurerm_virtual_network.spoke1.name
  remote_virtual_network_id = azurerm_virtual_network.hub.id
  
  allow_virtual_network_access = true
  allow_forwarded_traffic      = true
  allow_gateway_transit        = false
  use_remote_gateways          = false
}

# VNetピアリング: ハブ → スポーク2
resource "azurerm_virtual_network_peering" "hub_to_spoke2" {
  name                      = "peer-hub-to-spoke2"
  resource_group_name       = var.resource_group_name
  virtual_network_name      = azurerm_virtual_network.hub.name
  remote_virtual_network_id = azurerm_virtual_network.spoke2.id
  
  allow_virtual_network_access = true
  allow_forwarded_traffic      = true
  allow_gateway_transit        = false
  use_remote_gateways          = false
}

# VNetピアリング: スポーク2 → ハブ
resource "azurerm_virtual_network_peering" "spoke2_to_hub" {
  name                      = "peer-spoke2-to-hub"
  resource_group_name       = var.resource_group_name
  virtual_network_name      = azurerm_virtual_network.spoke2.name
  remote_virtual_network_id = azurerm_virtual_network.hub.id
  
  allow_virtual_network_access = true
  allow_forwarded_traffic      = true
  allow_gateway_transit        = false
  use_remote_gateways          = false
}