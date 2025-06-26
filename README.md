# Sports Database

MLB、NPB、NBA、NFLの選手・チーム・記録を管理するスポーツデータベースシステムです。

## 🏗️ アーキテクチャ

- **Backend**: Ruby on Rails 8.0.2 + MySQL 8.0
- **Frontend**: React + TypeScript + Vite
- **Database**: MySQL 8.0
- **Container**: Docker + Docker Compose

## 🚀 クイックスタート

### 前提条件

- Docker
- Docker Compose

### 初回セットアップ

```bash
# リポジトリをクローン
git clone <repository-url>
cd sports_database

# 方法1: 自動セットアップ（推奨）
./setup.sh

# 方法2: Makefileを使用
make setup

# 方法3: 手動セットアップ
docker-compose up -d
docker-compose exec backend bash -c "cd backend && bundle exec rails db:create db:migrate db:seed"
```

### 通常起動（2回目以降）

```bash
# サービス開始（データベース操作なし）
make start
# または
docker-compose up -d
```

### データベースリセット

```bash
# データベースを完全にリセットしてシードを再実行
make db-reset

# または完全リセット（コンテナも削除）
make reset
```

## 📊 データベース構造

### 競技（Sports）
- **MLB**: Major League Baseball（アメリカのプロ野球）
- **NPB**: Nippon Professional Baseball（日本のプロ野球）
- **NBA**: National Basketball Association（アメリカのプロバスケットボール）
- **NFL**: National Football League（アメリカのプロフットボール）

### テーブル構成
- `sports`: 競技情報
- `teams`: チーム情報（競技ごとに管理）
- `players`: 選手情報（競技ごとに管理）
- `player_teams`: 選手とチームの関連（期間付き）
- `daily_records`: 日次記録（JSONBで競技ごとの統計）
- `yearly_records`: 年間記録（JSONBで競技ごとの統計）

## 🎯 機能

### 競技別統計管理
- **野球（MLB/NPB）**: 打撃・投球統計
- **バスケットボール（NBA）**: 攻撃・守備統計
- **フットボール（NFL）**: 攻撃・守備統計

### データ管理
- 選手の複数チーム所属履歴
- 日次・年間記録の管理
- 競技ごとの統計計算

## 🛠️ 開発コマンド

### Makefileコマンド

```bash
make help      # 利用可能なコマンドを表示
make setup     # 初期セットアップ（初回のみ）
make start     # サービス開始（通常起動）
make stop      # サービス停止
make restart   # サービス再起動
make logs      # ログ表示
make clean     # クリーンアップ
make reset     # リセット（クリーンアップ + セットアップ）
make seed      # シードデータのみ実行
make migrate   # マイグレーションのみ実行
make db-reset  # データベースリセット（シード再実行）
```

### Docker Composeコマンド

```bash
# サービス管理
docker-compose up -d          # バックグラウンドで起動
docker-compose down           # 停止
docker-compose restart        # 再起動
docker-compose logs -f        # ログ表示

# データベース操作
docker-compose exec backend bash -c "cd backend && bundle exec rails db:create"
docker-compose exec backend bash -c "cd backend && bundle exec rails db:migrate"
docker-compose exec backend bash -c "cd backend && bundle exec rails db:seed"
docker-compose exec backend bash -c "cd backend && bundle exec rails console"
```

## 🌐 アクセスポイント

- **Backend API**: http://localhost:3000
- **Frontend**: http://localhost:5173
- **Database**: localhost:3306

## 📝 サンプルデータ

### チーム数
- **MLB**: 30チーム（American League 15、National League 15）
- **NPB**: 12チーム（Central League 6、Pacific League 6）
- **NBA**: 30チーム（Eastern Conference 15、Western Conference 15）
- **NFL**: 32チーム（AFC 16、NFC 16）

### サンプル選手
- **MLB**: Mike Trout、Shohei Ohtani、Aaron Judge
- **NPB**: Yoshinobu Yamamoto、Munetaka Murakami、Roki Sasaki
- **NBA**: LeBron James、Stephen Curry、Kevin Durant
- **NFL**: Tom Brady、Patrick Mahomes、Aaron Rodgers

## 🔧 開発環境

### バックエンド（Rails）
```bash
# Railsコンソール
docker-compose exec backend bash -c "cd backend && bundle exec rails console"

# テスト実行
docker-compose exec backend bash -c "cd backend && bundle exec rspec"

# コード品質チェック
docker-compose exec backend bash -c "cd backend && bundle exec rubocop"
```

### フロントエンド（React）
```bash
# 開発サーバー
docker-compose exec frontend npm run dev

# ビルド
docker-compose exec frontend npm run build

# テスト
docker-compose exec frontend npm test
```

## 📚 技術スタック

### Backend
- Ruby 3.2.8
- Rails 8.0.2
- MySQL 8.0
- Puma
- Bundler

### Frontend
- Node.js 20
- React 18
- TypeScript
- Vite
- npm

### 開発ツール
- Docker
- Docker Compose
- Git

## 🤝 貢献

1. このリポジトリをフォーク
2. 機能ブランチを作成 (`git checkout -b feature/amazing-feature`)
3. 変更をコミット (`git commit -m 'Add some amazing feature'`)
4. ブランチにプッシュ (`git push origin feature/amazing-feature`)
5. プルリクエストを作成

## 📄 ライセンス

このプロジェクトはMITライセンスの下で公開されています。
