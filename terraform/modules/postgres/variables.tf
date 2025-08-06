variable "resource_group_name" {
  description = "リソースグループ名"
  type        = string
}

variable "location" {
  description = "Azureリージョン"
  type        = string
}

variable "project_name" {
  description = "プロジェクト名"
  type        = string
}

variable "postgres_name" {
  description = "PostgreSQLサーバー名"
  type        = string
}

variable "delegated_subnet_id" {
  description = "PostgreSQL専用の委任サブネットID"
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

variable "vnet_id" {
  description = "VNetのID（Private DNS zone リンク用）"
  type        = string
}

variable "hub_vnet_id" {
  description = "ハブVNetのID（Private DNS zone リンク用）"
  type        = string
}

variable "tags" {
  description = "タグ"
  type        = map(string)
  default     = {}
}

variable "postgres_version" {
  description = "PostgreSQLバージョン"
  type        = string
  default     = "15"
}

variable "postgres_sku" {
  description = "PostgreSQL SKU"
  type        = string
  default     = "B_Standard_B1ms"
}

variable "storage_mb" {
  description = "ストレージサイズ（MB）"
  type        = number
  default     = 32768
}