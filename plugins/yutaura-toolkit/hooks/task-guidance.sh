#!/usr/bin/env bash
# SessionStart hook: TaskCreate / TaskUpdate を積極的に使う基準を、指示として注入する。
#
# rules レーンではなく hook にしている理由: rules はセッション冒頭に一度読まれるだけで、
# compact で要約されると基準が薄れる。SessionStart は compact 後にも source=compact で
# 発火するため、毎回同じ強さで入れ直せる。毎ターン注入する UserPromptSubmit は
# コンテキストを消費しすぎるため見送った。
# 起動のたびに走るので python 等で JSON をパースせず、正規表現で source だけを拾う。
input=$(cat)

cat <<'EOF'
## タスク管理（TaskCreate / TaskUpdate）の基準
システムプロンプトの「3 ステップ以上なら使う」より低い基準で、積極的にタスク管理を使うこと。
- ファイルを 1 つでも編集する作業、または 2 ステップ以上ある作業では、最初のツール呼び出しの前に TaskCreate でタスクを洗い出す
- 依頼に要件が複数含まれるときは、要件ごとに 1 タスクにする
- 使わないのは、質問に答えるだけのときと、1 回のコマンドで終わるときだけ
- 着手する直前に TaskUpdate で in_progress にする（同時に in_progress にするのは 1 つだけ）
- 完了したらすぐ completed にする。最後にまとめて更新しない
- 作業中に見つけた追加の作業（テストの失敗、関連修正など）はその場で TaskCreate する
- TDD では Red / Green / Refactor を別々のタスクにする
EOF

compact_pattern='"source"[[:space:]]*:[[:space:]]*"compact"'
if [[ "$input" =~ $compact_pattern ]]; then
  cat <<'EOF'

## compact 直後の再開
会話が compact された直後である。作業を再開する前に TaskList で既存タスクを確認し、進行中のタスクの続きから再開すること。要約に残っているのにタスクが無い作業は TaskCreate で起こし直す。
EOF
fi
exit 0
