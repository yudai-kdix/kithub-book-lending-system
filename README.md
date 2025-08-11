# KITHUB 図書管理システム

## KITHUB 図書管理システムとは？

KITHUB 図書管理システムは、KITHUB の図書の貸し出し、管理を行うシステムです。
現在 KITHUB には 80 冊近くの図書があるが、管理の体系が整われておらず、部室内での利用に制限がされている。
それだと折角の図書が有効活用されないので、KITHUB 図書管理システムを開発することにした。

## 機能

- 蔵書管理（登録 / 編集 / 削除 / 在庫冊数管理）
- 蔵書検索（タイトル / 著者 / ISBN / カテゴリ）
- 貸出 / 返却
- 予約（順番待ち・期限付き）
- 延滞管理（延滞判定・通知）
- 利用者管理（会員登録 / 権限：一般, 管理者）
- 貸出履歴閲覧
- 通知（メール想定・延滞/予約確定）
- 統計・ダッシュボード（将来：貸出回数等）

## 言語など

Java / Spring Boot / Thymeleaf

## 想定アーキテクチャ（単一アプリ構成）

- Spring MVC + Thymeleaf (Server Side Rendering)
- Spring Security による認証・認可
- JPA + RDBMS (開発: H2, 本番: MySQL or PostgreSQL)
- バッチ/スケジューラ（予約期限・延滞チェック）: Spring Scheduling
- メール通知: JavaMail (spring-boot-starter-mail) ※必要時

## 必須/推奨 Spring 依存関係

- spring-boot-starter-web (Spring MVC)
- spring-boot-starter-thymeleaf (テンプレート)
- spring-boot-starter-data-jpa (ORM)
- spring-boot-starter-validation (Bean Validation: フォーム/貸出制約)
- spring-boot-starter-security (認証・認可)
- spring-boot-starter-test (テスト統合)
- DB ドライバ: postgresql
- Lombok (ボイラープレート削減 / 任意)
- spring-boot-starter-mail (延滞/予約通知メール)

## エンティティ(初期案)

[リンク](/docs/ER.md)

- User (id, username, password, roles, 状態)
- Role (name)
- Book (id, isbn, title, author, category, publisher, publishDate, totalCopies, availableCopies, tags)
- BookCopy (id, book_id, status) ※複本を細かく追跡したい場合
- Loan (id, user_id, book_id(or book_copy_id), loanDate, dueDate, returnDate, status, extendCount)
- Reservation (id, user_id, book_id, queueOrder, expireAt, status)
- Notification (id, user_id, type, message, sentAt)
- AuditLog (id, type, refId, action, actor, createdAt) ※必要なら

## 主なビジネスルール例

- 同時貸出上限: (例) 5 冊
- 標準貸出期間: (例) 14 日 / 延長 1 回(7 日) など
- 予約有効期限: 利用可能通知後 (例) 24 時間で自動失効
- 延滞判定: dueDate < 今日 && returnDate null

## スケジューラ例

- 1 日 1 回: 延滞判定 → 通知キュー生成
- 1 時間毎: 予約期限切れチェック → 次の予約者へ繰上げ

## Docker / 環境構築

Docker を使用します。

- アプリコンテナ (Spring Boot JAR)
- DB コンテナ postgres

## 環境構築

---

### 前提ツール

- Docker / Docker Compose (v2 以降)
- make

### 初回セットアップ (開発 / ホットリロード)

1. リポジトリ取得

```
git clone <repo-url>
cd kithub-book-lending-system
```

2. コンテナ起動 (app + PostgreSQL + MailHog)

```
make up   # (= docker compose up -d --build)
```

3. ログ確認

```
make logs
```

4. アクセス

- アプリ: http://localhost:8080
- MailHog UI(メール受信確認): http://localhost:8025

### ホットリロード

- spring-boot-devtools 有効
- ソース編集 → IDE 自動コンパイル or `./gradlew classes` で再起動
- Thymeleaf テンプレートはキャッシュ無効で即時反映

### DB 接続 (psql)

```
make psql
```

例: `\dt` でテーブル一覧

接続情報:

- Host: localhost
- Port: 5432
- DB: kit_biblio
- User: kithub_admin
- Pass: kitpass

### メール送信テスト設定 (application-dev.yml 例)

```yaml
spring:
  mail:
    host: mailhog
    port: 1025
    properties:
      mail.smtp.auth: false
      mail.smtp.starttls.enable: false
```

→ 送信メールは MailHog UI で確認 (外部送信されない)

### ローカルで JAR 起動 (Docker 使わない場合)

```
make build
make run
```

### よく使う make ターゲット

| コマンド      | 説明                             |
| ------------- | -------------------------------- |
| make up       | 開発用コンテナ起動               |
| make down     | コンテナ停止/ネットワーク削除    |
| make logs     | アプリログ追尾                   |
| make test     | テスト実行                       |
| make psql     | DB へ psql 接続                  |

### トラブルシューティング

| 症状                   | 対処                                                         |
| ---------------------- | ------------------------------------------------------------ |
| 依存ダウンロードが遅い | 初回は時間がかかる。再ビルド時は Gradle キャッシュ活用       |
| ホットリロードされない | IDE の自動ビルド有効化 / `./gradlew classes` 実行            |
| DB 接続失敗            | `docker compose ps` で db の起動確認 / `make db-reset`       |
| メールが届かない       | MailHog UI 確認、spring.mail.host/port を dev 設定に合わせる |
| ポート競合             | 8080/5432/8025/1025 を使用中プロセス解放 or 番号変更         |

### 今後予定 (例)

- Flyway/Liquibase 導入 (マイグレーション管理)
- Actuator 有効化 & ヘルスチェック整備
- OpenAPI (springdoc) 追加 (将来 API 公開時)

---
