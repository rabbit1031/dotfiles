# agents

## Claude

### Multi-Provider Architecture (Anthropic vs OpenRouter)

Claude Code を Anthropic 公式（OAuth/サブスクリプション）と OpenRouter 経由で併用・分離する構成。

#### Anthropic 公式向け（デフォルト）

- 設定ディレクトリ: `~/.claude/`
- 起動コマンド: `claude`
- ベース設定: `agents/claude/settings.json`
  - `~/.claude/settings.json` へリンク
- 認証: 公式 OAuth / サブスクリプション

#### OpenRouter 向け

- 設定ディレクトリ: `~/.claude-openrouter/`
  - `CLAUDE_CONFIG_DIR` で完全分離
- 起動コマンド: `ccor` （zsh 関数）
- ベース設定: `~/.claude-openrouter/settings.json`
  - 起動ごとに `agents/claude/settings.json` からコピー
- 差分設定: `agents/claude/settings.openrouter.json`
  - `~/.claude-openrouter/settings.openrouter.json` へリンク
- モデル: Claude は公式側で使うため、主に非 Claude モデルを割り当て
- auto mode: OpenRouter はサーバー側の分類器チェックに未対応のため、`CLAUDE_CODE_AUTO_MODE_SERVER=0` で要求を止め、無料化の対象外である旨の通知を抑止
  - [Auto mode classifier billing - Claude Code Docs](https://code.claude.com/docs/en/auto-mode-classifier-billing)
- 認証: `apiKeyHelper` 経由で 1Password CLI からオンデマンド取得

##### ステータスライン（OpenRouter 向け）

- 設定: 差分設定で ccstatusline を `--config ~/.claude-openrouter/ccstatusline-settings.json` に切り替え
  - `agents/claude/ccstatusline-settings.openrouter.json` からリンク
- 表示:
  - モデル行（3行目）: `openrouter-cost.ts --provider` でルーティング先プロバイダ名を表示
  - コスト行（5行目）: `openrouter-cost.ts --cost` で OpenRouter のセッション費用を表示
  - Node の型ストリッピングで直接実行
  - サブエージェント分を含む
  - BYOK 分の `upstream_inference_cost` は `(BYOK $…)` として別枠表示
- 照会キー: 利用上限 $0 の専用キーを使い、macOS キーチェーンに保存
  - `security add-generic-password -U -a "$USER" -s ccor-statusline -w` を実行し、プロンプトに貼り付け

#### Zed (ACP) 連携

- `claude-acp`: Anthropic 公式向けのみ。OpenRouter 向けは CLI (`ccor`) で利用する

### Plugins

`agents/claude/plugins/` 配下のプラグイン。`.claude-plugin/marketplace.json` でマーケットプレイスとして公開し、CC・Web UI の両環境から参照する。

#### notion-workflow

Notion タスク・ノート管理ワークフロースキル集。

- `Skill(kickoff)` — Notion Tasks のタスクをもとに不明点を確認し、サブエージェントのレビューを経て実行計画を立てる。承認後、計画をタスクに記録して進行中にし、作業を始める。タスクがなければ `Skill(add-task)` で起票する。
- `Skill(wrapup)` — セッションの決定・成果・残課題を整理し、対応する Notion Tasks のタスクに記録する。ステータスも結果（完了・中止・中断）に応じて更新し、残課題は選択して Tasks に登録する。ストックとして残すものがあれば、Notes への反映を提案する。
- `Skill(add-task)` — Notion Tasks の Inbox に新しいタスクを追加する。
- `Skill(style)` — Notion のタスク・ノートの文体ガイドラインを提供する（他スキルから参照）。

いずれも Notion への書き込み前に内容を提示し、承認を得てから実行する。

### Skills

`agents/claude/skills/` 配下のスキル。`make link-claude` でプラグインのスキルと並べて `~/.claude/skills/` にリンクする（OpenRouter 向けは対象外）。

- `Skill(homebrew-update)` — Homebrew を更新し、指定したリポジトリの `Brewfile` に反映して push する。

### Statusline

- [ステータスラインをカスタマイズする - Claude Code Docs](https://code.claude.com/docs/ja/statusline)
  - [sirmalloc/ccstatusline: 🚀 Beautiful highly customizable statusline for Claude Code CLI with powerline support, themes, and more.](https://github.com/sirmalloc/ccstatusline)

## Codex

Codex CLI は trust 設定（`[projects."…"]`）などの端末ローカル状態を、選択中の設定ファイルに自動で書き込む。共通設定とローカル状態を分けて管理する。

- 共通設定: `agents/codex/config.toml`
  - `~/.codex/config.toml` へリンク
- 接続先: OpenRouter
- ローカル状態: `~/.codex/local.config.toml`（git 管理外）
  - `config.toml` の上に重なり、trust などの書き込み先になる

## Gemini
