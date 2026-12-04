#!/usr/bin/env bash
set -u
script="$(cd "$(dirname "$0")" && pwd)/agent-chrome.sh"
fail=0

assert() {
  local name="$1" cond="$2"
  if eval "$cond"; then echo "ok   - $name"; else echo "FAIL - $name"; fail=1; fi
}

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

# curl の代役: $tmp/<case>/up があるときだけ CDP エンドポイントが応答したことにする
# Chrome の代役: 受け取った引数を記録し、up を作る（作らない版も用意する）
setup_case() {
  local dir="$tmp/$1"
  mkdir -p "$dir/bin"
  cat >"$dir/bin/curl" <<EOF
#!/usr/bin/env bash
[ -e "$dir/up" ] && echo '{"Browser":"Chrome/fake"}' && exit 0
exit 7
EOF
  cat >"$dir/chrome" <<EOF
#!/usr/bin/env bash
printf '%s\n' "\$@" >"$dir/args"
touch "$dir/up"
EOF
  cat >"$dir/chrome-hang" <<EOF
#!/usr/bin/env bash
printf '%s\n' "\$@" >"$dir/args"
EOF
  chmod +x "$dir/bin/curl" "$dir/chrome" "$dir/chrome-hang"
  echo "$dir"
}

run_case() {
  local dir="$1" bin="$2"; shift 2
  env PATH="$dir/bin:$PATH" AGENT_CHROME_BIN="$bin" AGENT_CHROME_TIMEOUT_SEC=1 "$@" bash "$script" 2>&1
}

dir=$(setup_case already-up); touch "$dir/up"
out=$(run_case "$dir" "$dir/chrome"); code=$?
assert "エンドポイントが既に応答するなら Chrome を起動せず URL を出力する" \
  '[ $code -eq 0 ] && [ "$out" = "http://127.0.0.1:9222" ] && [ ! -e "$dir/args" ]'

dir=$(setup_case launch)
out=$(run_case "$dir" "$dir/chrome" AGENT_CHROME_PROFILE_DIR="$dir/profile"); code=$?
assert "応答しないなら専用 profile と debugging port を付けて起動し、応答後に URL を出力する" \
  '[ $code -eq 0 ] && [ "$(echo "$out" | tail -n1)" = "http://127.0.0.1:9222" ] && rg -qxF -- "--user-data-dir=$dir/profile" "$dir/args" && rg -qxF -- "--remote-debugging-port=9222" "$dir/args"'

dir=$(setup_case custom-port)
out=$(run_case "$dir" "$dir/chrome" AGENT_CHROME_PORT=9333 AGENT_CHROME_PROFILE_DIR="$dir/profile"); code=$?
assert "AGENT_CHROME_PORT で port を変えられる" \
  '[ $code -eq 0 ] && [ "$(echo "$out" | tail -n1)" = "http://127.0.0.1:9333" ] && rg -qxF -- "--remote-debugging-port=9333" "$dir/args"'

dir=$(setup_case timeout)
out=$(run_case "$dir" "$dir/chrome-hang" AGENT_CHROME_PROFILE_DIR="$dir/profile"); code=$?
assert "起動しても応答しなければ非 0 で終わり、原因の手がかりを出す" \
  '[ $code -ne 0 ] && [[ "$out" == *"応答しません"* ]]'

exit $fail
