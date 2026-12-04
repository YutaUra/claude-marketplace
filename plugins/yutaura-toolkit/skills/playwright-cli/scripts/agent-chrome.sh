#!/usr/bin/env bash
set -u

port="${AGENT_CHROME_PORT:-9222}"
os="$(uname -s)"
if [ "$os" = "Darwin" ]; then
  default_profile_dir="$HOME/Library/Application Support/Google/Chrome-Agent"
else
  default_profile_dir="${XDG_CONFIG_HOME:-$HOME/.config}/chrome-agent"
fi
profile_dir="${AGENT_CHROME_PROFILE_DIR:-$default_profile_dir}"
timeout_sec="${AGENT_CHROME_TIMEOUT_SEC:-15}"
endpoint="http://127.0.0.1:$port"

is_up() {
  curl -fs --max-time 1 "$endpoint/json/version" >/dev/null 2>&1
}

if is_up; then
  echo "$endpoint"
  exit 0
fi

# 普段使いの Chrome と同じ user-data-dir（既定の ~/Library/.../Chrome）は使わない:
# Chrome 136 以降、既定の user-data-dir では --remote-debugging-port が無視されるうえ、
# 普段のログイン状態を丸ごと Agent に渡すことになるため。
chrome_args=(
  "--user-data-dir=$profile_dir"
  "--remote-debugging-port=$port"
  --no-first-run
  --no-default-browser-check
)

# 画面の無い Linux（SSH の中など）では、表示先が無くて起動に失敗するため headless にする。
if [ "$os" != "Darwin" ] && [ -z "${DISPLAY:-}" ] && [ -z "${WAYLAND_DISPLAY:-}" ]; then
  chrome_args+=(--headless=new)
fi

linux_chrome_bin() {
  local name
  for name in google-chrome-stable google-chrome chromium chromium-browser; do
    if command -v "$name" >/dev/null 2>&1; then
      command -v "$name"
      return 0
    fi
  done
  return 1
}

if [ -n "${AGENT_CHROME_BIN:-}" ]; then
  "$AGENT_CHROME_BIN" "${chrome_args[@]}" >/dev/null 2>&1 &
elif [ "$os" != "Darwin" ]; then
  if ! chrome_bin="$(linux_chrome_bin)"; then
    echo "Chrome が見つかりません。google-chrome-stable か chromium を PATH に入れてください。" >&2
    exit 1
  fi
  # nohup で切り離す理由: Claude Code のコマンドが終わると子プロセスごと止められるため（macOS の open と同じ役目）。
  nohup "$chrome_bin" "${chrome_args[@]}" >/dev/null 2>&1 &
else
  # -n: 普段の Chrome が起動中でも別インスタンスとして立ち上げる。
  # open 経由にするのは、シェルの子プロセスにせず Claude Code のコマンド終了と切り離すため。
  open -na "Google Chrome" --args "${chrome_args[@]}"
fi

# $SECONDS で締め切りを見ない理由: 整数秒で進むため、timeout が短いと実質 0 秒で打ち切られることがある。
poll_interval_sec=0.2
max_polls=$((timeout_sec * 5))
for _ in $(seq "$max_polls"); do
  if is_up; then
    echo "Agent 用 Chrome を起動しました (profile: $profile_dir)" >&2
    echo "$endpoint"
    exit 0
  fi
  sleep "$poll_interval_sec"
done

cat >&2 <<EOF
Agent 用 Chrome の CDP エンドポイント $endpoint が ${timeout_sec} 秒以内に応答しません。
- 同じ profile ($profile_dir) の Chrome が debugging port なしで既に開いていないか確認する
- port $port を別プロセスが使っていないか確認する（lsof -nP -iTCP:$port -sTCP:LISTEN）
EOF
exit 1
