#!/usr/bin/env bash
# build.sh のテスト。実行: bash build.test.sh
set -uo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

pass=0
fail=0
ok() { pass=$((pass + 1)); echo "ok   - $1"; }
ng() { fail=$((fail + 1)); echo "FAIL - $1"; }

# 利用者の git 設定に左右されないことを確かめるため、署名と失敗する hook を強制した設定を用意する
mkdir -p "$work/hooks"
printf '#!/bin/sh\nexit 1\n' > "$work/hooks/pre-commit"
chmod +x "$work/hooks/pre-commit"
cat > "$work/hostile.gitconfig" <<EOF
[commit]
	gpgsign = true
[gpg]
	program = /bin/false
[core]
	hooksPath = $work/hooks
EOF

out="$(bash "$here/build.sh" 2>&1)"
if [ $? -ne 0 ] && grep -q "使い方" <<<"$out"; then ok "引数が無いと使い方を表示して失敗する"; else ng "引数が無いと使い方を表示して失敗する"; fi

for bad in "../base" "Base" "a/b" "" "-x" "-"; do
  if bash "$here/build.sh" "$bad" "$work/bad" >/dev/null 2>&1 || [ -e "$work/bad" ]; then
    ng "case 名 '$bad' を拒否する"
  else
    ok "case 名 '$bad' を拒否する"
  fi
done

if bash "$here/build.sh" no-such-case "$work/none" >/dev/null 2>&1; then ng "存在しない case を拒否する"; else ok "存在しない case を拒否する"; fi

for c in report-and-upgrade activity-feed invitations project-export; do
  sub="$work/rel-$c"
  mkdir -p "$sub"
  if (cd "$sub" && GIT_CONFIG_GLOBAL="$work/hostile.gitconfig" bash "$here/build.sh" "$c" out >/dev/null 2>&1) \
    && [ -f "$sub/out/PR.md" ] \
    && [ "$(git -C "$sub/out/repo" rev-parse main)" = "$(sed -n 's/^main //p' "$here/$c/sha.txt")" ] \
    && [ "$(git -C "$sub/out/repo" rev-parse HEAD)" = "$(sed -n 's/^feature //p' "$here/$c/sha.txt")" ]; then
    ok "$c: 相対パスの dest と、署名・hook を強制した git 設定でも、既知の SHA と PR.md を作る"
  else
    ng "$c: 相対パスの dest と、署名・hook を強制した git 設定でも、既知の SHA と PR.md を作る"
  fi
done

mkdir -p "$work/exists/repo"
echo keep > "$work/exists/repo/marker"
if bash "$here/build.sh" invitations "$work/exists" >/dev/null 2>&1; then
  ng "dest/repo が既にあれば止まる"
elif [ "$(cat "$work/exists/repo/marker")" = keep ] && [ "$(ls -A "$work/exists/repo")" = marker ]; then
  ok "dest/repo が既にあれば止まり、中身を変えない"
else
  ng "dest/repo が既にあれば止まり、中身を変えない"
fi

cp -R "$here" "$work/tampered"
echo "// changed" >> "$work/tampered/invitations/overlay/src/app.ts"
err="$(bash "$work/tampered/build.sh" invitations "$work/tampered-out" 2>&1 >/dev/null)"
if [ $? -ne 0 ] && grep -q "SHA が既知の値と合わない" <<<"$err" \
  && [ ! -e "$work/tampered-out/repo" ] && [ ! -e "$work/tampered-out/PR.md" ] \
  && [ -z "$(ls -A "$work/tampered-out")" ]; then
  ok "fixture が既知の SHA と合わなければ、理由を示して失敗し、repo も PR.md も残さない"
else
  ng "fixture が既知の SHA と合わなければ、理由を示して失敗し、repo も PR.md も残さない"
fi
err="$(bash "$work/tampered/build.sh" invitations "$work/tampered-out" 2>&1 >/dev/null)"
if [ $? -ne 0 ] && grep -q "SHA が既知の値と合わない" <<<"$err"; then
  ok "SHA の照合に失敗した後でも、同じ dest で再実行すると同じ理由で失敗する"
else
  ng "SHA の照合に失敗した後でも、同じ dest で再実行すると同じ理由で失敗する"
fi

git init -q "$work/caller"
before="$(git -C "$work/caller" rev-parse --verify -q HEAD || echo none)"
if GIT_DIR="$work/caller/.git" GIT_WORK_TREE="$work/caller" bash "$here/build.sh" invitations "$work/env-out" >/dev/null 2>&1 \
  && [ "$(git -C "$work/caller" rev-parse --verify -q HEAD || echo none)" = "$before" ] \
  && [ -f "$work/env-out/PR.md" ]; then
  ok "GIT_DIR が設定された環境でも、呼び出し元のリポジトリを変えずに作る"
else
  ng "GIT_DIR が設定された環境でも、呼び出し元のリポジトリを変えずに作る"
fi

if (cd "$work" && bash "$here/build.sh" invitations - >/dev/null 2>&1); then ng "'-' で始まる dest を拒否する"; else ok "'-' で始まる dest を拒否する"; fi

mkdir -p "$work/nobranch-root"
cp -R "$here/base" "$here/build.sh" "$work/nobranch-root/"
mkdir -p "$work/nobranch-root/broken/overlay"
printf 'main x\nfeature y\n' > "$work/nobranch-root/broken/sha.txt"
if bash "$work/nobranch-root/build.sh" broken "$work/nobranch-out" >/dev/null 2>&1 || [ -e "$work/nobranch-out/repo" ]; then
  ng "branch.txt などが欠けたケースは、何も作らずに失敗する"
else
  ok "branch.txt などが欠けたケースは、何も作らずに失敗する"
fi

echo "pass=$pass fail=$fail"
[ "$fail" -eq 0 ]
