目的:
新規Gitリポジトリで、Azure上に以下をTerraform一発で構築できるデモ環境を作ってください。READMEと.gitignoreも用意し、初回はmasterにinitial commit、その後はfeature/ブランチで細かくコミットしながら進めてください。

要件（アーキテクチャ）:

構成全体

ハブ&スポーク構成。リージョンは Japan East を既定（変数化して切替可能）。

Front Door Standard をエッジ入口として使用。オリジンはハブのApp GatewayのパブリックFQDN。

ハブVNetにゾーン冗長のApplication Gateway v2（Standard_v2、Autoscaling無効または容量固定）。

スポークを2つ。各スポークに:

1台のLinux VM（Ubuntu 22.04想定）。cloud-initでNginxインストールし、/ に200を返す初期ページを配置。

Azure Database for PostgreSQL Flexible Server（各スポーク専用）。高可用性はZoneRedundant、有効。VNet統合（専用のdelegated subnet）でプライベート接続。Private DNS zoneとVNetリンクを構成。

ハブと各スポークはVNetピアリング（双方向、ゲートウェイ透過や転送許可の適切な設定）。

AppGWのバックエンドプールは各スポークVMのプライベートIP（HTTP/80）。ヘルスプローブは/。

NSGは最小権限。VMサブネットはAppGWサブネットからのHTTP(80)を許可。外部からの直接HTTPは拒否。SSHは不要（デモ簡略化）。

Public IPはStandard/静的。AppGW用のPIPはゾーン冗長。

これはゾーン冗長構成だが自動スケーリングは使わない（AppGWは容量固定、VMは単体、DBはZR-HAの最小構成）。

成功条件（検証手順）

terraform apply 後、出力された Front Door のエンドポイントURLにHTTPアクセスすると、Nginxのデフォルトページ（スポークVM上）が表示されること。

outputs に Front Door endpoint、AppGW FQDN、各スポークVMのプライベートIP、各PostgreSQLのFQDN/プライベート接続情報を含める。

セキュリティと命名・運用

リソースグループは rg-hubspoke-demo（接頭辞/接尾辞はvarで変更可能）。

タグに environment=demo, project=hubspoke-frontdoor を付与。

構成は可能な限りモジュール化。例: networking, hub_appgw, spoke, vm, postgres, frontdoor。

Terraformは azurerm >=3.x。backendはローカルで可（READMEにremote backendの切替手順を記載）。

リポジトリ初期化とブランチ運用:

新規Gitリポジトリを初期化。

.gitignore を作成（Terraform/.terraform/, *.tfstate, .tfstate., crash.log, override.tf, .terraform.lock.hcl など典型を網羅）。

README.md を作成（後述の内容）。

master に initial commit（フォルダ構成の空ファイルと基本骨子のみ）。

以後、以下の順で feature ブランチを切って実装し、各ステップごとに小さくコミット→PR→マージ:

feature/providers-and-root-files（providers.tf, versions, main.tfの土台, variables/outputsの雛形）

feature/networking-hub-spokes（hub/spokeのVNet, サブネット, NSG, ピアリング）

feature/appgw-in-hub（App Gateway v2, PIP, HTTPリスナー/ルール/プローブ/バックエンド設定の雛形）

feature/vms-with-nginx（各スポークにVM, NIC, cloud-initでNginx）

feature/postgres-flex（各スポークにFlexible Server, delegated subnet, private DNS zone, VNetリンク）

feature/appgw-backend-bindings（AppGWバックエンドに各VMを登録、ヘルスプローブ/HTTP設定を完了）

feature/frontdoor（Front Door Standard, オリジングループ=AppGW, ルールセット/ヘルスプローブ）

feature/outputs-and-readme-polish（outputs.tf整備, README手順の確定）

各featureで PR を作成して master にマージ。コミットメッセージは日本語でOK。

ファイル/ディレクトリ構成（例）:
.
├── README.md
├── .gitignore
├── providers.tf
├── versions.tf
├── main.tf
├── variables.tf
├── outputs.tf
├── terraform.tfvars.example
└── modules/
├── networking/
│ ├── main.tf
│ ├── variables.tf
│ └── outputs.tf
├── hub_appgw/
├── spoke/
├── vm/
├── postgres/
└── frontdoor/

実装詳細の指示:

versions.tf:

terraform.required_version と azurerm プロバイダのバージョン制約を記載。features {} 有効化。

providers.tf:

provider "azurerm" { features {} }。location/regionは var.location（既定 "japaneast"）。

variables.tf:

project_name（既定 "hubspoke-frontdoor-demo"）

location（既定 "japaneast"）

address_space_hub（例 ["10.0.0.0/16"]）

address_space_spoke1（例 ["10.1.0.0/16"]）

address_space_spoke2（例 ["10.2.0.0/16"]）

subnet_cidrs（appgw, vm, db用の各サブネットCIDR）

admin_username（VM用）

ssh_public_key（VM用。READMEで生成方法明記）

postgres_admin_user / postgres_admin_password（例示は variables に、terraform.tfvars.example だけに値サンプル）

modules/networking:

ハブVNet、スポークVNet×2、各サブネット（hubに appgw-subnet、スポークに vm-subnet と postgres-delegated-subnet）。

NSG（vm-subnet: AppGWサブネットからのTCP/80を許可。他は既定拒否。）

VNetピアリング（hub↔spoke1, hub↔spoke2）。転送許可とゲートウェイ透過設定はAppGW→VM通信に支障ないよう適切に。

modules/hub_appgw:

Public IP（Standard, Static, zone冗長）。

azurerm_application_gateway（Standard_v2, autoscale無効 or capacity固定）。HTTPリスナー、/ プローブ、バックエンドHTTP設定、バックエンドプール（後でVM IPを注入可能な設計）。

modules/spoke:

スポーク固有のリソースグループ（任意、または共通RGでも可。簡易化のため共通RGでもよい）。

modules/vm:

NIC, NSGアタッチ, 公開IPなし, Ubuntu 22.04 LTS, cloud-init で:

apt update && apt install -y nginx

/var/www/html/index.html に簡易ページ（どのスポークのVMか判別できる文面）を作成

systemctl enable --now nginx

modules/postgres:

azurerm_postgresql_flexible_server（高可用性: mode="ZoneRedundant"）、SKUはバランスの取れた小さめを既定化。storageは最小限。

ネットワーク: delegated subnet にデプロイ、Private DNS zone（privatelink.postgres.database.azure.com）作成、ハブ/該当スポークVNetにリンク。

必要に応じてデフォルトDB作成（optional）。

modules/frontdoor:

azurerm_cdn_frontdoor_profile（Standard）

azurerm_cdn_frontdoor_endpoint

azurerm_cdn_frontdoor_origin_group（ヘルスプローブ path="/"）

azurerm_cdn_frontdoor_origin（origin は AppGW のパブリックFQDN/パブリックIP、HTTP/80）

azurerm_cdn_frontdoor_route（HTTP→オリジングループにルーティング。WAFは今回は省略）

main.tf:

上記モジュール呼び出しと依存関係の配線。AppGWのバックエンドプール→各VMのプライベートIPを登録。Front Door→AppGWの公開FQDNをオリジン登録。

outputs.tf:

frontdoor_endpoint_hostname

appgw_public_fqdn

spoke1_vm_private_ip, spoke2_vm_private_ip

postgres1_fqdn, postgres2_fqdn（Private DNS名）

README.md に含める内容:

目的とアーキテクチャ概要（テキストとMermaidの簡易図）。

前提: Azureサブスクリプション、az CLIログイン、Terraformインストール。

使い方:

git clone / 初回は master のみ存在

cp terraform.tfvars.example terraform.tfvars で値を設定（ssh_public_key、DB認証など）

terraform init / plan / apply

出力された frontdoor_endpoint_hostname にアクセスしてNginxページ表示を確認

クリーンアップ手順: terraform destroy

注意: これはデモ用途。コスト/セキュリティは最小限。WAFや監視、ログ、バックアップは本番では必須。

変数一覧表と既定値。リージョン変更手順。

remote backendへの切替例（Azure Storage）を追記。

. gitignore の中身（最低限）:

.terraform/

*.tfstate

.tfstate.

crash.log

override.tf

override.tf.json

*_override.tf

*_override.tf.json

.terraform.lock.hcl

terraform.tfvars

.DS_Store

実行・検証:

実装が一通りできたら、最後に terraform validate → plan → apply を実行し、applyログと出力の確認を行う。

Front DoorのDNS伝搬に数分かかることがあるため、READMEに待ち時間の補足を入れる。

出力のfrontdoor_endpoint_hostnameにcurlしてHTTP 200が返ること、ブラウザ表示でNginx既定ページが見えることを確認。

追加留意点:

可用性ゾーンは、AppGWとPIP、DBでZRを有効化。VMは単一でよい（本要件「自動スケーリングは使わない」に準拠）。

コスト抑制のためSKUは小さめを既定に。必要に応じてvariablesで引き上げ可能。

依存関係ミスが出ないよう、明示的な depends_on を必要箇所に追加。

命名は一貫性を持たせ、project_name と環境接尾辞（例: -demo）から生成。

すべての主要ファイルに、何をしているかのコメントを日本語で記載。

以上の要件で、初期化からコミット運用、Terraformコード生成、README整備、apply検証まで完了してください。完了後に、実際の frontdoor_endpoint_hostname と検証結果をメモとして残してください。