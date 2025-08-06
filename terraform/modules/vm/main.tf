# ネットワークインターフェイス（パブリックIPなし）
resource "azurerm_network_interface" "main" {
  name                = "nic-${var.vm_name}-${var.project_name}"
  location            = var.location
  resource_group_name = var.resource_group_name
  tags                = var.tags

  ip_configuration {
    name                          = "internal"
    subnet_id                     = var.subnet_id
    private_ip_address_allocation = "Dynamic"
  }
}

# cloud-init設定（Nginx インストールと初期ページ作成）
locals {
  cloud_init = base64encode(templatefile("${path.module}/cloud-init.yml", {
    spoke_number = var.spoke_number
  }))
}

# Linux VM（Ubuntu 22.04 LTS）
resource "azurerm_linux_virtual_machine" "main" {
  name                = var.vm_name
  resource_group_name = var.resource_group_name
  location            = var.location
  size                = var.vm_size
  
  # SSH認証のみ、パスワード認証無効
  disable_password_authentication = true
  
  tags = var.tags

  network_interface_ids = [
    azurerm_network_interface.main.id,
  ]

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  # Ubuntu 22.04 LTS
  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts-gen2"
    version   = "latest"
  }

  admin_username = var.admin_username

  admin_ssh_key {
    username   = var.admin_username
    public_key = var.ssh_public_key
  }

  # cloud-init設定（Nginx セットアップ）
  custom_data = local.cloud_init
}