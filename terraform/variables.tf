variable "project_name" {
  description = "プロジェクト名"
  type        = string
  default     = "hubspoke-frontdoor-demo"
}

variable "location" {
  description = "Azureリージョン"
  type        = string
  default     = "japaneast"
}

variable "address_space_hub" {
  description = "ハブVNetのアドレス空間"
  type        = list(string)
  default     = ["10.0.0.0/16"]
}

variable "address_space_spoke1" {
  description = "スポーク1 VNetのアドレス空間"
  type        = list(string)
  default     = ["10.1.0.0/16"]
}

variable "address_space_spoke2" {
  description = "スポーク2 VNetのアドレス空間"
  type        = list(string)
  default     = ["10.2.0.0/16"]
}

variable "subnet_cidrs" {
  description = "各サブネットのCIDR"
  type = object({
    hub_appgw          = string
    spoke1_vm          = string
    spoke1_postgres    = string
    spoke2_vm          = string
    spoke2_postgres    = string
  })
  default = {
    hub_appgw          = "10.0.1.0/24"
    spoke1_vm          = "10.1.1.0/24"
    spoke1_postgres    = "10.1.2.0/24"
    spoke2_vm          = "10.2.1.0/24"
    spoke2_postgres    = "10.2.2.0/24"
  }
}

variable "admin_username" {
  description = "VM管理者ユーザー名"
  type        = string
}

variable "ssh_public_key" {
  description = "SSH公開鍵"
  type        = string
}

variable "postgres_admin_user" {
  description = "PostgreSQL管理者ユーザー名"
  type        = string
}

variable "postgres_admin_password" {
  description = "PostgreSQL管理者パスワード"
  type        = string
  sensitive   = true
}

variable "environment" {
  description = "環境名"
  type        = string
  default     = "demo"
}

variable "common_tags" {
  description = "共通タグ"
  type        = map(string)
  default = {
    environment = "demo"
    project     = "hubspoke-frontdoor"
  }
}