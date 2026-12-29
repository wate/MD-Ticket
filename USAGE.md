MD-Ticket 運用ガイド
=========================

このドキュメントでは、MD-Ticketの運用パターンと実践例を説明します。

運用パターン
-------------------------

### スタンドアロン運用

MD-Ticketのみで完結する運用方法です。
小規模プロジェクトや個人開発に適しています。

#### 特徴

- 軽量・シンプル
- プロジェクト管理ツール不要
- Git管理でチケット履歴を追跡
- AIエージェントとの協業に最適

#### 基本的なワークフロー

1. テンプレートからチケット作成
2. 着手するときに、フロントマターへ`status: in_progress`を記入
3. 作業進捗に応じてチケット更新
4. 完了後は削除(必要なものはアーカイブ)

詳細は[README.md](README.md)の「運用方法」セクションを参照してください。

### 課題管理ツールとの併用

Redmine・Backlog・GitHub Issueなどの課題管理ツールと併用し、MD-Ticketを手元の作業の場として使うこともできます。
取り込みと反映の手順は、[課題管理ツール連携ガイド](_guide/issue-tracker-integration.md)にあります。
連携の手段(REST API、MCPサーバー、CLIなど)は、プロジェクトに合わせて選びます。

参考資料の管理
-------------------------

チケットに関連するファイル(ドラフト、スクリーンショット、設計資料等)は`_files/`ディレクトリで管理します。

### ファイル命名規則

`{チケット名}-{サフィックス}.{拡張子}`形式を推奨します。

例:

- `add-feature-draft.md`: 機能追加チケットのドラフト
- `fix-login-screenshot.png`: ログイン修正のスクリーンショット
- `implement-api-design.drawio`: API実装の設計図

### チケットからのリンク

相対パスでリンクします。

```markdown
## 参考資料

- [要件ドラフト](../_files/add-feature-draft.md)
- [画面モックアップ](../_files/add-feature-mockup.png)
- [設計図](../_files/add-feature-design.drawio)
```

親子チケットの運用
-------------------------

子チケットが必要になった場合、親チケットと同名のサブディレクトリを作成して子チケットを格納します。
参考資料は子チケットであっても`_files/`で一元管理します。

### ディレクトリ構造の例

```
.ticket/
├ task/
│   ├ migrate-database.md                     # 親チケット
│   ├ migrate-database/                       # 子チケット用サブディレクトリ
│   │   ├ schema-update.md
│   │   ├ data-migration.md
│   │   └ rollback-plan.md
│   └ standalone-task.md                      # 独立チケット(従来通り)
├ _files/
│   ├ migrate-database-design.md              # 親チケットの参考資料
│   └ standalone-task-draft.md
```

### 親チケットからのリンク

親チケットの本文に子チケットへのリンクを記載します。

```markdown
## 子チケット

- [スキーマ更新](migrate-database/schema-update.md)
- [データ移行](migrate-database/data-migration.md)
```

### 子チケットからのリンク

子チケットから親チケットへのリンクを記載します。

```markdown
## 親チケット

- [DB移行](../migrate-database.md)
```

### 参考資料のリンク

子チケットから`_files/`内の参考資料を参照する場合、相対パスは2階層上がります。

```markdown
## 参考資料

- [設計メモ](../../_files/migrate-database-design.md)
```

### 適用基準

- 子チケットが2つ以上ある場合にサブディレクトリ化を推奨します
- 子チケットが1つの場合はフラット配置でも構いません
- 既存チケットは新規作成時から段階的に適用します(一括移行は不要)

アーカイブ運用
-------------------------

- 基本: チケット完了後は削除
- 例外: 対応内容や参考資料を残したい場合のみアーカイブ
- 保管期間: 2ヶ月程度を目安
- 目的: ゴミファイルの蓄積を避ける

### アーカイブ手順

1. アーカイブ対象チケットを特定
2. フロントマターの`status`を、完了なら`completed`、取りやめなら`cancelled`に変更
3. チケット種別をプレフィックスとして付与
4. `_archive/YYYY-MM/`に移動
5. 関連する参考資料を`_archive/_files/`に移動

```bash
# 年月ディレクトリを作成(現在の年月で自動生成)
mkdir -p .ticket/_archive/$(date +%Y-%m)

# チケットのアーカイブ
mv .ticket/idea/new-feature.md .ticket/_archive/$(date +%Y-%m)/idea-new-feature.md

# 参考資料のアーカイブ
mv .ticket/_files/new-feature-* .ticket/_archive/_files/
```

### アーカイブ後のディレクトリ構造

```
.ticket/
├ _archive/
│   ├ 2025-10/          (年月別ディレクトリ)
│   │   ├ idea-feature-a.md
│   │   └ bug-login-fix.md
│   ├ 2025-11/
│   │   ├ idea-new-feature.md
│   │   └ task-api-update.md
│   └ _files/           (アーカイブ済みチケットの参考資料)
│       ├ new-feature-screenshot.png
│       └ api-update-spec.md
├ _files/               (アクティブなチケットの参考資料)
├ bug/
├ task/
├ idea/
└ request/
```

### アーカイブ後のリンク

アーカイブすると、チケットの階層が変わります。
種別のディレクトリの直下にあったチケットでは、次のように書き換えます。

- 一緒にアーカイブした参考資料: `../_files/xxx`のままでよい
- アーカイブせずに残した参考資料: `../_files/xxx`を`../../_files/xxx`に変える
- ほかのチケットやADR: `../task/xxx.md`を`../../task/xxx.md`に変える
- 同じ種別のチケット: `xxx.md`を`../../task/xxx.md`のように変える

子チケットは、もともと1階層深い場所にあるため、書き換えるのは次のリンクです。

- 一緒にアーカイブした参考資料: `../../_files/xxx`を`../_files/xxx`に変える
- 親チケット: `../parent.md`を`../../task/parent.md`のように変える
- 同じ親の子チケット: `xxx.md`を`../../task/parent/xxx.md`のように変える

リンク先のチケットもアーカイブした場合は、移動後のファイル名に合わせます。

ADR(Architecture Decision Record)の活用
---------------------------------------

重要な技術的決定や設計判断は、ADRとして記録します。

### ADRの作成

```bash
# テンプレートからADRを作成
cp .ticket/_template/adr.md .ticket/_shared/adr/001-database-selection.md
```

### ADRの構造

見出しと書き方は、テンプレート(`_template/adr.md`)にあります。
不採用にした案も、理由と一緒に残します。前提が変わったときに、見直せるようにするためです。

### チケットからADRへのリンク

```markdown
## 関連ADR

- [ADR-001: データベース選択](../_shared/adr/001-database-selection.md)
```

ベストプラクティス
-------------------------

### チケット管理

- チケットは小さく保つ(1-2日で完了する粒度)
- 関連チケットは明示的にリンク
- 完了後は速やかに削除またはアーカイブ

### 課題管理ツール連携

- 作業中の書き換えは手元で行い、作業の区切りでまとめて反映する
- 反映する前に、連携先が更新されていないかを確かめる
- コメントは、区切りごとに1件にまとめる

### 参考資料管理

- ファイル名は規則的に(チケット名をプレフィックス)
- 不要になったファイルは削除
- アーカイブ時は関連ファイルも一緒に移動

### 複数の作業の並行

- 着手するときは、先に始めた作業と触るファイルが重ならないかを確かめる
- 中断するときは`on_hold`にし、理由と再開の条件を残す
- worktreeを使う場合も、チケットは元の作業フォルダーのものだけを更新する

手順は[AGENTS.md](AGENTS.md)の「着手」、触る範囲の書き方は[チケットライフサイクル](_guide/ticket-lifecycle.md)の「並行して進める場合」を参照してください。

### AIエージェント協業

- プロジェクトルートの`AGENTS.md`にチケット管理情報を統合
- テンプレートを活用してチケット作成を依頼
- 作業プランでAIとの協業を記録

詳細は[AGENTS.md](AGENTS.md)を参照してください。

参考リンク
-------------------------

- [README.md](README.md): 導入方法と基本的な運用方法
- [AGENTS.md](AGENTS.md): AIエージェント向けガイドライン
- [LICENSE](LICENSE): MITライセンス
- [GitHub Repository](https://github.com/wate/MD-Ticket): 最新版とissue報告
