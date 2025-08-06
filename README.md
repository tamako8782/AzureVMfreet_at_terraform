# Azure Hub & Spoke Demo with Front Door

## 目的

このプロジェクトは、AzureのHub & Spokeアーキテクチャを使用して、Front Doorによるエッジ配信とApplication Gateway、複数のスポークVNet、PostgreSQL Flexible Serverを組み合わせたデモ環境を構築します。

## アーキテクチャ概要

```mermaid
graph TB
    subgraph "Front Door"
        FD[Front Door Standard]
    end
    
    subgraph "Hub VNet (10.0.0.0/16)"
        AGW[Application Gateway v2<br/>Zone Redundant]
    end
    
    subgraph "Spoke1 VNet (10.1.0.0/16)"
        VM1[Linux VM<br/>Nginx]
        PG1[PostgreSQL<br/>Flexible Server]
    end
    
    subgraph "Spoke2 VNet (10.2.0.0/16)"
        VM2[Linux VM<br/>Nginx]
        PG2[PostgreSQL<br/>Flexible Server]
    end
    
    FD --> AGW
    AGW --> VM1
    AGW --> VM2
    VM1 -.-> PG1
    VM2 -.-> PG2
```

## 前提条件

- Azureサブスクリプション
- Azure CLI (`az cli`) がインストール済み
- Terraform がインストール済み (>= 1.0)
- SSH key pair の準備

## セットアップ手順

### 1. リポジトリのクローン

```bash
git clone <repository-url>
cd AzureVMfreet_at_terraform
```

### 2. 設定ファイルの準備

```bash
cp terraform.tfvars.example terraform.tfvars
```

`terraform.tfvars` で以下の値を設定してください：

```hcl
project_name = "hubspoke-frontdoor-demo"
location = "japaneast"
admin_username = "azureuser"
ssh_public_key = "ssh-rsa AAAAB3NzaC1yc2E... your-public-key"
postgres_admin_user = "pgadmin"
postgres_admin_password = "YourSecurePassword123!"
```

### 3. SSH Key の生成（必要に応じて）

```bash
ssh-keygen -t rsa -b 4096 -f ~/.ssh/azure_key
cat ~/.ssh/azure_key.pub
```

### 4. Terraform の実行

```bash
# 初期化
terraform init

# プランの確認
terraform plan

# 実行
terraform apply
```

### 5. 動作確認

terraform apply完了後、以下の出力が表示されます：

- `frontdoor_endpoint_hostname`: Front DoorのエンドポイントURL
- `appgw_public_fqdn`: Application GatewayのパブリックFQDN  
- `spoke1_vm_private_ip`, `spoke2_vm_private_ip`: 各VMのプライベートIP
- `postgres1_fqdn`, `postgres2_fqdn`: PostgreSQLサーバーのFQDN

Front Door のエンドポイントにアクセスして、Nginxのページが表示されることを確認してください：

```bash
curl http://<frontdoor_endpoint_hostname>
```

**注意**: Front DoorのDNS伝搬に数分かかる場合があります。

## クリーンアップ

```bash
terraform destroy
```

## 注意事項

- これはデモ用途のための構成です
- 本番環境では、WAF、監視、ログ、バックアップなどの追加設定が必要です
- コスト最適化のため、最小SKUを使用しています

## 変数一覧

| 変数名 | デフォルト値 | 説明 |
|--------|-------------|------|
| project_name | hubspoke-frontdoor-demo | プロジェクト名 |
| location | japaneast | Azureリージョン |
| address_space_hub | ["10.0.0.0/16"] | HubVNetのアドレス空間 |
| address_space_spoke1 | ["10.1.0.0/16"] | Spoke1VNetのアドレス空間 |
| address_space_spoke2 | ["10.2.0.0/16"] | Spoke2VNetのアドレス空間 |
| admin_username | - | VM管理者ユーザー名 |
| ssh_public_key | - | SSH公開鍵 |
| postgres_admin_user | - | PostgreSQL管理者ユーザー名 |
| postgres_admin_password | - | PostgreSQL管理者パスワード |

## リージョン変更

`terraform.tfvars` の `location` 変数を変更することで、任意のAzureリージョンにデプロイできます。

## Remote Backend への切り替え

本番環境では、Azure Storage AccountをTerraform backendとして使用することを推奨します：

1. Storage Accountとコンテナを作成
2. `backend.tf` を作成：

```hcl
terraform {
  backend "azurerm" {
    resource_group_name  = "terraform-state-rg"
    storage_account_name = "terraformstateXXXXX"
    container_name       = "tfstate"
    key                  = "hubspoke-demo.terraform.tfstate"
  }
}
```

3. `terraform init -migrate-state` で移行

## ライセンス

このプロジェクトはMITライセンスの下で公開されています。