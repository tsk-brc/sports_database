# Sports Database

MLB、NPB、NBA、NFLの選手・チーム・記録を管理するスポーツデータベースシステムです。

## 🏗️ アーキテクチャ

- **Backend**: Ruby 4.0 + Ruby on Rails 8.0.5.2 + MySQL 8.0
- **Frontend**: React + TypeScript + Vite
- **Database**: MySQL 8.0
- **Container**: Docker + Docker Compose

## 🚀 クイックスタート

### 前提条件

- Docker
- Docker Compose

### 新品PCでのセットアップ

```bash
# 1. Dockerをインストール
# macOS: https://docs.docker.com/desktop/install/mac-install/
# Ubuntu: https://docs.docker.com/engine/install/ubuntu/
# Windows: https://docs.docker.com/desktop/install/windows-install/

# 2. リポジトリをクローン
git clone <repository-url>
cd sports_database

# 3. ワンコマンドでセットアップ
make setup

# 4. アクセス
# Backend API: http://localhost:3000
# Frontend: http://localhost:5173
```

### 初回セットアップ（手動）

```bash
# リポジトリをクローン
git clone <repository-url>
cd sports_database

# サービス開始
docker-compose up -d

# データベースセットアップ
docker-compose exec backend bash -c "cd backend && bundle exec rails db:create db:migrate db:seed"
```

### 通常起動（2回目以降）

```bash
# サービス開始
docker-compose up -d
```

## 📊 データベース構造

### 競技（Sports）
- **MLB**: Major League Baseball（アメリカのプロ野球）
- **NPB**: Nippon Professional Baseball（日本のプロ野球）
- **NBA**: National Basketball Association（アメリカのプロバスケットボール）
- **B.LEAGUE**: B.LEAGUE（日本のプロバスケットボール）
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
- **バスケットボール（NBA/B.LEAGUE）**: 攻撃・守備統計
- **フットボール（NFL）**: 攻撃・守備統計

### データ管理
- 選手の複数チーム所属履歴
- 日次・年間記録の管理
- 競技ごとの統計計算

## 🔄 CI/CD

### GitHub Actions

このプロジェクトでは、プルリクエスト時に自動的にコード品質チェックとテストが実行されます。

#### 実行されるチェック

1. **RuboCop**: コードスタイルと品質チェック
2. **RSpec**: 自動テスト実行

#### ブランチ保護ルール

`develop`と`master`ブランチには以下の保護ルールが設定されています：

- ✅ RuboCopが成功するまでマージ不可
- ✅ RSpecテストが成功するまでマージ不可
- ✅ ブランチが最新状態である必要
- ✅ プルリクエストレビューが必要
- 🚫 **直接プッシュ禁止**（develop/masterブランチへの直接pushは不可）

#### ワークフロー構成

- **ファイル**: `.github/workflows/ci.yml`
- **実行タイミング**: プルリクエスト作成・更新時
- **ジョブ順序**: RuboCop → RSpec（RuboCop成功後にRSpec実行）

#### 推奨開発フロー

1. 機能ブランチを作成
   ```bash
   git checkout -b feature/new-feature
   ```

2. 変更をコミット・プッシュ
   ```bash
   git add .
   git commit -m "Add new feature"
   git push origin feature/new-feature
   ```

3. プルリクエストを作成
4. CIチェックが成功し、レビューが承認されたらマージ

#### 設定方法

詳細な設定手順は [docs/BRANCH_PROTECTION.md](docs/BRANCH_PROTECTION.md) を参照してください。

## 🛠️ 開発コマンド

### Makefileコマンド

```bash
# サービス管理
make start         # サービス起動（バックグラウンド）
make stop          # サービス停止
make restart       # サービス再起動
make logs          # ログ表示

# データベース操作
make migrate       # マイグレーション実行
make seed          # シード実行
make reset         # DBリセット＆シード

# RuboCop（バックエンドのコード品質チェック）
make rubocop       # RuboCopチェック実行
make rubocop-fix   # RuboCop自動修正

# バックエンドテスト
make test          # RSpecテスト実行
make test-prepare  # テストDB準備

# フロントエンド品質管理・テスト
make frontend-install # 依存インストール（初回や依存追加時に必須）
make frontend-format  # Prettierによるコード整形
make frontend-lint    # ESLintによるリント
make frontend-test    # Jestによるテスト
```

## 🔍 コード品質管理

### RuboCop（バックエンド）

このプロジェクトではRuboCopを使用してコードスタイルを統一しています。

#### Makefileでの実行

```bash
make rubocop      # RuboCopチェック実行
make rubocop-fix  # 自動修正
```

#### 旧コマンド（参考）

```bash
# RuboCopチェック実行（直接）
docker-compose exec backend bash -c "cd backend && bundle exec rubocop"
```

#### GitHub Actions

プルリクエストを作成すると、自動的にRuboCopチェックが実行されます：

1. プルリクエストを作成
2. GitHub Actionsが自動的にRuboCopを実行
3. 違反がある場合はコメントで指摘
4. 全てのチェックが通るまでマージ不可

#### RuboCop設定

- 設定ファイル: `backend/.rubocop.yml`
- 対象言語: Ruby 4.0
- スタイル: Rails準拠
- 除外ファイル: `db/`, `config/`, `vendor/`, `node_modules/`, `tmp/`, `log/`, `storage/`

### Prettier & ESLint（フロントエンド）

このプロジェクトではPrettierとESLintを使用してフロントエンドのコードスタイル・品質を統一しています。

#### Makefileでの実行

```bash
make frontend-format # Prettierによるコード整形
make frontend-lint   # ESLintによるリント
```

#### CIでの自動チェック

- プルリクエスト作成時にPrettier/ESLintによる自動チェックが実行されます。
- フォーマット違反やLintエラーがある場合はCIがfailします。

#### Prettier/ESLint設定
- Prettier: `frontend/.prettierrc`
- ESLint: `frontend/eslint.config.js`

## 🧪 テスト

### RSpec（バックエンド）

このプロジェクトではRSpecを使用してテストを実行しています。

#### Makefileでの実行

```bash
make test          # テスト実行
make test-prepare  # テストDB準備
```

#### 旧コマンド（参考）

```bash
# テスト実行（直接）
docker-compose exec backend bash -c "cd backend && bundle exec rspec"

# 特定のテストファイルのみ実行
docker-compose exec backend bash -c "cd backend && bundle exec rspec spec/models/player_spec.rb"

# テストDB準備
docker-compose exec backend bash -c "cd backend && bundle exec rails db:create RAILS_ENV=test"
docker-compose exec backend bash -c "cd backend && bundle exec rails db:schema:load RAILS_ENV=test"
```

#### GitHub Actions

プルリクエストを作成すると、自動的にテストが実行されます：

1. プルリクエストを作成
2. GitHub Actionsが自動的にRSpecテストを実行
3. テストが失敗した場合はコメントで指摘
4. 全てのテストが通るまでマージ不可

#### テスト構成

- **モデルテスト**: `backend/spec/models/`
- **ファクトリー**: `backend/spec/factories/`
- **テスト設定**: `backend/spec/rails_helper.rb`
- **テストデータ**: FactoryBotを使用

### Jest（フロントエンド）

フロントエンドのテストはJest + React Testing Libraryで実装されています。

#### Makefileでの実行

```bash
make frontend-test # Jestテスト実行
```

#### CIでの自動テスト

- プルリクエスト作成時にJestテストが自動実行されます。
- テストが失敗した場合はCIがfailします。

#### テスト構成
- テスト: `frontend/src/**/*.test.tsx`
- 設定: `frontend/jest.config.cjs` など

## 🌐 アクセスポイント

- **Backend API**: http://localhost:3000
- **Frontend**: http://localhost:5173
- **Database**: localhost:3306

## 📝 サンプルデータ

### チーム数
- **MLB**: 30チーム（American League 15、National League 15）
- **NPB**: 12チーム（Central League 6、Pacific League 6）
- **NBA**: 30チーム（Eastern Conference 15、Western Conference 15）
- **B.LEAGUE**: 24チーム（B1リーグ 24）
- **NFL**: 32チーム（AFC 16、NFC 16）

### サンプル選手
- **MLB**: Mike Trout、Shohei Ohtani、Aaron Judge
- **NPB**: Yoshinobu Yamamoto、Munetaka Murakami、Roki Sasaki
- **NBA**: LeBron James、Stephen Curry、Kevin Durant
- **B.LEAGUE**: Yudai Baba、Daiki Tanaka、Kosuke Kanamaru
- **NFL**: Tom Brady、Patrick Mahomes、Aaron Rodgers

## 🔧 開発環境

### バックエンド（Rails）
```bash
# Railsコンソール
docker-compose exec backend bash -c "cd backend && bundle exec rails console"

# テスト実行
docker-compose exec backend bash -c "cd backend && bundle exec rspec"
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
- Ruby 4.0.10
- Rails 8.0.5.2
- MySQL 8.0
- Puma
- Bundler
- RuboCop（コード品質管理）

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
- GitHub Actions（CI/CD）

## 🤝 貢献

1. このリポジトリをフォーク
2. 機能ブランチを作成 (`git checkout -b feature/amazing-feature`)
3. 変更をコミット (`git commit -m 'Add some amazing feature'`)
4. RuboCopチェックを実行 (`bundle exec rubocop`)
5. ブランチにプッシュ (`git push origin feature/amazing-feature`)
6. プルリクエストを作成

### プルリクエストのガイドライン

- プルリクエストテンプレートを使用
- RuboCopチェックが通ることを確認
- テストが全て通ることを確認
- 適切なコミットメッセージを使用

## 📄 ライセンス

このプロジェクトはMITライセンスの下で公開されています。
