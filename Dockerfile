# フロントエンド用（Node.js + React + TypeScript）
FROM node:20 AS frontend
WORKDIR /app/frontend
COPY frontend/package*.json ./
RUN npm install
COPY frontend .

# バックエンド用（Ruby on Rails）
FROM ruby:3.2 AS backend
RUN apt-get update -qq && apt-get install -y curl
WORKDIR /app
COPY backend/Gemfile* ./backend/
WORKDIR /app/backend
RUN gem install bundler && bundle install || true
WORKDIR /app

# 実行用イメージ
FROM ruby:3.2
# Node.js公式リポジトリから20.xをインストール
RUN apt-get update -qq && apt-get install -y curl && \
    curl -fsSL https://deb.nodesource.com/setup_20.x | bash - && \
    apt-get install -y nodejs
WORKDIR /app

COPY --from=backend /app/backend /app/backend
COPY --from=frontend /app/frontend /app/frontend

WORKDIR /app/backend
RUN gem install bundler && bundle install && bundle binstubs bundler --force
ENV PATH="/app/backend/bin:${PATH}"

WORKDIR /app/frontend
RUN npm install

WORKDIR /app

# Make sure both Rails and Vite are available globally
RUN ln -sf /app/backend/bin/rails /usr/local/bin/rails
RUN ln -sf /app/frontend/node_modules/.bin/vite /usr/local/bin/vite

CMD ["bash", "-c", "cd backend && rm -f tmp/pids/server.pid && bundle exec rails s -b 0.0.0.0"] 