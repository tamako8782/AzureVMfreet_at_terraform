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

variable "origin_fqdn" {
  description = "オリジンのFQDN（Application Gateway）"
  type        = string
}

variable "tags" {
  description = "タグ"
  type        = map(string)
  default     = {}
}