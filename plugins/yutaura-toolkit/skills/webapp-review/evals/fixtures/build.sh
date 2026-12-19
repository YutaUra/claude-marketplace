#!/usr/bin/env bash
# <dest>/repo に main（base）と feature ブランチ（base + overlay）を持つ git リポジトリを作り、
# <dest>/PR.md に PR の説明を置く。PR の説明をリポジトリの外に置くのは、git diff に混ざらないようにするため。
set -euo pipefail

usage() {
  cat >&2 <<'EOF'
使い方: build.sh <case> <dest>
  <case>  fixtures の下のケース名（英小文字・数字・ハイフン。先頭は英小文字か数字）
  <dest>  出力先。<dest>/repo が既にあれば止まる
EOF
  exit 1
}

[ $# -eq 2 ] || usage
case_name="$1"
[[ "$case_name" =~ ^[a-z0-9][a-z0-9-]*$ ]] || { echo "case 名が不正: $case_name" >&2; usage; }
[[ "$2" != -* ]] || { echo "dest が '-' で始まっている: $2（./ を前に付ける）" >&2; usage; }

here="$(cd "$(dirname "$0")" && pwd)"
case_dir="$here/$case_name"
for f in overlay sha.txt branch.txt commit-msg.txt PR.md; do
  [ -e "$case_dir/$f" ] || { echo "unknown case: $case_name（$f が無い）" >&2; exit 1; }
done

# 途中で cd するので、相対パスの dest は最初に絶対パスにしておく
mkdir -p -- "$2"
dest="$(cd -- "$2" && pwd)"
# 既存の repo に上書きすると、前の試行の履歴やファイルが混ざった題材で走ってしまう
[ ! -e "$dest/repo" ] || { echo "$dest/repo が既にある。空の dest を指定する" >&2; exit 1; }

# 呼び出し元の git 環境（別リポジトリを指す GIT_DIR など・利用者の設定の署名や hook や fsmonitor）で、
# 別の場所に commit したり、commit が失敗したり、SHA が変わったりしないようにする
unset GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE GIT_OBJECT_DIRECTORY GIT_ALTERNATE_OBJECT_DIRECTORIES GIT_COMMON_DIR
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1
g() { git -c commit.gpgsign=false -c core.hooksPath=/dev/null "$@"; }

# 一時ディレクトリで組み立て、照合が通ったときだけ repo と PR.md を置く。
# 失敗の途中の残骸があると、再実行が「repo が既にある」で止まり、照合に失敗した題材を使われかねないため
build="$(mktemp -d "$dest/.build.XXXXXX")"
trap 'rm -rf "$build"' EXIT

mkdir "$build/repo"
cp -R "$here/base/." "$build/repo/"
cd "$build/repo"
export GIT_AUTHOR_NAME=dev GIT_AUTHOR_EMAIL=dev@tasklane.example GIT_COMMITTER_NAME=dev GIT_COMMITTER_EMAIL=dev@tasklane.example
export GIT_AUTHOR_DATE="2026-11-02T10:00:00+09:00" GIT_COMMITTER_DATE="2026-11-02T10:00:00+09:00"
g init -q -b main
g add -A
g commit -q -m "tasklane の初期実装"
g checkout -q -b "$(cat "$case_dir/branch.txt")"
cp -R "$case_dir/overlay/." .
g add -A
export GIT_AUTHOR_DATE="2026-11-20T15:00:00+09:00" GIT_COMMITTER_DATE="2026-11-20T15:00:00+09:00"
g commit -q -F "$case_dir/commit-msg.txt"
cp "$case_dir/PR.md" "$build/PR.md"

# 既知の SHA と照合し、fixture が黙って変わった題材で eval を回さないようにする
expected_main="$(sed -n 's/^main //p' "$case_dir/sha.txt")"
expected_feature="$(sed -n 's/^feature //p' "$case_dir/sha.txt")"
actual_main="$(g rev-parse main)"
actual_feature="$(g rev-parse HEAD)"
if [ "$actual_main" != "$expected_main" ] || [ "$actual_feature" != "$expected_feature" ]; then
  echo "SHA が既知の値と合わない: main $actual_main (期待 $expected_main) / feature $actual_feature (期待 $expected_feature)" >&2
  echo "fixture の変更が意図したものなら $case_dir/sha.txt を更新する" >&2
  exit 1
fi
[ -f "$build/PR.md" ] || { echo "PR.md を作れなかった" >&2; exit 1; }

cd "$dest"
mv "$build/repo" "$dest/repo"
mv "$build/PR.md" "$dest/PR.md"
echo "built $case_name: main ${actual_main:0:7} / feature ${actual_feature:0:7} → $dest"
