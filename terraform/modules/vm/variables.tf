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
  
  validation {
    condition     = can(regex("^ssh-(rsa|ed25519|ecdsa) [A-Za-z0-9+/]+[=]{0,2}( .+)?$", var.ssh_public_key))
    error_message = "SSH公開鍵は有効なフォーマットである必要があります。例: 'ssh-rsa AAAAB3NzaC1yc2E...'"
  }
  
  validation {
    condition     = !can(regex("your-public-key-here", var.ssh_public_key))
    error_message = "SSH公開鍵が設定されていません。実際のSSH公開鍵を terraform.tfvars に設定してください。"
  }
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