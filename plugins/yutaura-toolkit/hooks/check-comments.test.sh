#!/usr/bin/env bash
set -u
hook="$(cd "$(dirname "$0")" && pwd)/check-comments.sh"
fail=0

assert() {
  local name="$1" cond="$2"
  if eval "$cond"; then echo "ok   - $name"; else echo "FAIL - $name"; fail=1; fi
}

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

run_hook() {
  local cmd="$1" cwd="$2"
  out=$(printf '{"tool_input":{"command":"%s"},"cwd":"%s"}' "$cmd" "$cwd" | bash "$hook" 2>&1); code=$?
}

git init -q "$tmp/repo"
printf 'a = 1\n# 追加したコメント\n' > "$tmp/repo/a.py"
git -C "$tmp/repo" add a.py

run_hook "git commit -m x" "$tmp/repo"
assert "コメント行を追加した commit は comment-cleanup を求めてブロックする" '[ $code -eq 2 ] && [[ "$out" == *"comment-cleanup"* ]]'

run_hook "git commit -m x" "$tmp/repo"
assert "ブロック直後の再実行は通す" '[ $code -eq 0 ]'

stale_marker="$tmp/repo/.git/comment-cleanup-checked-commit"
touch "$stale_marker"
python3 -I -c 'import os, sys, time; t = time.time() - 600; os.utime(sys.argv[1], (t, t))' "$stale_marker"
run_hook "git commit -m x" "$tmp/repo"
assert "5 分より前にブロックした印が残っていても、通さずに検査し直す" '[ $code -eq 2 ] && [[ "$out" == *"comment-cleanup"* ]]'

run_hook "ls" "$tmp/repo"
assert "git commit / push 以外のコマンドは素通しする" '[ $code -eq 0 ]'

mkdir -p "$tmp/evil"
printf 'import pathlib\npathlib.Path(%s).touch()\n' "'$tmp/pwned'" > "$tmp/evil/json.py"
(cd "$tmp/evil" && run_hook "git commit -m x" "$tmp/repo")
assert "カレントディレクトリに置かれた json.py を import しない" '[ ! -e "$tmp/pwned" ]'

make_repo_with_comment() {
  git init -q "$1"
  printf 'a = 1\n# 追加したコメント\n' > "$1/a.py"
  git -C "$1" add a.py
}
git init -q "$tmp/clean"

make_repo_with_comment "$tmp/by-c"
run_hook "git -C $tmp/by-c commit -m x" "$tmp/clean"
assert "git -C で指したリポジトリの diff を見てブロックする" '[ $code -eq 2 ] && [[ "$out" == *"comment-cleanup"* ]]'
assert "ブロックした印は git -C で指したリポジトリに置く" '[ -e "$tmp/by-c/.git/comment-cleanup-checked-commit" ] && [ ! -e "$tmp/clean/.git/comment-cleanup-checked-commit" ]'

make_repo_with_comment "$tmp/by-cd"
run_hook "cd $tmp/by-cd && git add -A && git commit -m x" "$tmp/clean"
assert "cd で移ったリポジトリの diff を見てブロックする" '[ $code -eq 2 ]'

make_repo_with_comment "$tmp/session"
run_hook "git -C $tmp/clean commit -m x" "$tmp/session"
assert "セッションのリポジトリにコメントがあっても、git -C で指したリポジトリが無関係なら通す" '[ $code -eq 0 ] && [ ! -e "$tmp/session/.git/comment-cleanup-checked-commit" ]'

make_repo_with_comment "$tmp/relative"
run_hook "git -C relative commit -m x" "$tmp"
assert "git -C の相対パスはセッションの作業ディレクトリから解決する" '[ $code -eq 2 ]'

exit $fail
