#!/usr/bin/env bash
set -u
hook="$(cd "$(dirname "$0")" && pwd)/task-guidance.sh"
fail=0

assert() {
  local name="$1" cond="$2"
  if eval "$cond"; then echo "ok   - $name"; else echo "FAIL - $name"; fail=1; fi
}

run_with_source() {
  printf '{"hook_event_name":"SessionStart","source":"%s"}' "$1" | bash "$hook"
}

for source in startup resume clear compact; do
  out=$(run_with_source "$source"); code=$?
  assert "$source: TaskCreate を積極的に使う指示を Markdown のまま出力する" \
    '[ $code -eq 0 ] && [[ "$out" == "##"* ]] && [[ "$out" == *"TaskCreate"* ]]'
done

out=$(run_with_source compact)
assert "compact のときだけ TaskList で既存タスクを確認する再開指示を加える" '[[ "$out" == *"TaskList"* ]]'

out=$(run_with_source startup)
assert "startup では再開指示を出さない" '[[ "$out" != *"TaskList"* ]]'

out=$(printf '{"source" : "compact"}' | bash "$hook")
assert "JSON の空白の有無にかかわらず compact を判定する" '[[ "$out" == *"TaskList"* ]]'

out=$(printf 'not json' | bash "$hook"); code=$?
assert "壊れた入力でも成功し、基本の指示は出力する" '[ $code -eq 0 ] && [[ "$out" == *"TaskCreate"* ]] && [[ "$out" != *"TaskList"* ]]'

exit $fail
