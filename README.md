# Werewolf Organize

人狼ゲームの進行情報を、1画面で高速に整理するための盤面管理アプリです。  
プレイヤー管理、処刑/襲撃、CO、判定結果、推理補助をリアルタイムに近い操作感で更新できます。

## プロジェクト概要

- 目的: 配信・身内卓での情報整理コストを下げ、判断に集中できる状態を作る
- 方針: 無料版は **DBなし / ユーザー登録なし** で即利用可能
- 設計思想: 高速入力、誤操作防止、整合性維持、同時操作耐性

## 実装済み機能

### 盤面操作
- プレイヤーの個別追加 / 一括追加 / 個別削除 / 一覧リセット
- 日ごとの処刑・襲撃登録
- 役職CO登録（占い・霊能・騎士・任意役職）
- 判定結果登録（白黒/GJ/任意テキスト）
- 全体メモ
- 盤面情報リセット

### 推理補助
- 確白 / 確黒 / グレーの補助表示
- 役職レジストリ表示
- 霊結果の自動生成・バックフィル

### UX改善
- 危険操作（削除/リセット）の確認ダイアログ
- 入力不正時の項目付きエラーメッセージ
- ルール設定の疑似ラジオ風トグルボタン
- モバイル幅でのプレイヤー一覧レイアウト崩れ対策

### 配信者向け機能（DBなし試作版）
- 盤面左上セルからの「自分の役職」設定
- `/board/view` での配信用表示
- 日別COカード表示
  - CO者
  - CO役職
  - 対象者
  - 結果内容
  - 死亡状態
- 吊り/噛み状況パネル
- `/board/view/layout` でのレイアウト編集
- レイアウト変更の即時プレビュー

## 品質面（ポートフォリオ観点）

### セッション分離
- `InMemory::SessionStore` でセッション単位に盤面状態を分離
- ブラウザ/シークレットウィンドウ間で状態が混ざらない構成

### 入力整合性・エラー耐性
- プレイヤー名・日数・ID・役職/判定の入力バリデーション
- 例外時の共通ハンドリングと画面通知
- 失敗時ログの構造化（request/action/session/params要約/原因）

### 同時操作耐性
- ストア更新の排他制御（Mutex）
- 複数更新の原子的処理
- 連打・競合更新シナリオの回帰テスト

### テストとCI
- Controller / Integration / Model / Service相当のテストを整備
- 回帰観点チェックリストを `docs` に定義
- CIで以下を必須化
  - `bin/rails test`
  - `bin/rubocop -f github`
  - `bin/brakeman --no-pager`

## 技術スタック

- Ruby 3.4.7
- Rails 7.2.3
- Hotwire（Turbo / Stimulus）
- ERB / CSS
- In-memory data store（`InMemory::Store`）
- Puma
- RuboCop / Brakeman / Minitest

## アーキテクチャ概要

- `BoardsController` が画面表示と主要更新を統括
- 機能別Controller（players/events/claims/judge_results 等）で操作を受け付け
- `InMemory::Store` がドメイン状態を保持
- `Board::Registration::*` / `AutoSupport::Builder` / `Board::View::*` が表示用集約データを構築
- Turbo Streamで `board-table`, `players-list`, `board-support` を部分更新

## 画面・ルーティング

- メイン画面: `/`（`boards#show`）
- 配信用表示: `/board/view`
- 配信レイアウト編集: `/board/view/layout`
- 主要更新:
  - `PATCH /board/day`
  - `PATCH /board/rules`
  - `PATCH /board/my_role`
  - `PATCH /board/view/layout`
  - `POST /board/reset`
  - `POST /board/events`
  - `POST/PATCH /board/claims`
  - `POST /board/judge_results`

## セットアップ

```bash
bundle install
bin/rails server
```

起動後: `http://localhost:3000`

## テスト / 静的解析

```bash
bin/rails test
bin/rubocop -f github
bin/brakeman --no-pager
```

## 今後のロードマップ

- 配信者向け機能の強化
  - 即時プレビューのsystem test安定化
  - レイアウト編集項目の追加調整
  - 公開ビューの見た目改善
- その次の段階でDB・認証・課金を導入
  - 無料版は登録不要を維持
  - 配信者向け保存機能は有料機能として切り分け

## 補足

- 現在はメモリ管理のため、サーバー再起動で状態は初期化されます。
