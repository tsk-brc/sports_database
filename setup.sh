#!/bin/bash

echo "🚀 Sports Database Setup Script"
echo "================================"

# 色付きの出力関数
print_success() {
    echo -e "\033[32m✅ $1\033[0m"
}

print_error() {
    echo -e "\033[31m❌ $1\033[0m"
}

print_info() {
    echo -e "\033[34mℹ️  $1\033[0m"
}

print_warning() {
    echo -e "\033[33m⚠️  $1\033[0m"
}

# Docker Composeが利用可能かチェック
if ! command -v docker-compose &> /dev/null; then
    print_error "Docker Compose is not installed. Please install Docker and Docker Compose first."
    exit 1
fi

print_info "Starting Docker services..."

# Docker Composeでサービスを起動
docker-compose up -d

print_info "Waiting for database to be ready..."

# データベースが準備できるまで待機
sleep 10

print_info "Checking database status..."

# データベースの存在確認
if docker-compose exec -T backend bash -c "cd backend && bundle exec rails db:version" 2>/dev/null; then
    print_warning "Database already exists. Running migrations only..."
    docker-compose exec -T backend bash -c "cd backend && bundle exec rails db:migrate"
    print_success "Migrations completed!"
else
    print_info "Database does not exist. Running initial setup..."
    docker-compose exec -T backend bash -c "cd backend && bundle exec rails db:create db:migrate db:seed"
    print_success "Initial setup completed!"
fi

print_success "Sports Database is now ready!"
echo ""
print_info "Access points:"
echo "  - Backend API: http://localhost:3000"
echo "  - Frontend: http://localhost:5173"
echo "  - Database: localhost:3306"
echo ""
print_info "To stop the services, run: docker-compose down"
print_info "To view logs, run: docker-compose logs -f"
print_info "To reset database, run: make reset" 