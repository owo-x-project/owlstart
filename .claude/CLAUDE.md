@../AGENTS.md

# Claude Code だけのルール

共通のルールは `AGENTS.md` に書く。ここには Claude Code でしか意味のないものだけを書く。

- 言葉選びは、下で読み込む `japanese-wording` スキルに従う。
- `Agent` ツールは、Web ページを取得する `web-fetch` にだけ使う。`Workflow` と `EnterWorktree` は使わない。ほかのサブエージェントは `.claude/settings.json` で禁止している。
- 質問に `AskUserQuestion` を使わない。

@skills/japanese-wording/SKILL.md
