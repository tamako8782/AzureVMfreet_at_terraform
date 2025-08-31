## HCP Terraform 運用ガイド

このプロジェクトは今後、HCP Terraform（旧 Terraform Cloud）のVCS連携で管理します。masterブランチへの変更を検知して、HCP TerraformがPlan/Applyを自動実行します。ローカルでの `terraform apply` は行いません。

### ワークスペース設定（推奨）
- **VCS連携**: このリポジトリを接続
- **Working Directory**: `terraform/`
- **Execution mode**: Remote
- **Applyモード**: master ブランチ（または保護対象ブランチ）への push で自動 Apply
- **PR時の挙動**: Pull Request では Speculative Plan を自動実行

### 認証（Azure）
HCP Terraform 上の環境変数で Azure 認証情報を設定します。

- `ARM_CLIENT_ID`（Sensitive）
- `ARM_CLIENT_SECRET`（Sensitive）
- `ARM_TENANT_ID`
- `ARM_SUBSCRIPTION_ID`

必要に応じて Variable Set として共通化してください。

### 変数（Workspace Variables）
`terraform/variables.tf` に基づき、以下をWorkspace側で管理します。tfvarsは使用しません。

| Key | Type | Required | Sensitive | Default | Notes |
| --- | --- | --- | --- | --- | --- |
| `project_name` | string | no | no | "hubspoke-frontdoor-demo" | 任意で上書き可能 |
| `location` | string | no | no | "japaneast" | 配置リージョン |
| `address_space_hub` | list(string) | no | no | ["10.0.0.0/16"] | Hub VNet |
| `address_space_spoke1` | list(string) | no | no | ["10.1.0.0/16"] | Spoke1 VNet |
| `address_space_spoke2` | list(string) | no | no | ["10.2.0.0/16"] | Spoke2 VNet |
| `subnet_cidrs` | object | no | no | 既定有り | 各サブネットCIDR |
| `admin_username` | string | yes | no | - | VM管理者名 |
| `ssh_public_key` | string | yes | no | - | RSA公開鍵（1行） |
| `postgres_admin_user` | string | yes | no | - | PostgreSQLユーザー |
| `postgres_admin_password` | string | yes | yes | - | PostgreSQLパスワード |
| `environment` | string | no | no | "demo" | タグ等に使用 |
| `common_tags` | map(string) | no | no | 既定有り | `owner`/`cost-center` 等を設定 |

注: PostgresのSKUやストレージ等はモジュール既定値（コスト最小）を使用しています。変更が必要な場合はルート変数へ拡張してください。

### ブランチ戦略と運用
- 開発: feature ブランチで作業 → PR 作成 → PR上で Speculative Plan を確認
- デプロイ: master へマージ → HCP Terraform が自動 Plan/Apply
- 破棄: HCP Terraform の「Queue destroy plan」から実行（ローカル `destroy` は使用しない）

### ベストプラクティス / 考慮点
- tfvarsはリポジトリに含めない（本リポジトリでは削除済み）
- 機密値は必ず Sensitive で登録
- Workspaceの`Working Directory`は `terraform/` を指定
- 大規模変更はPRでPlan差分を確認してからマージ
- Drift検知/通知を有効化（必要に応じて）
- 組織共通の変数は Variable Set で集中管理
- 必要に応じて Sentinel/OPA などのポリシーを適用

### 出力の確認
Apply後のOutputs（`terraform/outputs.tf`）は、Workspace の Run 画面で確認できます。

### 参考
- HCP Terraform Docs: `https://developer.hashicorp.com/terraform/cloud-docs`
