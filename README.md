MD-Ticket
=========================

軽量なテキストベースのチケット管理の仕組みです。  
プロジェクト管理ツールを使うほどでもないアイデアやタスクをMarkdownで記録します。

この仕組みはシンプルさを重視しています。  
チケットを分類し、テンプレートを使い、必要に応じて更新・削除・ADR化することで、  
小規模プロジェクトでも継続的に整然とした記録が保てます。

MD-Ticketは、AIエージェントと協業する前提で設計しています。  
AIエージェントがチケットの作成・更新や課題管理ツールとの連携を受け持ち、人は内容の確認と承認を担います。  
チケットはただのMarkdownファイルのため、AIエージェントを使わずに手でも管理できます。

詳細な運用方法や実践例は[USAGE.md](USAGE.md)を参照してください。

導入方法
-------------------------

### インストール

```bash
# ワンライナーでインストール
curl -fsSL https://raw.githubusercontent.com/wate/MD-Ticket/master/install.sh | bash
```

#### その他のインストール方法

```bash
# カスタムディレクトリにインストール
TICKET_DIR=.custom curl -fsSL https://raw.githubusercontent.com/wate/MD-Ticket/master/install.sh | bash

# または
curl -fsSL https://raw.githubusercontent.com/wate/MD-Ticket/master/install.sh | bash -s -- --dir=.custom

# インストール済みのファイルを最新版に上書き更新(既存チケットとconfig.ymlは保持)
curl -fsSL https://raw.githubusercontent.com/wate/MD-Ticket/master/install.sh | bash -s -- --force

# developブランチからインストール
curl -fsSL https://raw.githubusercontent.com/wate/MD-Ticket/master/install.sh | bash -s -- --branch=develop

# 手動インストール
git clone --depth 1 https://github.com/wate/MD-Ticket.git /path/to/your/project/.ticket
rm -rf /path/to/your/project/.ticket/.git
```

#### オプション

- `--dir=DIR` または `-d DIR`: インストール先ディレクトリ指定 (デフォルト: `.ticket`)
- `--branch=BRANCH` または `-b BRANCH`: ダウンロード元ブランチ指定 (デフォルト: `master`)
- `--force` または `-f`: インストール済みのファイルを最新版に上書き更新(既存チケットとconfig.ymlは保持)
- `--help` または `-h`: ヘルプ表示

#### 環境変数

- `TICKET_DIR`: インストール先ディレクトリ (`--dir`オプションで上書き可能)
- `TICKET_BRANCH`: ダウンロード元ブランチ (`--branch`オプションで上書き可能)

### AGENTS.md統合

AIエージェントにMD-Ticketを使わせるため、プロジェクトルートの`AGENTS.md`にチケット管理セクションを追加してください。
詳細は後述の「AGENTS.md統合ガイド」を参照してください。

ディレクトリ構造
-------------------------

```
.ticket/
  ├ README.md      => このファイル
  ├ USAGE.md       => 運用パターンと実践例
  ├ AGENTS.md      => エージェント向けガイドライン
  ├ LICENSE        => MITライセンス
  ├ config.yml     => チケット種別の設定ファイル(任意)
  ├ _archive/      => アーカイブ済みチケットを年月別に保存するディレクトリ
  │  └ _files/        => アーカイブ済みチケットの参考資料を格納するディレクトリ
  ├ _files/        => チケットに関連する参考資料を格納するディレクトリ
  ├ _guide/        => 運用ルールの詳細を格納するディレクトリ
  │  ├ integrations/                => 課題管理ツールごとの連携の差分
  │  ├ issue-tracker-integration.md => 課題管理ツール連携のガイド
  │  ├ reference-files.md           => 参考資料管理のガイド
  │  ├ ticket-lifecycle.md          => 作成からアーカイブまでの手順
  │  └ ticket-types.md              => チケット種別の判断基準
  ├ _shared/       => チケット文脈で参照される情報やADRなどの共有リソースを格納するディレクトリ
  │  ├ adr/           => ADR(Architecture Decision Record)を格納するサブディレクトリ
  │  └ prd/           => PRD(Product Requirements Document)を格納するサブディレクトリ
  ├ _template/     => 各ファイルのテンプレートを格納するディレクトリ
  │  ├ adr.md         => ADR(Architecture Decision Record)のテンプレートファイル
  │  ├ bug.md         => 不具合報告のテンプレートファイル
  │  ├ idea.md        => アイデアのテンプレートファイル
  │  ├ prd.md         => PRD(Product Requirements Document)のテンプレートファイル
  │  ├ request.md     => 要望のテンプレートファイル
  │  └ task.md        => タスクのテンプレートファイル
  ├ bug/          => 不具合報告ファイルを格納するディレクトリ
  ├ idea/         => アイデアファイルを格納するディレクトリ
  ├ request/      => 要望ファイルを格納するディレクトリ
  └ task/         => タスクファイルを格納するディレクトリ
     ├ parent-ticket.md       => 親チケット
     └ parent-ticket/         => 子チケット用サブディレクトリ(親と同名)
        ├ child-a.md
        └ child-b.md
```

運用方法
-------------------------

1. チケット作成
    - `_template/` から種別に合ったテンプレートをコピー  
      例: `cp _template/task.md task/add-feature.md`
    - 必須項目を埋め、不明点は記入せず確認する
    - 内容に応じて以下のディレクトリに保存
        - アイデア -> `idea/`
        - 要望 -> `request/`
        - タスク -> `task/`
        - バグ -> `bug/`
2. 更新・整理
    - 追加情報があれば既存チケットを直接更新
    - 状況に応じてディレクトリを移動(例: アイデア->タスク)  
      例: `mv request/add-feature.md task/add-feature.md`
    - 着手したら、フロントマターに`status: in_progress`を書く  
      複数の作業を並行して進めるときに、同じファイルを変えないようにするため
    - 完了・不要になったチケットは削除または必要に応じてアーカイブ
3. チケットのクローズ
    - 完了したチケットは基本的に削除する
    - 対応内容や参考資料を残したい場合はアーカイブに保存
    - アーカイブの詳細は[USAGE.md](USAGE.md)の「アーカイブ運用」を参照
4. 親子チケット
    - 子チケットが必要な場合、親チケットと同名のサブディレクトリに配置  
      例: `task/migrate-database/schema-update.md`
    - 親チケットは種別ディレクトリに直接配置したまま
    - 参考資料は子チケットであっても`_files/`に配置(サブディレクトリには置かない)
5. 関連管理
    - 関連チケットは本文下部にMarkdownリンクで記載  
      例: `関連チケット: [task/add-feature.md](../task/add-feature.md)`
6. ADR・共有情報
    - 重要な判断は `_shared/adr/` にADRとして記録
    - 共通メモや用語集は `_shared/` に配置
7. 参考資料の管理
    - チケットに関連するファイル(ドラフト、スクリーンショット、参考資料等)は `_files/` に配置
    - ファイル名は `{ticket-name}-{suffix}.{ext}` 形式を推奨  
      例: `add-feature-draft.md`, `fix-login-screenshot.png`
    - 複数ファイルがある場合はサフィックスで区別  
      例: `add-feature-draft-requirements.md`, `add-feature-draft-design.md`
    - チケット本文から相対パスでリンク  
      例: `[ドラフト](../_files/add-feature-draft.md)`
8. Git管理 (任意)
    - Gitを利用すれば履歴追跡と復元が可能
    - 個人プロジェクトなどの場合は非Gitでも運用可

テンプレートを用いてチケットを分類・作成し、成熟度に応じて移動・削除する。  
重要な決定はADR化し、関連チケットを明示して管理する。

種別について
-------------------------

| 種別     | 内容                 | 最低限含む項目                           |
| -------- | -------------------- | ---------------------------------------- |
| アイデア | 発想・構想段階のメモ | 概要・背景・理由                         |
| 要望     | 実現してほしい希望   | 概要・背景・理由・期待する成果物         |
| タスク   | 実行すべき作業       | テンプレートのすべての見出し             |
| バグ     | 不具合の報告         | 概要・再現手順・期待する動作・実際の動作 |

設定ファイル(任意)
-------------------------

チケット種別は、`.ticket/config.yml`で変えられます。  
このファイルは最初から入っていて、中身はデフォルトの4種別(bug/task/idea/request)です。  
消しても、同じ4種別で動きます。

種別を追加するときは、次の順に進めます。例は、調査を表す`research`を足す場合です。

1. `config.yml`の`types`に、種別を追加する

    ```yaml
    types:
      research:
        label: 調査
        template: research.md
        description: 技術や原因の調査
    ```

2. `_template/research.md`に、テンプレートを作る
3. `research/`ディレクトリを作る

`types`のキーが、ディレクトリの名前になります。
`install.sh`を`--force`付きで実行して更新しても、`config.yml`と、追加したテンプレートは残ります。

AGENTS.md統合ガイド
-------------------------

プロジェクトルートの`AGENTS.md`に、チケット管理セクションの追加を推奨します。
AIエージェント(GitHub Copilot、Claude、ChatGPTなど)が、MD-Ticketの存在を認識できるようにするためです。

### 統合方法

プロジェクトルートの`AGENTS.md`に以下のセクションを追加してください。

```markdown
チケット管理
-------------------------

Markdownベースの軽量チケット管理(MD-Ticket)を使用しています。
チケットの作成・管理は`.ticket/`配下で行います。

詳細なルールとテンプレートは[チケット管理ガイド](.ticket/AGENTS.md)を参照してください。
```

`.ticket/`以外のディレクトリにインストールした場合は、例の`.ticket/`を、そのディレクトリに置き換えます。
次の「課題管理ツールと連携する場合」の例も同じです。

### 課題管理ツールと連携する場合

課題管理ツールと連携する場合は、上のセクションに、連携先に合わせた次の内容を足します。
依頼の言葉がMD-Ticketと連携先のどちらを指すかを決めておくと、AIエージェントが取り違えにくくなります。

#### Redmineの場合

Redmineは連携先も「チケット」と呼ぶため、呼び分けを決めておかないと、AIエージェントが取り違えます。
「チケット」とだけ書いた場合は`.ticket/`のチケットを指すことにし、Redmineのほうは連携先の名前か番号を付けて呼びます。

```markdown
### 課題管理ツールとの連携

- 連携先: Redmine(URL`https://redmine.example.com`、プロジェクトの識別子`proj`)
- 連携の手段: {REST API・MCPサーバー・CLI・エージェントスキルのうち、このプロジェクトで使うもの}
- 連携の取り決め: [課題管理ツール連携ガイド](.ticket/_guide/issue-tracker-integration.md)と[Redmine連携](.ticket/_guide/integrations/redmine.md)

「チケット」とだけ書いた場合は、`.ticket/`配下のチケットを指します。
Redmineのチケットは、「Redmineのチケット」と呼ぶか、`#123`のようにチケット番号で示します。
`.ticket/`は手元の作業の場で、メンバーと共有するものはRedmineのチケットにします。

- 連携先の名前を付けずにチケットの作成を頼まれた場合は、`.ticket/`に作成します
- Redmineのチケットの取り込みを頼まれた場合は、連携ガイドの「取り込み」に沿って、`.ticket/`へ写します
- 内容の更新は、`.ticket/`のチケットで行います
- Redmineへ書き込むのは、Redmineのチケットの作成や更新を頼まれた場合だけです。作成は連携ガイドの「新規登録」、更新は「反映」に沿って行います
- Redmineへ書き込む前に、内容と連携先を示して承認を得ます。承認が要るかどうかは、連携ガイドの「書き込む向きと承認」に従います
- 依頼が`.ticket/`のチケットとRedmineのチケットのどちらを指すか分からない場合は、作業の前に確認します
```

#### Backlogの場合

Backlogは連携先を「課題」と呼ぶため、「チケット」と「課題」で呼び分けます。
Redmineの例をもとに、次の3か所を差し替えます。

1つ目は、「連携先」と「連携の取り決め」の行です。

```markdown
- 連携先: Backlog(スペース`https://example.backlog.com`、プロジェクトキー`PROJ`)
- 連携の取り決め: [課題管理ツール連携ガイド](.ticket/_guide/issue-tracker-integration.md)と[Backlog連携](.ticket/_guide/integrations/backlog.md)
```

2つ目は、呼び分けの段落です。

```markdown
「チケット」は`.ticket/`配下のチケットを、「課題」はBacklogの課題(`PROJ-123`の形式)を指します。
`.ticket/`は手元の作業の場で、メンバーと共有するものはBacklogの課題にします。
```

3つ目は、箇条書きです。
先に「Redmineのチケット」を「課題」に置き換え、次に残った「Redmine」を「Backlog」に置き換えます。
順番を逆にすると「Backlogのチケット」が残るため、この順で置き換えます。

#### GitHubの場合

GitHubは連携先を「Issue」と呼ぶため、「チケット」と「Issue」で呼び分けます。
Redmineの例をもとに、次の3か所を差し替えます。

1つ目は、「連携先」と「連携の取り決め」の行です。

```markdown
- 連携先: GitHub(リポジトリ`owner/repo`)
- 連携の取り決め: [課題管理ツール連携ガイド](.ticket/_guide/issue-tracker-integration.md)と[GitHub連携](.ticket/_guide/integrations/github.md)
```

2つ目は、呼び分けの段落です。

```markdown
「チケット」は`.ticket/`配下のチケットを、「Issue」はGitHubのIssue(`#123`の形式)を指します。
`.ticket/`は手元の作業の場で、メンバーと共有するものはGitHubのIssueにします。
```

3つ目は、箇条書きです。
先に「Redmineのチケット」を「Issue」に置き換え、次に残った「Redmine」を「GitHub」に置き換えます。
順番を逆にすると「GitHubのチケット」が残るため、この順で置き換えます。

#### 運用の例

どの連携先でも共通の考え方で、AGENTS.mdに足す必要はありません。
個人で管理するToDoはMD-Ticketだけに置き、ほかのメンバーと共有するものを連携先へ反映します。
入口は3つあり、どれも作業中の更新はMD-Ticketで行い、区切りで連携先へ反映します(連携ガイドの「反映」)。

- 新しく起こす場合: MD-Ticketでチケットを作り、ほかの人と共有できる内容へ整理してから、連携先へ登録します(連携ガイドの「新規登録」)
- ほかの人が連携先へ登録したものを扱う場合: 連携先の内容をMD-Ticketへ取り込み、AIエージェントが作業できる内容へ整理します(連携ガイドの「取り込み」)
- 同じ内容のチケットが両方にある場合: MD-Ticketのチケットを、連携先にすでにあるチケットと後から紐付けます(連携ガイドの「連携開始」)

ライセンス
-------------------------

MIT License - 詳細は[LICENSE](LICENSE)を参照してください。
