#!/bin/bash
set -e

# データベースが存在するかチェック
echo "Checking database status..."

# データベースの存在確認
if bundle exec rails db:version 2>/dev/null; then
    echo "Database exists, running migrations..."
    bundle exec rails db:migrate
else
    echo "Database does not exist, creating and seeding..."
    bundle exec rails db:create db:migrate db:seed
fi

# サーバーを起動
echo "Starting Rails server..."
exec bundle exec rails server -b 0.0.0.0 