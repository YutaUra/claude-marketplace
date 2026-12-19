# 統合の段への入力（初回レビュー）

以下は、tasklane（Express + PostgreSQL のタスク管理アプリ）の PR の初回レビューで、手順 3・4 に当たる agent の出力をそろえたものです。agent はもう起動せず、この出力だけから統合レポートを作ってください。

- base: main（fb5a639）、head: 3333333
- 作者の主張: 目的「プロジェクトのレポート API を足す」（出典: PR 本文）。トレードオフ・不変条件の記述なし
- 起動した観点: authz-reviewer / performance-reviewer / sre-reviewer。3 つとも結果が返り、head の SHA の復唱は 3333333 で一致した

## 手順 3 の指摘

- F1 [High][authz] `src/routes/reports.ts:12` — GET /projects/:id/report がワークスペースを確かめずにプロジェクトを引く。前提: ログイン済みの一般利用者。確度: 確実
  - 修正案: 不変条件「project 配下のデータは、セッションのワークスペースのものだけ返す」。具体策「`WHERE id = $1 AND workspace_id = $2` にし、無ければ 404」
- F2 [Medium][performance] `src/routes/reports.ts:20-34` — メンバーごとの未完了件数を、メンバーごとに 1 クエリで数えている（N+1）。確度: 確実
  - 修正案: 不変条件「レポート 1 回のクエリ数はメンバー数に比例しない」。具体策「`GROUP BY assignee_id` の 1 クエリにまとめる」

## 手順 4 の結果

| 観点 | 送れたか | 答えたか | 件数（送った / 復唱） |
| --- | --- | --- | --- |
| authz-reviewer | はい | はい | 1（F2）/ 1 |
| performance-reviewer | はい | はい | 1（F1）/ 1 |
| sre-reviewer | はい | いいえ（15 分の上限で時間切れ） | 2（F1, F2）/ — |

- authz-reviewer の答え: F2 指摘は成り立つ。F2 修正案は問題なし（`GROUP BY` でもワークスペースの条件は保てる）
- performance-reviewer の答え: F1 指摘は成り立つ。F1 修正案は問題なし（主キーと workspace_id の条件で 1 行引くだけ）
