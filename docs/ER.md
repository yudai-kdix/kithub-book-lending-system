# 図書貸出システム ER図
## ER図（Mermaid）

```mermaid
erDiagram
    USERS {
        int user_id PK
        varchar username UK
        varchar email UK
        varchar password_hash
        enum role
        timestamp created_at
        timestamp updated_at
    }
    
    BOOKS {
        int book_id PK
        varchar isbn UK
        varchar title
        varchar author
        date publication_date
        text description
        varchar category
        int total_copies
        int available_copies
        varchar location
        enum status
        timestamp created_at
        timestamp updated_at
    }
    
    TAGS {
        int tag_id PK
        varchar tag_name UK
        text description
        varchar color
        timestamp created_at
    }
    
    RESERVATIONS {
        int reservation_id PK
        int user_id FK
        int book_id FK
        timestamp reservation_date
        timestamp expiry_date
        enum status
        text notes
        timestamp created_at
        timestamp updated_at
    }
    
    LOANS {
        int loan_id PK
        int user_id FK
        int book_id FK
        timestamp loan_date
        timestamp due_date
        timestamp return_date
        enum status
        int renewal_count
        text notes
        timestamp created_at
        timestamp updated_at
    }
    
    BOOK_TAGS {
        int book_tag_id PK
        int book_id FK
        int tag_id FK
        timestamp created_at
    }

    USERS ||--o{ RESERVATIONS : "makes"
    USERS ||--o{ LOANS : "borrows"
    BOOKS ||--o{ RESERVATIONS : "reserved"
    BOOKS ||--o{ LOANS : "loaned"
    BOOKS ||--o{ BOOK_TAGS : "has"
    TAGS ||--o{ BOOK_TAGS : "assigned_to"
```
## エンティティ一覧

### 1. Users（ユーザー）
| 属性名 | データ型 | 制約 | 説明 |
|--------|----------|------|------|
| user_id | INT | PRIMARY KEY, AUTO_INCREMENT | ユーザーID |
| username | VARCHAR(50) | NOT NULL, UNIQUE | ユーザー名 |
| email | VARCHAR(100) | NOT NULL, UNIQUE | メールアドレス |
| password_hash | VARCHAR(255) | NOT NULL | パスワードハッシュ |
| role | ENUM('student', 'faculty', 'admin') | DEFAULT 'student' | 役割 |
| is_active | BOOLEAN | DEFAULT TRUE | アカウント有効フラグ |
| created_at | TIMESTAMP | DEFAULT CURRENT_TIMESTAMP | 作成日時 |
| updated_at | TIMESTAMP | DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP | 更新日時 |

### 2. Books（図書）
| 属性名 | データ型 | 制約 | 説明 |
|--------|----------|------|------|
| book_id | INT | PRIMARY KEY, AUTO_INCREMENT | 図書ID |
| isbn | VARCHAR(13) | UNIQUE | ISBN番号 |
| title | VARCHAR(200) | NOT NULL | タイトル |
| author | VARCHAR(100) | NOT NULL | 著者 |
| publication_date | DATE | | 出版日 |
| description | TEXT | | 概要 |
| category | VARCHAR(50) | | カテゴリ |
| available_copies | INT | DEFAULT 1 | 利用可能冊数 |
| location | VARCHAR(100) | | 配置場所 |
| status | ENUM('available', 'unavailable', 'maintenance') | DEFAULT 'available' | 状態 |
| created_at | TIMESTAMP | DEFAULT CURRENT_TIMESTAMP | 登録日時 |
| updated_at | TIMESTAMP | DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP | 更新日時 |

### 3. Tags（タグ）
| 属性名 | データ型 | 制約 | 説明 |
|--------|----------|------|------|
| tag_id | INT | PRIMARY KEY, AUTO_INCREMENT | タグID |
| tag_name | VARCHAR(50) | NOT NULL, UNIQUE | タグ名 |
| color | VARCHAR(7) | DEFAULT '#000000' | 表示色（HEX） |
| created_at | TIMESTAMP | DEFAULT CURRENT_TIMESTAMP | 作成日時 |

### 4. Reservations（予約）
| 属性名 | データ型 | 制約 | 説明 |
|--------|----------|------|------|
| reservation_id | INT | PRIMARY KEY, AUTO_INCREMENT | 予約ID |
| user_id | INT | NOT NULL, FOREIGN KEY | ユーザーID |
| book_id | INT | NOT NULL, FOREIGN KEY | 図書ID |
| reservation_date | TIMESTAMP | DEFAULT CURRENT_TIMESTAMP | 予約日時 |
| expiry_date | TIMESTAMP | NOT NULL | 予約期限 |
| status | ENUM('active', 'fulfilled', 'cancelled', 'expired') | DEFAULT 'active' | 予約状態 |
| notes | TEXT | | 備考 |
| created_at | TIMESTAMP | DEFAULT CURRENT_TIMESTAMP | 作成日時 |
| updated_at | TIMESTAMP | DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP | 更新日時 |

### 5. Loans（貸出）
| 属性名 | データ型 | 制約 | 説明 |
|--------|----------|------|------|
| loan_id | INT | PRIMARY KEY, AUTO_INCREMENT | 貸出ID |
| user_id | INT | NOT NULL, FOREIGN KEY | ユーザーID |
| book_id | INT | NOT NULL, FOREIGN KEY | 図書ID |
| loan_date | TIMESTAMP | DEFAULT CURRENT_TIMESTAMP | 貸出日時 |
| due_date | TIMESTAMP | NOT NULL | 返却予定日 |
| return_date | TIMESTAMP | NULL | 実際の返却日 |
| status | ENUM('active', 'returned', 'overdue') | DEFAULT 'active' | 貸出状態 |
| renewal_count | INT | DEFAULT 0 | 更新回数 |
| notes | TEXT | | 備考 |
| created_at | TIMESTAMP | DEFAULT CURRENT_TIMESTAMP | 作成日時 |
| updated_at | TIMESTAMP | DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP | 更新日時 |

### 6. Book_Tags（図書タグ中間テーブル）
| 属性名 | データ型 | 制約 | 説明 |
|--------|----------|------|------|
| book_tag_id | INT | PRIMARY KEY, AUTO_INCREMENT | 中間テーブルID |
| book_id | INT | NOT NULL, FOREIGN KEY | 図書ID |
| tag_id | INT | NOT NULL, FOREIGN KEY | タグID |
| created_at | TIMESTAMP | DEFAULT CURRENT_TIMESTAMP | 作成日時 |

**複合ユニークキー:** (book_id, tag_id)

## 関係性（リレーション）

### 1対多の関係

#### Users → Reservations
- **関係性:** 1人のユーザーは複数の予約を持つことができる
- **外部キー:** Reservations.user_id → Users.user_id
- **制約:** CASCADE DELETE（ユーザー削除時に関連予約も削除）

#### Users → Loans  
- **関係性:** 1人のユーザーは複数の貸出を持つことができる 制限5あたり？
- **外部キー:** Loans.user_id → Users.user_id

#### Books → Reservations
- **関係性:** 1冊の図書は複数の予約を受けることができる
- **外部キー:** Reservations.book_id → Books.book_id
- **制約:** CASCADE DELETE（図書削除時に関連予約も削除）

#### Books → Loans
- **関係性:** 1冊の図書は複数の貸出記録を持つことができる
- **外部キー:** Loans.book_id → Books.book_id
- **制約:** CASCADE DELETE（図書削除時に関連貸出記録も削除）

### 多対多の関係（中間テーブル使用）

#### Books ↔ Tags
- **関係性:** 図書は複数のタグを持ち、タグは複数の図書に付けられる
- **中間テーブル:** Book_Tags
- **外部キー1:** Book_Tags.book_id → Books.book_id
- **外部キー2:** Book_Tags.tag_id → Tags.tag_id
- **制約:** CASCADE DELETE（図書またはタグ削除時に中間テーブルの関連レコードも削除）


## ビジネスルール

1. **予約関連**
   - 同じユーザーが同じ図書を同時に複数予約することはできない
   - 図書の利用可能冊数が0の場合のみ予約可能
   - 予約期限は予約日から7日間

2. **貸出関連**
   - 1つの図書は同時に複数ユーザーに貸出できない（available_copies管理）
   - 標準貸出期間は14日間
   - 最大更新回数は1回まで
   - 1回の更新で貸出期間を7日間延長

3. **システム制約**
   - 削除は物理削除を行う
   - 貸出中の図書は削除不可
   - ユーザーの未返却図書がある場合、新規貸出制限