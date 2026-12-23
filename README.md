# owlstart

Claude Code で開発を始めるためのテンプレートリポジトリです。

## 入っているもの

| もの | 役割 |
| --- | --- |
| [superpowers](https://github.com/obra/superpowers) | 設計の相談から実装、レビューまでの進め方 |
| [ponytail](https://github.com/DietrichGebert/ponytail) | 必要な分だけのコードで済ませる書き方 |
| [owldex](https://github.com/owo-x-project/owldex) | 仕様、計画、知識、図、採らなかった案の管理（plan、wiki、diagram、decisions） |
| `japanese-wording` | 日本語の言葉選びのスキル |

使い分けは [.claude/CLAUDE.md](.claude/CLAUDE.md) に書いています。

## 始め方

1. このリポジトリをテンプレートにして、新しいリポジトリを作ります。
2. リポジトリのルートで次を実行し、プラグインを入れます。設定で有効にしてあるだけでは、まだ入っていません。

   ```sh
   claude plugin marketplace add DietrichGebert/ponytail
   claude plugin marketplace add owo-x-project/owldex
   claude plugin install superpowers@claude-plugins-official --scope project
   claude plugin install ponytail@ponytail --scope project
   claude plugin install owldex@owldex --scope project
   ```
3. 次のファイルの `<...>` を書き換えます。
   - `.claude/CLAUDE.md`
   - `docs/specs/index.adoc`
4. この README を、プロジェクトのものに書き換えます。
