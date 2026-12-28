---
name: homebrew-update
description: Homebrew のパッケージを更新し、Brewfile に反映して push する。ユーザーや定期タスクが「homebrew を更新して」「homebrew-update」と明示的に指示したときのみ使用する。
argument-hint: <Brewfile のリポジトリの絶対パス>
---

# homebrew-update

次のコマンドを、そのまま単独で実行する（`cd` やパイプを付けない）。

```bash
~/.claude/skills/homebrew-update/update.sh "$ARGUMENTS"
```

- 引数が空でもパスを補わない（スクリプトが異常終了する）
- `run_in_background: true`、`timeout: 3600000` を指定し、完了を待ってから報告する
- `brew upgrade` と、`Brewfile` のコミット・push は、ユーザー承認済み

## 報告

コマンドの出力をもとに、次を日本語で簡潔に報告する。差分がない項目は「なし」と書く。
失敗した場合も同じ項目を報告し、修復、再実行、git や `brew` の追加操作はしない。

- 結果: 成功、または失敗（失敗した処理とエラー内容）
- 更新されたパッケージ: 「== 更新されたパッケージ」の unified diff をもとに、下の表にする。`-` 行が更新前、`+` 行が更新後で、片方にしかないパッケージは他方を `-` にする

  | パッケージ | 更新前 | 更新後 |
  | --- | --- | --- |
- `Brewfile` の差分: `git diff` の unified diff を、そのまま `diff` のコードブロックで貼る
- push: 完了、対象なし、失敗、未実行のいずれか

## 定期実行

Claude デスクトップのローカル定期タスク（毎日、Worktree オフ）。
Prompt は `/homebrew-update <Brewfile のリポジトリの絶対パス>`。
