#!/usr/bin/env bash
# /steward を使わない理由: ユーザーが手で打った行からしか始まらず、hook や Claude からは起動できないため。
# CronCreate で定期プロンプトにしない理由: 何も起きていない間も毎回 LLM が動き、セッションの待機を占有するため。
# plugin の monitors を使わない理由: session_id が渡らず「このセッションで触った PR」に絞れないため。
# Stop でも起動する理由: 通知で watcher は終わるので、Claude が push せずに止まると監視が途切れるため。
set -u

input=$(cat)

# 全 Bash と全 Stop で起動されるため、無関係な呼び出しは python を起こさず組み込みだけで抜ける
case "$input" in
  *'"Stop"'*|*gh*pr*|*gh*api*|*git*push*) ;;
  *) exit 0 ;;
esac

# -I: cwd（clone した任意のリポジトリ）の json.py 等で任意コードを実行させないため
parsed=$(printf '%s' "$input" | python3 -I -c '
import json, re, sys
d = json.load(sys.stdin)
ti = d.get("tool_input") or {}
tr = d.get("tool_response")
stdout = (tr.get("stdout", "") if isinstance(tr, dict) else "") or ""
m = re.search(r"https://[^\s#]+/pull/[0-9]+", stdout)
ids = ["ic:" + x for x in re.findall(r"#issuecomment-([0-9]+)", stdout)]
ids += ["rv:" + x for x in re.findall(r"#pullrequestreview-([0-9]+)", stdout)]
ids += ["rv:" + x for x in re.findall(r"\"pull_request_review_id\"\s*:\s*([0-9]+)", stdout)]
for v in (d.get("session_id", ""), d.get("cwd", ""), d.get("hook_event_name", ""), d.get("tool_name", ""),
          ti.get("command", ""), m.group(0) if m else "", " ".join(ids)):
    print(str(v).replace("\n", " "))
' 2>/dev/null) || exit 0
session=$(printf '%s\n' "$parsed" | sed -n 1p)
cwd=$(printf '%s\n' "$parsed" | sed -n 2p)
event=$(printf '%s\n' "$parsed" | sed -n 3p)
tool=$(printf '%s\n' "$parsed" | sed -n 4p)
cmd=$(printf '%s\n' "$parsed" | sed -n 5p)
pr_url_in_stdout=$(printf '%s\n' "$parsed" | sed -n 6p)
posted_ids=$(printf '%s\n' "$parsed" | sed -n 7p)

state_root="${TMPDIR:-/tmp}/claude-pr-watch/${session:-unknown-session}"

interval="${PR_WATCH_INTERVAL:-60}"
fresh_interval="${PR_WATCH_FRESH_INTERVAL:-15}"
fresh_seconds="${PR_WATCH_FRESH_SECONDS:-900}"
# gh event listen が動いている間の保険のポーリング間隔。会話タブのコメントにはイベントが無く、これでしか拾えない
safety_interval="${PR_WATCH_SAFETY_INTERVAL:-600}"
tick="${PR_WATCH_TICK:-2}"
max_seconds="${PR_WATCH_MAX_SECONDS:-43200}"
events='com.github.pull_request.merge_conflict.v1,com.github.pull_request.check_suite.status.changed.v1,com.github.pull_request.review.submitted.v1,com.github.pull_request.state.changed.v1,com.github.pull_request.head.changed.v1'

url_key() { printf '%s' "${1#https://}" | tr -c '[:alnum:].\n-' '_'; }
alive() { [ -f "$1" ] && kill -0 "$(cat "$1" 2>/dev/null)" 2>/dev/null; }
# GNU stat を先に試す理由: GNU の stat -f は「ファイルシステム情報」を exit 0 で出力するため、BSD 形式を先に書くと Linux で数値が取れない
mtime() { stat -c %Y "$1" 2>/dev/null || stat -f %m "$1" 2>/dev/null || echo 0; }

delete_subscriptions() {
  gh event subscription list 2>/dev/null | awk -F'\t' -v u="$1" '$2 == u { print $1 }' |
    while read -r sub; do gh event subscription delete "$sub" >/dev/null 2>&1; done
}

evaluate() {
  python3 -I -c '
import json, os, re, sys
pr = json.loads(sys.argv[1])
rows = lambda s: [json.loads(l) for l in s.splitlines() if l.strip()]
reviews, comments, since, mine_path = rows(sys.argv[2]), rows(sys.argv[3]), sys.argv[4], sys.argv[5]
mine = set(open(mine_path).read().split()) if os.path.exists(mine_path) else set()
FAILED = {"FAILURE", "TIMED_OUT", "STARTUP_FAILURE", "ACTION_REQUIRED", "ERROR"}
failed = []
for c in pr.get("statusCheckRollup") or []:
    if c.get("__typename") == "StatusContext":
        bad, name = c.get("state") in FAILED, c.get("context", "")
    else:
        bad, name = c.get("conclusion") in FAILED, c.get("name", "")
    # チェック名は workflow や外部 app が自由に付けられ、通知文を経由した指示の注入に使えるため安全な文字と長さに絞る
    name = re.sub(r"[^A-Za-z0-9 _./:()\[\]-]", "", name).strip()[:60] or "(名前を表示できないチェック)"
    if bad and name not in failed:
        failed.append(name)
# 作者名ではなく投稿 ID で Claude 自身を除く理由: Claude はユーザーの gh 認証で書き込むので、
# 作者名で除外するとユーザー本人のコメントまで捨ててしまうため
items = [("rv:%s" % r.get("id"), r.get("submitted_at") or "", r) for r in reviews]
items += [("ic:%s" % c.get("id"), c.get("created_at") or "", c) for c in comments]
authors, latest = [], ""
for key, ts, it in items:
    login = (it.get("user") or {}).get("login", "")
    if ts and ts > since and key not in mine and login:
        if login not in authors:
            authors.append(login)
        latest = max(latest, ts)
print(pr.get("state", ""))
print(pr.get("headRefOid", ""))
print("1" if pr.get("mergeable") == "CONFLICTING" else "0")
print(", ".join(failed))
print(", ".join(authors))
print(latest)
' "$@"
}

# 直させずに提案で止める理由: auto mode では hook の通知や PR コメントはユーザーの指示とみなされず push が拒否される。
# PR コメントを根拠に書き込ませるとプロンプトインジェクションの経路にもなる
guard='ユーザーの了承を得るまで、ファイルの編集・commit・push・PR への返信はしないこと（原因を調べるための読み取りは構わない）。PR のマージ・承認・auto-merge の有効化はしないこと（マージはユーザーが行う）。'

watch_pr() {
  local url="$1" msg_dir="$2"
  local key; key=$(url_key "$url")
  local dir="$state_root"
  local touched="$dir/$key.touched" since_file="$dir/$key.since" done_file="$dir/$key.done"
  # 通知済みの記録。watcher は通知のたびに終了して再起動するため、ファイルに持ち越して二重通知を防ぐ
  local ci_notified="$dir/$key.ci" conflict_notified="$dir/$key.conflict"
  echo "$url" > "$dir/$key.url"
  # 監視開始より前のレビューは、作成者がすでに読んだ前提で通知しない
  [ -s "$since_file" ] || date -u +%Y-%m-%dT%H:%M:%SZ > "$since_file"

  local host owner repo num
  if [[ "$url" =~ ^https://([^/]+)/([^/]+)/([^/]+)/pull/([0-9]+)$ ]]; then
    host=${BASH_REMATCH[1]}; owner=${BASH_REMATCH[2]}; repo=${BASH_REMATCH[3]}; num=${BASH_REMATCH[4]}
  else
    return 0
  fi
  local api=(api)
  [ "$host" = github.com ] || api+=(--hostname "$host")

  local ev_out="$dir/$key.events" ev_err="$dir/$key.events.err"
  : > "$ev_out"; : > "$ev_err"
  gh event listen --resource "$url" --event "$events" --follow --jq .type >"$ev_out" 2>"$ev_err" &
  local listener=$!
  trap 'kill "$listener" 2>/dev/null' EXIT
  trap 'exit 143' TERM

  local start now last_eval=-1 listening=0 ev_size=0 size period due
  start=$(date +%s)
  while :; do
    now=$(date +%s)
    if [ $((now - start)) -gt "$max_seconds" ]; then
      touch "$done_file"
      delete_subscriptions "$url"
      return 0
    fi

    due=0
    [ "$last_eval" -lt 0 ] && due=1
    if kill -0 "$listener" 2>/dev/null; then
      period=$safety_interval
      # 受信開始より前の変化は届かないので、開始を確認した時点で一度読み直す
      if [ "$listening" = 0 ] && grep -q 'Listening' "$ev_err" 2>/dev/null; then
        listening=1; due=1
      fi
      size=$(wc -c < "$ev_out" | tr -d ' ')
      if [ "$size" != "$ev_size" ]; then ev_size=$size; due=1; fi
    elif [ $((now - $(mtime "$touched"))) -lt "$fresh_seconds" ]; then
      period=$fresh_interval
    else
      period=$interval
    fi
    [ "$last_eval" -ge 0 ] && [ $((now - last_eval)) -ge "$period" ] && due=1

    if [ "$due" = 1 ]; then
      last_eval=$now
      local raw reviews comments result=""
      if raw=$(gh pr view "$url" --json state,mergeable,headRefOid,statusCheckRollup 2>/dev/null) &&
         reviews=$(gh "${api[@]}" "repos/$owner/$repo/pulls/$num/reviews" --paginate --jq '.[]' 2>/dev/null) &&
         comments=$(gh "${api[@]}" "repos/$owner/$repo/issues/$num/comments" --paginate --jq '.[]' 2>/dev/null); then
        result=$(evaluate "$raw" "$reviews" "$comments" "$(cat "$since_file")" "$dir/mine" 2>/dev/null)
      fi

      if [ -n "$result" ]; then
        local pr_state head conflict failed authors latest msg=""
        pr_state=$(printf '%s\n' "$result" | sed -n 1p)
        head=$(printf '%s\n' "$result" | sed -n 2p)
        conflict=$(printf '%s\n' "$result" | sed -n 3p)
        failed=$(printf '%s\n' "$result" | sed -n 4p)
        authors=$(printf '%s\n' "$result" | sed -n 5p)
        latest=$(printf '%s\n' "$result" | sed -n 6p)

        case "$pr_state" in
          MERGED|CLOSED)
            touch "$done_file"
            delete_subscriptions "$url"
            if [ "$pr_state" = MERGED ]; then
              echo "[pr-watch hook] このセッションで作成・更新した PR $url がマージされました。ユーザーに報告してください。監視は終了します。" > "$msg_dir/$key"
            else
              echo "[pr-watch hook] このセッションで作成・更新した PR $url がマージされずにクローズされました。ユーザーに報告してください。監視は終了します。" > "$msg_dir/$key"
            fi
            return 2 ;;
        esac

        if [ "$conflict" = 1 ] && [ "$(cat "$conflict_notified" 2>/dev/null)" != "$head" ]; then
          echo "$head" > "$conflict_notified"
          msg+="- ベースブランチとコンフリクトしています。git fetch と git merge-tree などでぶつかっている箇所を調べ、解消方針（どちらの変更をどう残すか、判断が要る箇所）をまとめて「解消しますか？」とユーザーに提案してください。"$'\n'
        fi
        if [ -n "$failed" ] && [ "$(cat "$ci_notified" 2>/dev/null)" != "$head" ]; then
          echo "$head" > "$ci_notified"
          msg+="- CI が失敗しています（$failed）。gh pr checks / gh run view --log-failed で原因を調べ、原因と修正方針をまとめて「直しますか？」とユーザーに提案してください。変更と無関係な失敗（flaky・インフラ障害）に見える場合は、その見立てを伝えて再実行するかを尋ねること。"$'\n'
        fi
        if [ -n "$authors" ]; then
          echo "$latest" > "$since_file"
          msg+="- 新しいレビュー・コメントが届きました（$authors）。gh pr view $url --comments と gh api repos/$owner/$repo/pulls/$num/comments で内容を読み、指摘ごとの対応方針（直す / 返信だけ / 見送る）をまとめて「対応しますか？」とユーザーに提案してください。了承後に返信するときは gh pr comment か gh api で行うこと（hook が Claude 自身の返信を見分けるため）。"$'\n'
        fi

        if [ -n "$msg" ]; then
          {
            echo "[pr-watch hook] このセッションで作成・更新した PR $url に対応が必要です。"
            printf '%s' "$msg"
            echo "$guard"
            echo "このターンを終えると同じ PR の監視は自動で再開されます。"
          } > "$msg_dir/$key"
          return 2
        fi
      fi
    fi
    sleep "$tick"
  done
}

# wait -n を使わない理由: macOS 標準の bash 3.2 には無いため
run_watchers() {
  mkdir -p "$state_root" 2>/dev/null || exit 0
  local msg_dir; msg_dir=$(mktemp -d "$state_root/msg.XXXXXX") || exit 0
  local pids=() keys=() url key i
  for url in "$@"; do
    key=$(url_key "$url")
    watch_pr "$url" "$msg_dir" &
    pids+=($!); keys+=("$key")
    echo "$!" > "$state_root/$key.pid"
  done
  cleanup() {
    for i in "${!pids[@]}"; do
      kill "${pids[$i]}" 2>/dev/null
      [ "$(cat "$state_root/${keys[$i]}.pid" 2>/dev/null)" = "${pids[$i]}" ] && rm -f "$state_root/${keys[$i]}.pid"
    done
    rm -rf "$msg_dir"
  }
  trap cleanup EXIT
  trap 'exit 143' TERM INT

  local running f
  while :; do
    for f in "$msg_dir"/*; do
      [ -s "$f" ] || continue
      cat "$f" >&2
      exit 2
    done
    running=0
    for i in "${!pids[@]}"; do kill -0 "${pids[$i]}" 2>/dev/null && running=1; done
    if [ "$running" = 0 ]; then
      for f in "$msg_dir"/*; do [ -s "$f" ] && { cat "$f" >&2; exit 2; }; done
      exit 0
    fi
    sleep "$tick"
  done
}

if [ "$event" = Stop ]; then
  [ -d "$state_root" ] || exit 0
  urls=()
  for f in "$state_root"/*.url; do
    [ -f "$f" ] || continue
    key=$(basename "$f" .url)
    [ -e "$state_root/$key.done" ] && continue
    alive "$state_root/$key.pid" && continue
    urls+=("$(cat "$f")")
  done
  [ "${#urls[@]}" -gt 0 ] || exit 0
  cd "${cwd:-.}" 2>/dev/null || exit 0
  run_watchers "${urls[@]}"
fi

[ "$tool" = "Bash" ] || exit 0

sep='(^|[;&|[:space:]])'
if [ -n "$posted_ids" ] &&
   printf '%s' "$cmd" | grep -qE "${sep}gh[[:space:]]+(pr[[:space:]]+(comment|review)|api)([[:space:]]|$)"; then
  mkdir -p "$state_root" 2>/dev/null && printf '%s\n' $posted_ids >> "$state_root/mine"
fi

selector=()
created_url=""
if printf '%s' "$cmd" | grep -qE "${sep}gh[[:space:]]+pr[[:space:]]+create([[:space:]]|$)"; then
  # 作成に失敗した場合は stdout に URL が出ないので、それで成否を判定する
  [ -n "$pr_url_in_stdout" ] || exit 0
  created_url=$pr_url_in_stdout
elif printf '%s' "$cmd" | grep -qE "${sep}gh[[:space:]]+pr[[:space:]]+(edit|comment)([[:space:]]|$)"; then
  # comment も対象にする理由: レビューへの返信だけで push しない場合でも、すぐに監視を再開するため
  target=$(printf '%s' "$cmd" | sed -nE 's/.*gh[[:space:]]+pr[[:space:]]+(edit|comment)[[:space:]]+([^-[:space:]][^[:space:];&|]*).*/\2/p')
  [ -n "$target" ] && selector+=("$target")
  repo=$(printf '%s' "$cmd" | sed -nE 's/.*(-R|--repo)[=[:space:]]+([^[:space:];&|]+).*/\2/p')
  [ -n "$repo" ] && selector+=(-R "$repo")
elif printf '%s' "$cmd" | grep -qE "${sep}git([[:space:]]+-[^[:space:]]+)*[[:space:]]+push([[:space:]]|$)"; then
  # 引数なしの gh pr view は cwd の現在ブランチの PR を指す
  :
else
  exit 0
fi

cd "${cwd:-.}" 2>/dev/null || exit 0
if [ -n "$created_url" ]; then
  url="$created_url"
else
  url=$(gh pr view "${selector[@]}" --json url --jq .url 2>/dev/null) || exit 0
fi
[ -n "$url" ] || exit 0

key=$(url_key "$url")
mkdir -p "$state_root" 2>/dev/null || exit 0
# 監視中の watcher がいても「直前に操作した」ことは伝えたいので、pid 確認より先に更新する
touch "$state_root/$key.touched"
# 明示的に操作した PR は、以前に監視を終えていても（再オープン等）監視し直す
rm -f "$state_root/$key.done"
alive "$state_root/$key.pid" && exit 0
run_watchers "$url"
