output "frontdoor_endpoint_hostname" {
  description = "Front Doorエンドポイントのホスト名"
  value       = module.frontdoor.endpoint_hostname
}

output "appgw_public_fqdn" {
  description = "Application GatewayのパブリックFQDN"
  value       = module.hub_appgw.public_fqdn
}

output "spoke1_vm_private_ip" {
  description = "スポーク1 VMのプライベートIP"
  value       = module.spoke1_vm.private_ip
}

output "spoke2_vm_private_ip" {
  description = "スポーク2 VMのプライベートIP"  
  value       = module.spoke2_vm.private_ip
}

output "postgres1_fqdn" {
  description = "PostgreSQL1のFQDN"
  value       = module.spoke1_postgres.fqdn
}

output "postgres2_fqdn" {
  description = "PostgreSQL2のFQDN"
  value       = module.spoke2_postgres.fqdn
}

output "resource_group_name" {
  description = "リソースグループ名"
  value       = azurerm_resource_group.main.name
}

output "appgw_public_ip" {
  description = "Application GatewayのパブリックIPアドレス"
  value       = module.hub_appgw.public_ip_address
}

output "deployment_summary" {
  description = "デプロイメント完了サマリー"
  value = {
    message           = "🎉 Azure Hub & Spoke デモ環境のデプロイが完了しました！"
    frontdoor_url     = "http://${module.frontdoor.endpoint_hostname}"
    appgw_url         = "http://${module.hub_appgw.public_fqdn}"
    resource_group    = azurerm_resource_group.main.name
    location          = var.location
    next_steps        = [
      "1. Front Door URL にアクセスしてWebページを確認",
      "2. DNS伝搬には5-10分かかる場合があります",
      "3. 403エラーの場合は少し待ってから再度アクセス",
      "4. 使用後は 'terraform destroy' でクリーンアップ"
    ]
  }
}