# <プロジェクト名>

<何をするものかを 1 行で>。仕様は [正本の入口](docs/specs/index.adoc) にある。

返答、文書、コミットメッセージは日本語で書く。識別子、コマンド、エラー、製品名は原文のまま書く。
ユーザーが知らないかもしれないツール、用語、判断には、1 文ほどの説明を添える。
このファイルは、どのコーディングエージェントにも共通のルールである。Claude Code だけのルールは `.claude/CLAUDE.md` に書く。

## フォルダの分け方

- `projects/`: ソース、テスト、ビルドの設定。責務ごとのサブディレクトリに分ける。
- `docs/`: owldex で管理する文書。
- `.agents/`: Claude Code 以外のエージェントも読む設定。`.claude/` には Claude Code だけの設定を置く。
- ルートには、ルートになければ働かないものと、ライセンス、README だけを置く。

### `projects/` の分け方

```text
projects/
├── <責務の名前>/   例: api、web、infra
│   ├── ソース、テスト
│   └── 依存とビルドの設定（package.json、Dockerfile など）
└── <責務の名前>/
```

- サブディレクトリは、単独でビルド、テスト、デプロイできる責務の単位で分ける。名前は、責務が分かる短い英語の kebab-case にする。
- `projects/` の直下にソースを置かない。サブディレクトリが 1 つだけのときも `projects/<責務の名前>/` に置く。
- サブディレクトリは、必要になったときに作る。空のものを先に用意しない。
- 依存、ビルド、テスト、lint、ランタイムの版の設定は、使うサブディレクトリに置く。コマンドもそこで実行する。
- 複数のサブディレクトリをまとめる設定（ワークスペースの定義、共通の lockfile など）は、ルートではなく `projects/` の直下に置く。
- 別のサブディレクトリの内部のファイルを、相対パスで直接インポートしない。公開している API かパッケージを通して使う。
- 共通のコードは、2 つ以上のサブディレクトリで実際に使うようになってから、責務の名前を付けて切り出す。`common` や `utils` のような、何でも入る名前にしない。

## 実行環境（mise）

mise は、言語のランタイムと CLI ツールの版をプロジェクトごとに揃えるツールである。

- ランタイムと CLI ツールは mise で管理する。リポジトリ全体で使うものはルートの `mise.toml`、責務ごとのものは `projects/<責務の名前>/mise.toml` に、版を固定して書く。
- 繰り返し使うコマンドは `mise.toml` の `[tasks]` に書き、`mise run <タスク>` で実行する。
- `brew` や `apt` で手作業で入れたものを前提にしない。
- 共有ライブラリなど、mise で管理できない OS パッケージが必要になったときだけ、nix を使う。使うサブディレクトリに `flake.nix` を足し、`flake.lock` と一緒にコミットする。コマンドは `nix develop -c mise run <タスク>` で実行する。必要になるまで、nix のファイルも手順も足さない。
- 同じツールを mise と nix の両方に書かない。

## ファイルの受け渡し

- ユーザーが AI に渡すファイルは `box/in/` に置く。
- AI がユーザーに渡すファイルは `box/out/` に置く。
- どちらも Git に入れない。

## オーケストレーション（Orca）

[Orca](https://github.com/stablyai/orca) は、worktree ごとにエージェントを動かす開発環境である。作業を分担するときは、`orca` コマンドで worktree を作り、エージェントを起動する。

- エージェントに組み込みのサブエージェントは、実装、調査、レビューのどれにも使わない。スキルや Orca のガイドがサブエージェントを使うよう書いていても、このルールを優先し、Orca の worker に読み替える。
- 始める前に `orca skills get orchestration` と `orca skills get orca-cli` を実行し、使っている版のガイドを読む。
- 分担の単位は plan のフェーズにする。並行して進めるのは、互いに依存せず、同じファイルを変えないフェーズだけにする。小さい作業は分担せず、自分で進める。

| 頼むこと | コマンド |
| --- | --- |
| ファイルを変える作業 | `orca orchestration worker-start --worktree new-child --name <名前> --agent <id> --spec <依頼>` |
| レビュー、調査（ファイルを変えない） | `orca orchestration worker-start --worktree current --agent <id> --spec <依頼>` |
| 結果を待たずに渡しきる作業 | `orca worktree create --name <名前> --agent <id> --prompt <依頼>` |

- `<id>` は `claude`、`antigravity`（agy）など。ユーザーの指定がなければ、自分と同じエージェントにする。
- 依頼には、対象、変更の内容、変えてよい範囲、完了を示す証拠を書く。会話の経緯を知らない相手が、それだけで進められるようにする。
- worktree の作成と削除は `orca worktree` で行う。`git worktree` やエージェントに組み込みの worktree 機能を使わない。
- 統合、全体の検証、ユーザーへの報告は、依頼した側が行う。
- 依頼文に Task ID と Dispatch ID があれば、自分は worker である。担当分だけを進め、さらに worker を起動しない。
- `orca` を使えない環境では、分担せず、1 つのセッションで順に進める。

## プラグインの使い分け

| 決めること | 従うもの |
| --- | --- |
| 作業の進め方（設計の相談、計画、実装、デバッグ、レビュー、完了の確認） | superpowers |
| コードの量と作り（作るか、既にあるものを使うか、どこまで書くか） | ponytail |
| 文書の置き場と書き方（仕様、計画、知識、図、採らなかった案） | owldex |

作業を始める前に superpowers の `using-superpowers`、コードを書く前に ponytail の `ponytail` のスキルを読む。セッションの始めに自動で読み込まれていれば、読み直さなくてよい。

ぶつかったら、このファイル、owldex（文書について）、superpowers（進め方について）、ponytail の順に優先する。

### 文書の置き場（owldex）

| 書くもの | 置き場 |
| --- | --- |
| 合意したあるべき状態（仕様、設計） | `docs/specs/`（正本） |
| これからやる作業 | `docs/plans/`（plan） |
| 繰り返し使う手順と、調べて分かった外部の知識 | `docs/wiki/`（wiki） |
| 後からまた出されそうで、理由が正本とコードから分からない、採らなかった案 | `docs/decisions/`（decisions） |
| 構成や流れの図 | 使う正本と同じフォルダの D2 ファイル（diagram） |

- 正本には、経緯、日付、採らなかった案を書かない。仕様が変わったら、同じコミットで正本を書き換える。
- AI の振る舞いの指示は `docs/` に書かず、このファイルかスキルに書く。
- `docs/` を編集したら、owldex の検査の結果を確かめる。自動で返らないエージェントでは `owldex check` を実行する。

### 進め方（superpowers）

- `brainstorming` で合意した設計は、正本に直接書く。superpowers 独自の仕様書と計画書（`docs/superpowers/`）は作らない。
- `writing-plans` は、owldex の plan のフェーズのファイルの「作業」の節にタスクを書く。
- フェーズは `executing-plans` で進める。1 つのフェーズは、自分か Orca の worker のどちらか 1 つが最後まで担当する。大きい作業は、1 つのセッションで進められる大きさのフェーズに分ける。
- `subagent-driven-development` と `dispatching-parallel-agents` は使わない。並行して進めるときは「オーケストレーション（Orca）」に従う。
- `using-git-worktrees` と `finishing-a-development-branch` の worktree の操作は、`orca worktree` に読み替える。
- 持ち越しとフェーズの完了は、superpowers より owldex の plan のルールに従う。
- 区切りごとにコミットする。

### コードの書き方（ponytail）

- 分岐、計算、データの変更などのロジックは、`test-driven-development` でテストから書く。設定や文言だけの変更など、壊れるロジックがないものにはテストを足さない。
- フェーズの区切りのレビューは `requesting-code-review` で行い、レビュアーは Orca の worker として起動する。自分が worker のときは起動せず、依頼した側に任せる。`ponytail-review`（差分）と `ponytail-audit`（リポジトリ全体）は、ユーザーに頼まれたときに使う。
- 限界を承知で簡単に済ませた所は、`shortcut:` のコメントでコードに残す。直すと決めたものは、plan のフェーズに書く。一覧のファイル（`PONYTAIL-DEBT.md`）は作らない。

## ユーザーへの質問

質問は、返答の本文に書く。質問のダイアログを出すツールは、開いている間それまでの本文が見えず読みにくいので使わない。
