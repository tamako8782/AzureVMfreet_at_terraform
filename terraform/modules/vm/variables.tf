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

variable "vm_name" {
  description = "VM名"
  type        = string
}

variable "subnet_id" {
  description = "VMを配置するサブネットID"
  type        = string
}

variable "admin_username" {
  description = "管理者ユーザー名"
  type        = string
}

variable "ssh_public_key" {
  description = "SSH公開鍵"
  type        = string
}

variable "spoke_number" {
  description = "スポーク番号（識別用）"
  type        = string
}

variable "tags" {
  description = "タグ"
  type        = map(string)
  default     = {}
}

variable "vm_size" {
  description = "VMサイズ"
  type        = string
  default     = "Standard_B1s"
}