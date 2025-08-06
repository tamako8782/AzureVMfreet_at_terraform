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

variable "address_space_hub" {
  description = "ハブVNetのアドレス空間"
  type        = list(string)
}

variable "address_space_spoke1" {
  description = "スポーク1 VNetのアドレス空間"
  type        = list(string)
}

variable "address_space_spoke2" {
  description = "スポーク2 VNetのアドレス空間"
  type        = list(string)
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
}

variable "tags" {
  description = "タグ"
  type        = map(string)
  default     = {}
}