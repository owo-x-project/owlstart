# owlstart

コーディングエージェントで開発を始めるためのテンプレートリポジトリです。
[Orca](https://github.com/stablyai/orca)（worktree ごとにエージェントを動かす開発環境）で、作業を分担しながら進める前提で作っています。

## 必要なもの

| もの | 役割 |
| --- | --- |
| [Orca](https://github.com/stablyai/orca) | worktree の作成と、エージェントの起動、分担 |
| [mise](https://mise.jdx.dev/) | ランタイムと CLI ツールの版の管理 |
| [Claude Code](https://code.claude.com/docs) か [agy](https://antigravity.google/docs/cli/reference)（Antigravity CLI） | コーディングエージェント |

## 入っているもの

| もの | 役割 |
| --- | --- |
| [superpowers](https://github.com/obra/superpowers) | 設計の相談から実装、レビューまでの進め方 |
| [ponytail](https://github.com/DietrichGebert/ponytail) | 必要な分だけのコードで済ませる書き方 |
| [owldex](https://github.com/owo-x-project/owldex) | 仕様、計画、知識、図、採らなかった案の管理（plan、wiki、diagram、decisions） |
| `japanese-wording` | 日本語の言葉選びのスキル（Claude Code だけ） |

## ルールと設定の置き場

| ファイル | 内容 |
| --- | --- |
| [AGENTS.md](AGENTS.md) | どのエージェントにも共通のルール |
| [.claude/](.claude/CLAUDE.md) | Claude Code だけのルールと設定 |
| [.agents/](.agents/) | agy のプラグイン、フック、MCP の設定 |
| [mise.toml](mise.toml) | リポジトリ全体で使うツールとタスク |
| [orca.yaml](orca.yaml) | worktree を作るときの準備 |

エージェントに組み込みのサブエージェントは使わず、分担には Orca の worker を使います。
Claude Code では、Web ページを取得する `web-fetch` を除いて `.claude/settings.json` で、agy では `.agents/hooks.json` で禁止しています。

## 始め方

1. このリポジトリをテンプレートにして、新しいリポジトリを作ります。
2. リポジトリのルートで次を実行し、ツールとプラグインを入れます。

   ```sh
   mise trust
   mise install
   mise run setup
   ```

   `setup` は、入っているエージェントの分だけを準備します。後からエージェントを足したら、もう一度実行します。
   agy のプラグインは `~/.local/share/agent-plugins/` に置き、`.agents/plugins.json` を通してこのリポジトリからだけ読み込みます。

   Orca で作る worktree では、`orca.yaml` が同じものを自動で実行します。
3. 次のファイルの `<...>` を書き換えます。
   - `AGENTS.md`
   - `docs/specs/index.adoc`
4. この README を、プロジェクトのものに書き換えます。

## 版を上げるとき

### agy の superpowers と ponytail

`mise.toml` の `setup:agy` と `.agents/plugins.json` のパスの版を揃えて書き換え、`mise run setup` を実行します。

### owldex

`mise.toml` の 2 か所の版と、Claude Code のプラグインの版を揃えます。版がずれると、常駐プロセスが入れ替わることがあります。

```sh
claude plugin marketplace update owldex
claude plugin update owldex@owldex --scope project
```
