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
cd terraform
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
# RSA鍵を生成（AzureではRSA鍵のみサポート）
ssh-keygen -t rsa -b 4096 -f ~/.ssh/azure_key

# 公開鍵を表示（terraform.tfvarsにコピー）
cat ~/.ssh/azure_key.pub
```

**重要**: 
- AzureではRSA SSH鍵のみがサポートされています
- 公開鍵の内容全体（ssh-rsa AAAAB3... で始まる一行）をterraform.tfvarsの`ssh_public_key`にコピーしてください
- Ed25519やECDSA鍵は使用できません

### 4. Azure CLI ログイン

```bash
# Azureにログイン
az login

# 使用するサブスクリプションを設定
az account set --subscription "your-subscription-id"
```

### 5. Terraform の実行

```bash
# Terraformディレクトリに移動
cd terraform

# 初期化
terraform init

# プランの確認
terraform plan

# 実行
terraform apply
```

**注意**: デプロイには約15-20分かかります。特にApplication GatewayとFront Doorの作成に時間がかかります。

### 6. 動作確認

terraform apply完了後、以下の出力が表示されます：

- `frontdoor_endpoint_hostname`: Front DoorのエンドポイントURL
- `appgw_public_fqdn`: Application GatewayのパブリックFQDN  
- `spoke1_vm_private_ip`, `spoke2_vm_private_ip`: 各VMのプライベートIP
- `postgres1_fqdn`, `postgres2_fqdn`: PostgreSQLサーバーのFQDN

Front Door のエンドポイントにアクセスして、Nginxのページが表示されることを確認してください：

```bash
curl http://<frontdoor_endpoint_hostname>
```

**注意**: Front DoorのDNS伝搬に数分かかる場合があります。403エラーが表示される場合は、5-10分待ってから再度アクセスしてください。

### 7. トラブルシューティング

#### SSH公開鍵のエラー
```bash
# エラー例1: "decoding admin_ssh_key.0.public_key for public key data"
# エラー例2: "ssh-ed25519 SSH key is not supported. Only RSA SSH keys are supported"

# 1. RSA SSH鍵を新規作成（AzureではRSAのみサポート）
ssh-keygen -t rsa -b 4096 -f ~/.ssh/azure_rsa_key

# 2. 公開鍵をコピー
cat ~/.ssh/azure_rsa_key.pub

# 3. terraform.tfvars の ssh_public_key に全体をペースト
# 正しい例: ssh_public_key = "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAACAQ..."
# 間違い例: ssh_public_key = "ssh-ed25519 AAAAC3..." (Ed25519は不可)
# 間違い例: ssh_public_key = "your-public-key-here" (プレースホルダー)
```

#### Front Doorが403エラーを返す場合
```bash
# Application Gatewayが正常に動作しているか確認
curl http://<appgw_public_fqdn>

# DNS伝搬を確認
nslookup <frontdoor_endpoint_hostname>
```

#### VMのNginx状態確認
```bash
# VMにSSH接続してNginx状態を確認（プライベート接続のためBastion Hostが必要）
sudo systemctl status nginx
```

#### Terraformエラー対処
```bash
# 設定を再確認
terraform validate

# 問題のあるリソースを確認
terraform plan

# 必要に応じてリソースを再作成
terraform taint module.spoke1_vm.azurerm_linux_virtual_machine.main
terraform apply
```

## クリーンアップ

```bash
# Terraformディレクトリで実行
cd terraform
terraform destroy
```

**警告**: このコマンドは、作成されたすべてのリソースを削除します。実行前に必要なデータがあれば必ずバックアップを取ってください。

## 注意事項

- これはデモ用途のための構成です
- 本番環境では以下の追加設定が必要です：
  - WAF（Web Application Firewall）
  - 監視とアラート（Azure Monitor）
  - ログ分析（Log Analytics）
  - バックアップとディザスタリカバリ
  - セキュリティ監査
- コスト最適化のため、最小SKUを使用しています
- SSH接続にはBastion Hostまたはpoint-to-site VPNが推奨されます（今回は簡略化のため省略）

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

3. `cd terraform && terraform init -migrate-state` で移行

## プロジェクト構成

```
.
├── README.md
├── .gitignore
├── CLAUDE.md
├── prompt_initial.md
└── terraform/
    ├── providers.tf
    ├── versions.tf
    ├── main.tf
    ├── variables.tf
    ├── outputs.tf
    ├── terraform.tfvars.example
    └── modules/
        ├── networking/
        │   ├── main.tf
        │   ├── variables.tf
        │   └── outputs.tf
        ├── hub_appgw/
        ├── vm/
        ├── postgres/
        └── frontdoor/
```

## 概算コスト（東日本リージョン）

このデモ環境の月間予想コスト（参考値）：

| サービス | SKU/サイズ | 月額予想 |
|---------|-----------|---------|
| Application Gateway | Standard_v2 (2インスタンス) | ¥15,000-20,000 |
| Front Door | Standard | ¥3,000-5,000 |
| Virtual Machine × 2 | Standard_B1s | ¥2,000-3,000 |
| PostgreSQL Flexible × 2 | B_Standard_B1ms (ZR) | ¥8,000-12,000 |
| VNet、NSG、ピアリング | - | ¥500-1,000 |
| パブリックIP、DNS | - | ¥500-1,000 |
| **合計** | - | **¥29,000-42,000** |

**注意**: 
- 上記は概算値であり、実際の料金は使用量により変動します
- PostgreSQLのゾーン冗長高可用性がコストの大部分を占めます
- 開発・テスト環境では高可用性を無効にすることでコスト削減可能
- 長時間使用しない場合は必ずリソースを削除してください

## ライセンス

このプロジェクトはMITライセンスの下で公開されています。