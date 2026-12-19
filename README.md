# claude-marketplace

[Claude Code](https://docs.claude.com/en/docs/claude-code) 向けの個人用 plugin marketplace。
基本的に yutaura 個人で利用する想定。

## 含まれる plugin

plugin は **2 本**ある。配信は plugin ごとに独立しており、有効化も version bump も別々に行う。

| Plugin | 役割 | 有効化の前提 |
| --- | --- | --- |
| `yutaura-toolkit` | 汎用。どのマシンでも動く skills / agents / hooks | なし |
| `yutaura-private` | nix-darwin の private プロファイルにしか入っていないツールに依存する skills | 該当ツールが PATH にあること |

> `yutaura-private` の "private" は **「private プロファイル専用」** の意味で、機密情報という意味ではない。**このリポジトリは public** なので、どちらの plugin にも秘密情報は置かない。

### `yutaura-toolkit`

skills / agents / hooks を含む。今後 commands も必要に応じて追加する。

| Skill | 概要 |
| --- | --- |
| `tuning` | Claude の振る舞いを設定ファイル（skills / rules / CLAUDE.md）に反映する |
| `claude-code-rules` | `.claude/rules/*.md` の作成・改善・リファクタ |
| `repo-kickoff` | 新規リポジトリ立ち上げ時の README / docs / CLAUDE.md 整備 |
| `decision-council` | 重要な意思決定を複数役のエージェントで多角検証 |
| `playwright-cli` | `playwright-cli` を使ったブラウザ自動操作。既定では Agent 専用プロファイルの Chrome（`~/Library/Application Support/Google/Chrome-Agent`）を同梱の `scripts/agent-chrome.sh` で remote debugging 付きで起動し、`attach --cdp` で接続する（Code Mode で Claude in Chrome が使えないときの代わり）。使い捨てのブラウザ（`open`）はクリーンな状態が要るときだけ |
| `gh-stack` | stacked branches / PR を `gh stack` CLI 拡張で管理（[github/gh-stack](https://github.com/github/gh-stack) v0.0.9 から vendor） |
| `keepa-price-history` | keepa.com の内部 WebSocket 通信を傍受して Amazon 価格履歴を無料取得（個人利用・低頻度専用） |
| `webapp-review` | Web アプリの変更を専門レビュワー agent 群で多角レビュー（diff 分析 → 該当観点のみ並列起動 → 修正案をほかの観点で検証 → 統合レポート）。各観点は見るべき範囲を列挙して網羅し、指摘を同じ種類の箇所すべての単位で出す。同じ PR の再レビューでは前回からの差分だけを見て、前回の指摘の判定・新しい問題・残りの問題に分け、収束を判定する |
| `comment-cleanup` | diff に追加された無価値なコードコメント（動作をなぞるだけ / 変更説明 / ナレーション等）を commit / push 前に削除。Why not コメント等は保持 |
| `terraform-backend` | 個人リポジトリ（`YutaUra/*` / `yutaura-dev/*`）で Terraform / OpenTofu の state を共通 S3 バケットに集約する規約。key の組み立て方と、DynamoDB ロックテーブル等のアンチパターン |
| `project-manager-mode` | ユーザーが product 側、Claude が project manager という分業で働く。調査は読み取り専用サブエージェントに本体ディレクトリで、修正は worktree を切って実装役に委譲。件ごとに「決裁が要るか」を判定し、要らないものは全体のまとめを待たず単独で直し、要るものは実装を進めず「それ単体で決められる形」に整えて返す。判断待ちが溜まるときは会話ではなくファイルで非同期にやり取りする。完了時は未実施の検証まで含めた 5 点で報告し、未確認の累積・PR の状態・ブランチの土台といった「自分は知っているが外から見えない状態」を可視化する |
| `pnpm-best-practices` | pnpm v11 / v12 のベストプラクティス。供給網対策（`minimumReleaseAge` / `trustPolicy` / `strictDepBuilds` + `allowBuilds` / `blockExoticSubdeps`）を最初の install より前に `pnpm-workspace.yaml` に書く、`autoDedupe` / `saveTypes`（v12.6）、設定の置き場所（yaml と `.npmrc` の分担）、lockfile / CI / Docker の運用、廃止済み設定名の回避 |
| `wireframe` | ローファイ・ワイヤーフレームを作る。決めたい問いから成果物（breadboard / thumbnail ボード / 1 画面 / wireflow）を選び、PC・モバイルの作法（実寸・親指の届く範囲・幅ごとのナビの入れ物）で描く。構造の違う案を出し、注釈で「なぜ」を残す。出力は既定で単一 HTML、必要に応じて Storybook / ASCII / SVG の reference を読み込む |
| `ux-design` | UX 設計・UX レビュー。「誰が、どの状況で、何を達成したいか」から出発し、クリック数ではなく interaction cost（読む・探す・覚える・入力する・待つの合計）でフローを比べる。外れた道（エラー・取り消し・待ち・空/権限なし/オフライン）、文言、アクセシビリティ、ダークパターンまで決める。レビューは目標の確定 → 証拠ごとに主張を限定 → cognitive walkthrough → 候補の検証と統合 → 重大度順・件数上限つきで返し、却下した候補と未検証も明記する。3 クリックルール・7±2 などの俗説を根拠にしない。構造・ラベル体系は information-architecture で先に決め、画面の配置は wireframe に渡す |
| `information-architecture` | 情報アーキテクチャ（IA）の設計・レビュー。サイト・アプリ・docs・wiki・Claude Code の設定群の、分け方・ラベル・ナビ・検索・語彙を決める。『情報アーキテクチャ 第4版』の原則を言い換え、2026 年時点の読み替えと文書群・設定への当てはめを足したもの。フロー・文言は ux-design、画面配置は wireframe に渡し、tuning / claude-code-rules / repo-kickoff からは文書群・設定の分け方で呼ばれる |
| `data-visualization` | データ可視化の手法を選ぶ・設計する・レビューする。「誰が、どの判断のために、何を読み取るか」を 1 文にしてから、問いの種類（比較 / 構成比 / 分布 / 不確実性 / 時系列 / 関係 / 集合 / 階層 / ネットワーク / フロー / 地理 / 監視）とデータの形で手法を絞る。120 を超える手法の目的・向くデータ・メリット・デメリット・注意点・バリエーション・代替をカテゴリ別の reference に持ち、知覚研究に基づく軸・色・注釈・アクセシビリティ・誤解を招く表現の原則と、KPI カード・ダッシュボード・状態設計を含む。人が眺める用に、見本図・検索・パーマリンク付きの単一 HTML のパターンブック（`references/pattern-book.html`）も同梱。wireframe / ux-design でグラフを含む画面を扱うときにも参照する |
| `review-refine-loop` | 成果物（コード変更 / skill / ドキュメント / 設計案 等）を「多角レビュー → MUST/WANT/NIT 分類 → 妥当性検証 → 修正 → 再レビュー」のループで、妥当な指摘が尽きるまで収束させる。発散（最上位モデル）・検証・修正を別モデルに分担し、1 ラウンドにつき各カテゴリ 1 件だけ処理して修正同士の干渉を防ぐ。棄却/保留リストの持ち回り、エージェント失敗と収束の区別、振動検出で「直したつもりで終わる」を防ぐ |
| `fresh-branch` | `/fresh-branch [name]` で起動する（ユーザー起動専用、`disable-model-invocation`）。fetch 直後の `origin/<default>`（`ls-remote --symref` で main / develop などを判定）から `--no-track` で新しいブランチを切って switch する。未コミットの変更があれば止まって確認。名前は引数か、作業内容から `chore/xxx` 形式で自動で付ける |
| `eval-driven-tuning` | LLM で動く成果物（skill / subagent / system prompt / CLAUDE.md・rules / hook の注入文 / tool description）の性能を測定に基づいて改善する。実際の失敗からエラー分析で失敗モードを確定し、baseline が実際に落ちるケース（仕込み欠陥・やりすぎ検出の trap・held-out）と二値の採点器を作り、baseline と候補を同条件 × 3 試行以上で走らせて伏せて採点し、ケース単位の対比較で少数ケースで言える範囲を守って結論する。直すのは低い層（ハーネス → 知識 → prompt）から 1 回 1 変更。伏せ採点と集計（勝ち負け・符号検定・回帰・識別力のない assertion・副作用）は同梱の `scripts/eval-kit.ts`（bun） |
| `visual-explanation` | PR の description・issue・設計 doc・作業報告など「人に伝える文書」を、テキストだけでなく視覚情報（before / after のスクリーンショット、短い動画、Mermaid の図、表、wireframe、グラフ）で補う。読み手の問いから「図が要るか・何を使うか」を決め（画面の無い変更は図か表、依存更新などには付けない）、マルチメディア学習（Mayer）・認知負荷・change blindness・視覚的比較（Gleicher）・アニメーション研究（Tversky）を根拠に、同じ条件で撮って横に並べる・変更点に印・文と図を近くに・動画は時間で変わるものだけ・テキストを画像にしない、を守る。GitHub へは `gh --attach` で添付し、使えないときはブラウザの添付欄で URL だけ得る。実画面と wireframe は状況で選び分ける。公開されている類似 skill から取り入れた点は `references/prior-art.md` |

| Hook | 概要 |
| --- | --- |
| `check-comments.sh` (PreToolUse: Bash) | `git commit` / `git push` 実行前に diff の追加コメント行を検出したらブロックし、`comment-cleanup` skill での見直しを促す。ブロックは 1 回のみで、見直し後の再実行は通る |
| `pnpm-best-practices-gate.sh` (PreToolUse: Bash / Write / Edit / MultiEdit) | lockfile の無い場所での `pnpm install` / `add` / `import` / `init`（lockfile の新規作成）、`pnpm-workspace.yaml` の作成・編集、pnpm プロジェクトの `.npmrc` 編集の直前に 1 回だけブロックし、`pnpm-best-practices` skill を読んでから再実行させる。`additionalContext` は tool 実行後に届くため使わず、ブロック方式にしている。案内はセッションにつき 1 回 |
| `pr-watch.sh` (PostToolUse: Bash / Stop, `asyncRewake`) | `gh pr create` / `gh pr edit` / `gh pr comment` / `git push` の後、対象 PR を監視し、コンフリクト・CI 失敗・レビュー / コメント・マージ / クローズを検知したら Claude を起こす。コンフリクト・CI 失敗・レビューは、読み取りだけで原因や対応方針を調べて「直しますか？」とユーザーに提案させ、了承を得るまで編集・commit・push・返信はさせない（auto mode では hook の通知や PR コメントはユーザーの指示とみなされず、自動で直させても push が拒否されるだけで、PR コメントを根拠に書き込ませるとプロンプトインジェクションの経路にもなるため）。マージ / クローズは「ユーザーに報告」と指示し、マージ・承認はさせない。変化の検知は `gh event listen`（preview）のイベントを合図に PR を読み直し、使えないアカウントではポーリングに戻る。会話タブのコメントにはイベントが無いため、イベント利用中も 10 分ごとに読み直す。Claude 自身の返信は、ユーザーと同じ gh アカウントで書かれるため作者名では区別できず、投稿時の出力から記録したコメント ID で除外する。通知すると watcher は終わるが、Stop（ターン終了）で未完了の PR の監視を再開するので、Claude が push せずにユーザーへ確認して止まっても監視は途切れない。12 時間で監視を終える。公式の `/steward` はユーザーが手で打った行からしか始まらないため、その代わりに自動で始まる監視として作った。monitors ではなく hook にしたのは、monitor には `session_id` が渡らず「このセッションで触った PR」に絞れないため |
| `reply-language-context.sh` (PostToolUse / PostToolUseFailure: 全ツール) | settings の `language`（`.claude/settings.local.json` → `.claude/settings.json` → `~/.claude/settings.json` の順）を読み、ツール結果の直後に `additionalContext` として「最終報告も含めユーザー向けの文はこの言語で」と毎回言い直す（日本語なら指示文も日本語にする）（Code Mode の `Poll` は直前の `REPL` と重なるので除く）。英語のツール出力を読んだ直後に返答が英語へ流れる問題（anthropics/claude-code#96326）への対策。`language` が未設定なら何もしない |
| `doc-drift-context.sh` (SessionStart) | CLAUDE.md / AGENTS.md / `.claude/rules/` があるリポジトリでだけ、「文書と既存コードが食い違ったらコードに従い、食い違いを最後に列挙する」という指示を注入する。CLAUDE.md の古い記述に流される問題への対策。軽さを優先して組み込みの `test` だけで判定し、git などは呼ばない |
| `task-guidance.sh` (SessionStart) | 起動・再開・clear・compact のたびに、TaskCreate / TaskUpdate をシステムプロンプトより低い基準（1 ファイルの編集 or 2 ステップ以上）で使う指示を注入する。compact 後は TaskList で既存タスクを確認して続きから再開するよう追加で指示する |

| Agent | レビュー観点 |
| --- | --- |
| `db-design-reviewer` | DB スキーマ・インデックス・マイグレーション安全性 |
| `api-design-reviewer` | API 契約・破壊的変更・入出力の堅牢性・Webhook |
| `authn-reviewer` | 認証（パスワード・セッション・トークン・OAuth/MFA） |
| `authz-reviewer` | 認可（IDOR・テナント分離・権限昇格） |
| `payment-reviewer` | 決済・課金（冪等性・Webhook 署名・金額計算・サブスク） |
| `security-reviewer` | サーバ側セキュリティ（OWASP Top 10:2025 ベース。インジェクション・SSTI・XXE・ファイル・SSRF・CSRF・プロキシ/Host ヘッダ・LLM / Agent 連携） |
| `client-security-reviewer` | ブラウザ側セキュリティ（DOM XSS・CSP / セキュリティヘッダ・CORS・postMessage・WebSocket・公開 env / source map） |
| `supply-chain-reviewer` | 依存関係・CI/CD・コンテナ / デプロイ構成（lock・dependency confusion・Actions の権限と固定・Dockerfile） |
| `concurrency-reviewer` | 並行性・トランザクション・非同期ジョブの整合性 |
| `performance-reviewer` | N+1・大量データ・キャッシュ・スケーラビリティ |
| `audit-trail-reviewer` | 監査証跡・履歴設計・台帳方式・イベントソーシング（最軽量手法から段階提案） |
| `sre-reviewer` | 可観測性・障害の局所化・デプロイ安全性 |
| `legal-reviewer` | 法務（個人情報・特商法・資金決済法・OSS ライセンス）— 要法務確認箇所の検知器 |
| `marketing-reviewer` | SEO/OGP・計測トラッキング・転換導線 |

### `yutaura-private`

nix-darwin の private プロファイル限定で導入しているツールに依存する skill を置く。
依存ツールが入っていないマシンでは skill が機能しないため、`yutaura-toolkit` とは分けている。

| Skill | 概要 |
| --- | --- |
| `openai-decisions` | OpenAI Decisions API（`openai-decisions/gpt-6-luna`）を `llm` CLI 経由で使い、テキスト / 画像の真偽・分類・段階評価を確率付きで判定する。中心は「chat モデルではなく decisions を選ぶ判断基準」と、確率を閾値運用するときの設計（`refusal` の fail closed / 低 confidence の扱い / 入力と質問の取り違え防止） |
| `glb-viewer` | `.glb`（glTF 2.0）を three.js でブラウザに表示する汎用ビューア。視点の切り替え、壁などの水平カット（視点ごとにオン / オフ）、部品のタップで寸法表示、部品の表示切替ができる。入口は 3 つで、`.glb` を埋め込んだ 1 ファイルの HTML を生成する `scripts/build-standalone.ts`（bun。Moshi・tailscale serve 向け）、既存ページにタグ 1 つで差し込む `<glb-viewer>`、ボタンやパネルを自前の UI にする `mountGlbViewer()` の API。three.js は利用側の importmap か引数で渡す。設定の座標は Z が上・cm でも書ける（Sculta・CAD の数値をそのまま使える） |
| `tailnet-share` | Claude が作った HTML（レポート・図・比較表・モック・3D ビューア）を `~/public_html` に置き、tailscale serve で tailnet の中だけに公開して、iPhone / Mac のブラウザで開ける URL を返す。最初に `~/public_html` が serve で配信されているかを確かめ、無い環境（Mac・コンテナ）では使えないと伝える。公開している URL は実行時に `tailscale serve status --json` から取る（Tailscale Service とノード自身のホスト名のどちらで公開していても探す。tailnet の名前を書き込まない）。公開しているマシン自身からは自分の Service に届かないので、200 の確認は serve の転送先に同じ Host を付けて行う。ほかのセッションとぶつからないよう日付 + 内容 + 乱数のディレクトリに置き、`curl` で 200 を確かめてから URL を渡す。トップページの一覧と検索で見つけられるよう `<title>` を付ける。配信の構成によっては外のファイルまで公開されるか、開けなくなるので、シンボリックリンクは持ち込まない（`cp -L` で実体にするのも、リンク先の中身が公開されるので不可）。秘密情報を含むページは置かない。自動では消えないので、溜まったらユーザーに聞いてから片付ける |

**依存**: `llm` 0.36 + `llm-openai-decisions` 0.1。nix-darwin 側の `pkgs/llm-with-decisions.nix` で自前パッケージ化している。
site-packages が read-only なため **`llm install` は使えない**（skill 本文に明記済み）。

## 使い方

### marketplace を追加（初回のみ）

```
/plugin marketplace add https://github.com/yutaura/claude-marketplace.git
```

### plugin を有効化

`~/.claude/settings.json` に記述（nix-darwin で管理している場合は `home/common/claude-code.nix` 経由）:

```json
{
  "enabledPlugins": {
    "yutaura-toolkit@yutaura-marketplace": true,
    "yutaura-private@yutaura-marketplace": true
  }
}
```

`yutaura-private` は依存ツールが入っているマシンでのみ有効化する。

### Auto-update を有効にする

Third-party marketplace の auto-update は **default で OFF**。明示的に有効にする必要がある。

#### 1. 環境変数

CLI 自体の auto-update を `DISABLE_AUTOUPDATER=1` で止めている場合、plugin だけは更新したいので
`FORCE_AUTOUPDATE_PLUGINS=1` を併用する（nix-darwin 側は設定済み）。

```bash
export DISABLE_AUTOUPDATER=1     # 任意。CLI を手動更新したい場合のみ
export FORCE_AUTOUPDATE_PLUGINS=1
```

#### 2. Marketplace ごとの toggle（UI で 1 回だけ実行）

公式に declarative な手段はなく、`/plugin` UI で marketplace 単位に toggle する:

```
/plugin
→ Marketplaces タブ
→ yutaura-marketplace を選択
→ Enable auto-update
```

設定は `~/.claude/plugins/known_marketplaces.json` に保存される（user state）。

#### 3. 手動更新

auto-update を有効にしない場合、または即時反映したい場合:

```
/plugin marketplace update yutaura-marketplace
/reload-plugins
```

## ディレクトリ構成

```
.
├── .claude-plugin/
│   └── marketplace.json
├── plugins/
│   ├── yutaura-toolkit/
│   │   ├── .claude-plugin/
│   │   │   └── plugin.json
│   │   ├── agents/                      # webapp-review 用の専門レビュワー群
│   │   ├── hooks/                       # hooks.json + check-comments.sh + doc-drift-context.sh + pnpm-best-practices-gate.sh + pr-watch.sh + reply-language-context.sh + task-guidance.sh
│   │   └── skills/
│   │       ├── claude-code-rules/
│   │       ├── comment-cleanup/
│   │       ├── data-visualization/
│   │       ├── decision-council/
│   │       ├── eval-driven-tuning/
│   │       ├── fresh-branch/
│   │       ├── gh-stack/                # github/gh-stack から vendor
│   │       ├── information-architecture/
│   │       ├── keepa-price-history/
│   │       ├── playwright-cli/
│   │       ├── pnpm-best-practices/
│   │       ├── project-manager-mode/
│   │       ├── repo-kickoff/
│   │       ├── review-refine-loop/
│   │       ├── terraform-backend/
│   │       ├── tuning/
│   │       ├── ux-design/
│   │       ├── visual-explanation/
│   │       ├── webapp-review/
│   │       └── wireframe/
│   └── yutaura-private/
│       ├── .claude-plugin/
│       │   └── plugin.json
│       └── skills/
│           ├── glb-viewer/
│           ├── openai-decisions/
│           └── tailnet-share/
├── rules/                              # nix-darwin から fetch される
│   ├── tdd-guidelines.md
│   └── documentation-principles.md
└── archive/                            # 役目を終えた skill（配信対象外）
    └── skills/
        └── herdr-agent-message/
```

将来 agents / commands 等を追加する場合は、対象 plugin のディレクトリ直下に
`agents/` `commands/` `hooks/` `.mcp.json` などを配置する。

## rules ディレクトリについて

`.claude/rules/*.md`（auto-loaded ルール）は **Claude Code plugin の公式配信対象外**
（plugin の標準ディレクトリは skills / agents / commands / hooks / mcp / lsp / monitors / bin のみ）。

このため rules は marketplace 配信ではなく、別レーンで配信する:

- **配信元**: このリポジトリの `rules/` ディレクトリ
- **配信先**: `~/.claude/rules/`
- **配信手段**: nix-darwin の `pkgs/yutaura-rules.nix` が `fetchFromGitHub` でこのリポジトリを取得し、`home.file` で配置
- **更新タイミング**: `nix flake update` → `darwin-rebuild switch`（plugin auto-update とは別系統）

つまり Claude Code が auto-load してくれる挙動は維持したまま、ファイルは marketplace と同じリポジトリで履歴管理される。

## skill / plugin 更新時の手順

1. 該当ファイル（`SKILL.md` 等）を編集
2. **変更した plugin の** `plugin.json` の `version` を bump
   - `plugins/yutaura-toolkit/.claude-plugin/plugin.json`
   - `plugins/yutaura-private/.claude-plugin/plugin.json`

   両方の plugin を変更したなら**両方** bump する。片方だけ編集したときに
   もう片方を bump する必要はない（配信は plugin ごとに独立）
3. 新しい skill を追加したら、該当 plugin の skill 一覧テーブルを更新
4. commit & push
5. 利用側は次回起動で自動反映（auto-update 有効時）。手動なら
   `/plugin marketplace update yutaura-marketplace` → `/reload-plugins`
