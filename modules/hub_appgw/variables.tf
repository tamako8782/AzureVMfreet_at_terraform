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

variable "vnet_id" {
  description = "ハブVNetのID"
  type        = string
}

variable "appgw_subnet_id" {
  description = "Application GatewayサブネットのID"
  type        = string
}

variable "tags" {
  description = "タグ"
  type        = map(string)
  default     = {}
}

variable "backend_ip_addresses" {
  description = "バックエンドプールのIPアドレスリスト"
  type        = list(string)
  default     = []
}