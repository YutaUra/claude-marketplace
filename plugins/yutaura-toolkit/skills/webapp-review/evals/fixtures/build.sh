#!/usr/bin/env bash
# 使い方: build.sh <case> <dest>
# <dest>/repo に main（base）と feature ブランチ（base + overlay）を持つ git リポジトリを作り、
# <dest>/PR.md に PR の説明を置く。PR の説明をリポジトリの外に置くのは、git diff に混ざらないようにするため。
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
case_dir="$here/$1"
dest="$2"
[ -d "$case_dir/overlay" ] || { echo "unknown case: $1" >&2; exit 1; }
mkdir -p "$dest/repo"
cp -R "$here/base/." "$dest/repo/"
cd "$dest/repo"
export GIT_AUTHOR_NAME=dev GIT_AUTHOR_EMAIL=dev@tasklane.example GIT_COMMITTER_NAME=dev GIT_COMMITTER_EMAIL=dev@tasklane.example
export GIT_AUTHOR_DATE="2026-11-02T10:00:00+09:00" GIT_COMMITTER_DATE="2026-11-02T10:00:00+09:00"
git init -q -b main
git add -A
git commit -q -m "tasklane の初期実装"
git checkout -q -b "$(cat "$case_dir/branch.txt")"
cp -R "$case_dir/overlay/." .
git add -A
export GIT_AUTHOR_DATE="2026-11-20T15:00:00+09:00" GIT_COMMITTER_DATE="2026-11-20T15:00:00+09:00"
git commit -q -F "$case_dir/commit-msg.txt"
cp "$case_dir/PR.md" "$dest/PR.md"
