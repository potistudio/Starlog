# Functional Specifications

## 技術スタック
- Framework: Flutter (Android / iOS)
- Language: Dart
- State Management: Riverpod (hooks_riverpod)
- Local Database: Drift (SQLite)
- UI Components: flutter_rating_bar, flutter_hooks, gap
- Architecture: MVVM

## データモデル要件
### `ReviewLogs`テーブル
1つのログを表す最小単位。
|Field|Type|Required|Description|
|---|---|---|---|
|id|int|Yes|自動採番ID|
|timestamp|DateTime|Yes|記録日時|
|rating|double|Yes|1.0 〜 5.0 (0.5刻み)|
|type|int (enum)|Yes|overall (その日の総合), event, health, mental|
|title|String?|No|出来事のタイトル（例: "ランチ"）|
|note|String?|No|詳細メモ|
|dateKey|String|Yes|YYYY-MM-DD形式の日付キー（クエリ用）|

### 制約事項 (Business Logic)
1. Daily Overallの一意性:
	- `type: overall`のデータは、同じ日付（YYYY-MM-DD）に対して**1つのみ**存在する。
	- 既にその日のOverallが存在する場合、新規作成ではなく**更新（Upsert）**を行う。
2. 必須入力:
	- ユーザーは1日最低1回、overallを記録することを推奨される（UIで誘導）。

## 画面・機能要件
### A. ホーム画面 (Timeline)
- ヘッダー: 今日の日付を表示。
- Daily Card:
	- 今日の overall 評価を大きく表示。
	- 未入力の場合は「今日の星をつける」ボタンを表示。
	- タップで入力モーダルを開き、再編集可能。
- Event List:
	- 時系列（降順または昇順）で、その日の event, health, mental ログをリスト表示。
	- 各アイテムは「アイコン（カテゴリ）」「星」「タイトル」「時間」を表示。
- FAB (+ボタン):新規の個別イベント入力モーダルを開く。

### B. 入力モーダル (Input Sheet)
- Rating Bar: 5つの星。タップ/ドラッグで0.5単位で変更可能。
- Category Selector: チップ等で選択（Event / Health / Mental）。※Overall入力時は非表示または固定。
- Text Field: タイトル（任意）、メモ（任意）。
- Action: 明示的な「保存」ボタンで保存。

### C. 統計画面 (Stats) - Phase 1.5
- 直近1週間〜1ヶ月の overall 推移を折れ線グラフで表示。
