# ==============================
# KITHUB Book Lending System Makefile
# ==============================
# 利用例:
#   make up           : 開発用コンテナ(dev + db + mailhog) 起動
#   make down         : コンテナ停止 & ネットワーク削除
#   make logs         : アプリログ追尾
#   make build        : Spring Boot JAR ビルド (ローカルGradle)
#   make run          : ローカルでJAR起動
#   make test         : テスト実行
#   make clean        : ビルド成果物削除
#   make image        : 本番用マルチステージDockerイメージビルド
#   make prod-run     : 本番想定コンテナ実行 (単体)
#   make restart      : ソース変更後 再起動 (compose)
#   make psql         : DBへ psql で入る
# ==============================

APP_NAME=kitbiblio
JAR=build/libs/*.jar
IMAGE_NAME=kitbiblio-app
TAG?=latest
COMPOSE=docker compose
GRADLE=./gradlew

# -------- Gradle Local --------
.PHONY: build
build:
	$(GRADLE) clean bootJar

.PHONY: test
test:
	$(GRADLE) test

.PHONY: run
run: build
	java -jar $(JAR)

.PHONY: clean
clean:
	$(GRADLE) clean

# -------- Docker Compose (dev) --------
.PHONY: up
up:
	$(COMPOSE) up -d --build

.PHONY: down
down:
	$(COMPOSE) down --remove-orphans

.PHONY: logs
logs:
	$(COMPOSE) logs -f app

.PHONY: restart
restart:
	$(COMPOSE) restart app

# DB 初期化 (慎重に) - 予約: 未使用
.PHONY: db-reset
db-reset:
	$(COMPOSE) down -v --remove-orphans
	$(COMPOSE) up -d db

# PostgreSQL へ入る (psql がホストに必要)
.PHONY: psql
psql:
	psql postgresql://kithub_admin:kitpass@localhost:5432/kit_biblio

# -------- Production Image --------
.PHONY: image
image:
	docker build -t $(IMAGE_NAME):$(TAG) .

.PHONY: prod-run
prod-run: image
	docker run --rm -p 8080:8080 --name $(APP_NAME)-prod $(IMAGE_NAME):$(TAG)

# -------- Utility --------
.PHONY: format
format:
	$(GRADLE) spotlessApply || echo 'spotless未導入: 必要なら build.gradle に追加'

.PHONY: inspect-deps
inspect-deps:
	$(GRADLE) dependencies --configuration runtimeClasspath

# DevTools 再起動トリガーファイル (任意設定時)
.RESTART_TRIGGER=.restart-trigger
.PHONY: trigger-restart
trigger-restart:
	touch $(.RESTART_TRIGGER)

# デフォルトターゲット
.DEFAULT_GOAL := up
