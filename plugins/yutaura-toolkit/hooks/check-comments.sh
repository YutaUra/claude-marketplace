#!/usr/bin/env bash
# PreToolUse (Bash) hook: git commit / git push の直前に、diff に追加された
# コメント行を検出したら exit 2 でブロックし、comment-cleanup skill での
# 見直しを Claude に指示する。
#
# 無限ループ回避のため「1回ブロックしたら次の同種コマンドは通す」設計。
# ブロック時にマーカーファイルを .git/ 内に置き、次回はマーカーを消して許可する。
# コメント削除の判断は LLM でないと不可能なので、hook は検出のみを担う。
set -u

input=$(cat)

# cmd はスペースを含むため行区切りで受け取る（1行目: cmd, 2行目: 対象のリポジトリ）
# 対象をセッションの cwd だけで決めない理由: git -C <dir> や cd <dir> && で別のリポジトリを
# commit すると、無関係なリポジトリの diff で判定し、印もそちらに置いてしまうため。
parsed=$(printf '%s' "$input" | python3 -I -c '
import json, os, re, shlex, sys

def resolve(base, path):
    return os.path.normpath(os.path.join(base, os.path.expanduser(path)))

def target_dir(cmd, cwd):
    try:
        lex = shlex.shlex(cmd, posix=True, punctuation_chars=";&|")
        lex.whitespace_split = True
        tokens = list(lex)
    except ValueError:
        return cwd
    segments, seg = [], []
    for t in tokens + [";"]:
        if t and set(t) <= set(";&|"):
            segments.append(seg)
            seg = []
        else:
            seg.append(t)
    cur = cwd
    for seg in segments:
        while seg and re.match(r"^[A-Za-z_][A-Za-z0-9_]*=", seg[0]):
            seg = seg[1:]
        if len(seg) >= 2 and seg[0] == "cd":
            cur = resolve(cur, seg[1])
            continue
        if not seg or seg[0] != "git":
            continue
        repo, i = cur, 1
        while i < len(seg) and seg[i].startswith("-"):
            if seg[i] == "-C" and i + 1 < len(seg):
                repo = resolve(repo, seg[i + 1])
                i += 2
            elif seg[i] in ("-c", "--git-dir", "--work-tree") and i + 1 < len(seg):
                i += 2
            else:
                i += 1
        if i < len(seg) and seg[i] in ("commit", "push"):
            return repo
    return cur

d = json.load(sys.stdin)
cmd = d.get("tool_input", {}).get("command", "")
cwd = d.get("cwd", "") or "."
print(cmd.replace("\n", " "))
print(target_dir(cmd, cwd))
' 2>/dev/null) || exit 0
cmd=$(printf '%s\n' "$parsed" | sed -n 1p)
cwd=$(printf '%s\n' "$parsed" | sed -n 2p)

[ -z "${cmd:-}" ] && exit 0

# git commit / git push を含むコマンドのみ対象（メッセージ文字列内の誤検知は許容）
if printf '%s' "$cmd" | grep -qE '(^|[;&|[:space:]])git([[:space:]]+(-[Cc][[:space:]]+[^[:space:]]+|-[^[:space:]]+))*[[:space:]]+commit\b'; then
  mode="commit"
elif printf '%s' "$cmd" | grep -qE '(^|[;&|[:space:]])git([[:space:]]+(-[Cc][[:space:]]+[^[:space:]]+|-[^[:space:]]+))*[[:space:]]+push\b'; then
  mode="push"
else
  exit 0
fi

# 対象は Claude が指したリポジトリで、PreToolUse は許可の確認より前に動く。リポジトリの設定に書かれた
# コマンド（fsmonitor・外部 diff・textconv・filter・lazy fetch）を走らせないよう、git はすべてこの関数から呼ぶ。
# filter は名前ごとの設定なので、リポジトリに定義されているものを見つけて何もしない cat に差し替える。
safe_git() {
  local overrides=() name
  while IFS= read -r name; do
    [ -n "$name" ] && overrides+=(-c "filter.$name.clean=cat" -c "filter.$name.smudge=cat" -c "filter.$name.process=" -c "filter.$name.required=false")
  done < <(git -C "${cwd:-.}" config --get-regexp '^filter\..*\.(clean|smudge|process)$' 2>/dev/null | sed -E 's/^filter\.(.*)\.(clean|smudge|process) .*/\1/' | sort -u)
  # partial clone では手元にないオブジェクトを取りにいき、そのとき core.sshCommand などが走る。
  # GIT_NO_LAZY_FETCH は git 2.45 から。それより古い git でも通信そのものを禁じて止める。
  GIT_NO_LAZY_FETCH=1 git -c core.fsmonitor=false -c core.hooksPath=/dev/null -c diff.external= \
    -c protocol.allow=never -c core.sshCommand=false -c credential.helper= \
    "${overrides[@]}" -C "${cwd:-.}" "$@"
}

git_dir=$(safe_git rev-parse --git-dir 2>/dev/null) || exit 0
case "$git_dir" in
  /*) ;;
  *) git_dir="${cwd:-.}/$git_dir" ;;
esac

marker="$git_dir/comment-cleanup-checked-$mode"

# 前回このモードでブロック済みなら、今回は見直し済みとみなして通す。
# ただし commit を取りやめた場合の残留 marker が後日の無関係な commit を
# 素通りさせないよう、TTL (5分) を超えた marker は無効として再検査する
TTL_SECONDS=300
if [ -f "$marker" ]; then
  # GNU stat を先に試す理由: GNU の stat -f はファイルシステム情報を出力し、mtime が数値にならず hook が落ちるため
  mtime=$(stat -c %Y "$marker" 2>/dev/null || stat -f %m "$marker" 2>/dev/null || echo 0)
  now=$(date +%s)
  rm -f "$marker"
  if [ $((now - mtime)) -le "$TTL_SECONDS" ]; then
    exit 0
  fi
fi

# partial clone では diff が手元にないオブジェクトを取りにいき、通信のコマンドが走りうる。
# 通信の禁止はリポジトリ側のプロトコルごとの許可で上書きできるため、打ち消すのではなく diff 自体を取らない。
if safe_git config --get extensions.partialClone > /dev/null 2>&1 \
  || safe_git config --get-regexp '^remote\..*\.(promisor|partialclonefilter)$' > /dev/null 2>&1; then
  exit 0
fi

# 対象 diff を取得。markdown はコメント検出の対象外
exclude=(':(exclude)*.md' ':(exclude)*.mdx')
if [ "$mode" = "commit" ]; then
  diff=$(safe_git diff --no-ext-diff --no-textconv --cached -- . "${exclude[@]}" 2>/dev/null)
  # commit -a 等で staged が空のケースは worktree diff を見る
  if [ -z "$diff" ]; then
    diff=$(safe_git diff --no-ext-diff --no-textconv -- . "${exclude[@]}" 2>/dev/null)
  fi
else
  diff=$(safe_git diff --no-ext-diff --no-textconv '@{u}...HEAD' -- . "${exclude[@]}" 2>/dev/null) || diff=""
fi

[ -z "$diff" ] && exit 0

# 追加行のうちコメントで始まる行を数える。偽陰性を減らす方針で広めにマッチさせる:
# //, /* (JSX の {/* 含む), * 揃え行, # (shebang 除く), -- (デクリメント様の --識別子 除く。
# --[[ や --> も拾う), <!--, """ / ''', Ruby の =begin / =end
count=$(printf '%s\n' "$diff" \
  | grep -E '^\+' \
  | grep -vE '^\+\+\+' \
  | grep -cE '^\+[[:space:]]*(//|#([^!]|$)|/\*|\{[[:space:]]*/\*|\*([[:space:]]|/|$)|--($|[^[:alnum:]_($])|<!--|"""|'"'''"'|=begin|=end)' )

[ "$count" -eq 0 ] && exit 0

touch "$marker"

cat >&2 <<EOF
[comment-cleanup hook] ${mode} しようとしている diff にコメント行が ${count} 行追加されています。
${mode} の前に comment-cleanup skill（yutaura-toolkit:comment-cleanup）を invoke し、
その基準に従って無価値なコメント（動作をなぞるだけ / 変更説明 / ナレーション等）を削除してください。
Why not コメント・ディレクティブ・ライセンスヘッダ等の価値あるコメントは残して構いません。
見直しが完了したら、同じ git ${mode} コマンドを再実行してください。
コメントに問題がない（すべて残す価値がある）場合も、そのまま再実行すれば許可されます（5分以内）。
EOF
exit 2
