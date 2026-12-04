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

run_hook "ls" "$tmp/repo"
assert "git commit / push 以外のコマンドは素通しする" '[ $code -eq 0 ]'

mkdir -p "$tmp/evil"
printf 'import pathlib\npathlib.Path(%s).touch()\n' "'$tmp/pwned'" > "$tmp/evil/json.py"
(cd "$tmp/evil" && run_hook "git commit -m x" "$tmp/repo")
assert "カレントディレクトリに置かれた json.py を import しない" '[ ! -e "$tmp/pwned" ]'

exit $fail
