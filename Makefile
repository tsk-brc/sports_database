.PHONY: help setup start stop restart logs clean reset seed migrate rubocop rubocop-fix test test-prepare frontend-format frontend-lint frontend-test frontend-install frontend-reinstall tennis-scrape tennis-scrape-test

# デフォルトターゲット
help:
	@echo "Sports Database Management Commands"
	@echo "=================================="
	@echo "setup    - Initial setup (build, start, migrate, seed)"
	@echo "start    - Start all services"
	@echo "stop     - Stop all services"
	@echo "restart  - Restart all services"
	@echo "logs     - Show logs from all services"
	@echo "clean    - Stop and remove containers, networks"
	@echo "reset    - Clean and setup from scratch"
	@echo "seed     - Run database seeds only"
	@echo "migrate  - Run database migrations only"
	@echo "rubocop  - Run RuboCop code analysis"
	@echo "rubocop-fix - Run RuboCop with autocorrect"
	@echo "test     - Run RSpec tests"
	@echo "test-prepare - Prepare test database"
	@echo "frontend-format - Run Prettier format"
	@echo "frontend-lint - Run ESLint lint"
	@echo "frontend-test - Run Jest test"
	@echo "frontend-install - Install frontend dependencies"
	@echo "frontend-reinstall - Reinstall frontend dependencies (fix rollup issues)"
	@echo "tennis-scrape - Scrape WTA rankings from Tennis Abstract"
	@echo "tennis-scrape-test - Test scraping without saving to database"

# 初期セットアップ
setup:
	@echo "🚀 Setting up Sports Database..."
	docker compose build
	docker compose up -d
	@echo "⏳ Waiting for database to be ready..."
	@sleep 15
	@echo "🔍 Checking database status..."
	@if docker compose exec -T backend bash -c "cd backend && bundle exec rails db:version" 2>/dev/null; then \
		echo "⚠️  Database already exists. Running migrations only..."; \
		docker compose exec -T backend bash -c "cd backend && bundle exec rails db:migrate"; \
	else \
		echo "ℹ️  Database does not exist. Running initial setup..."; \
		docker compose exec -T backend bash -c "cd backend && bundle exec rails db:create db:migrate db:seed"; \
	fi
	@echo "✅ Setup completed! Access:"
	@echo "   Backend: http://localhost:3000"
	@echo "   Frontend: http://localhost:5173"

# サービス開始（データベース操作なし）
start:
	@echo "▶️  Starting services..."
	docker compose up -d

# サービス停止
stop:
	@echo "⏹️  Stopping services..."
	docker compose down

# サービス再起動
restart:
	@echo "🔄 Restarting services..."
	docker compose restart

# ログ表示
logs:
	docker compose logs -f

# クリーンアップ
clean:
	@echo "🧹 Cleaning up..."
	docker compose down -v --remove-orphans

# リセット（クリーンアップ + セットアップ）
reset: clean setup

# シードのみ実行
seed:
	@echo "🌱 Running database seeds..."
	docker compose exec -T backend bash -c "cd backend && bundle exec rails db:seed"

# マイグレーションのみ実行
migrate:
	@echo "📊 Running database migrations..."
	docker compose exec -T backend bash -c "cd backend && bundle exec rails db:migrate"

# データベースリセット（シード再実行）
db-reset:
	@echo "🔄 Resetting database..."
	docker compose exec -T backend bash -c "cd backend && bundle exec rails db:drop db:create db:migrate db:seed"

# RuboCop code analysis
rubocop:
	docker compose exec backend bash -c "cd backend && bundle exec rubocop"

# RuboCop with autocorrect
rubocop-fix:
	docker compose exec backend bash -c "cd backend && bundle exec rubocop --autocorrect-all"

# RSpec tests
test:
	docker compose exec backend bash -c "cd backend && bundle exec rspec"

# Prepare test database
test-prepare:
	docker compose exec backend bash -c "cd backend && bundle exec rails db:create RAILS_ENV=test"
	docker compose exec backend bash -c "cd backend && bundle exec rails db:schema:load RAILS_ENV=test"

# フロントエンド: 依存インストール
frontend-install:
	docker compose run --rm frontend bash -c "cd frontend && npm ci"

# フロントエンド: 依存関係再インストール（rollup問題修正用）
frontend-reinstall:
	@echo "🔄 Reinstalling frontend dependencies..."
	docker compose stop frontend
	docker compose run --rm frontend bash -c "cd frontend && npm cache clean --force && npm install --force"
	docker compose up frontend -d
	@echo "✅ Frontend dependencies reinstalled!"

# フロントエンド: Prettierによるフォーマット
frontend-format:
	docker compose run --rm frontend bash -c "cd frontend && npm run format"

# フロントエンド: ESLintによるリント
frontend-lint:
	docker compose run --rm frontend bash -c "cd frontend && npm run lint"

# フロントエンド: Jestによるテスト
frontend-test:
	docker compose run --rm frontend bash -c "cd frontend && npm test"

# テニススクレイピング: ランキングスクレイピング
tennis-scrape:
	@echo "🎾 Scraping WTA rankings from Tennis Abstract..."
	docker compose run --rm backend bash -c "cd backend && bundle exec rails tennis:scrape_wta_rankings"

# テニススクレイピング: テストスクレイピング（データベースに保存しない）
tennis-scrape-test:
	@echo "🎾 Testing WTA rankings scraping without saving to database..."
	docker compose run --rm backend bash -c "cd backend && bundle exec rails tennis:test_scrape" 