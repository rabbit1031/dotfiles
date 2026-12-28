#!/bin/bash
# Homebrew を更新し、Brewfile に反映して push する
# 使い方: update.sh <Brewfile のリポジトリ>
set -euo pipefail
cd "${1:?Brewfile のリポジトリを引数で指定してください}"
git ls-files --error-unmatch Brewfile >/dev/null # 指定先の誤りはここで止める
[ "$(git branch --show-current)" = main ] || { echo "main ブランチではありません" >&2; exit 1; }

# 自分で更新できるアプリ（auto_updates の cask）まで、無人実行で差し替える必要はない
# シェル側で greedy が設定されていると、除外したい cask まで更新されるため解除する
export HOMEBREW_NO_UPGRADE_AUTO_UPDATES_CASKS=1
unset HOMEBREW_UPGRADE_GREEDY HOMEBREW_UPGRADE_GREEDY_CASKS

before=$(brew list --versions)

status=0
brew update && brew upgrade --yes --no-quit || status=$? # 失敗しても Brewfile は反映する

echo "== 更新されたパッケージ"
diff -U0 -L 更新前 -L 更新後 <(echo "$before") <(brew list --versions) || true # 差分があると終了コード1

git pull --ff-only
brew bundle dump --force --file=Brewfile --no-describe
git --no-pager diff --exit-code -- Brewfile || git commit -m "chore: update Brewfile" Brewfile
git push
exit "$status"
