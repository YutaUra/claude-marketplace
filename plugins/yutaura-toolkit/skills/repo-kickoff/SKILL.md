---
name: repo-kickoff
description: >
  新規リポジトリの立ち上げ時に、存在意義・スコープ・ロードマップ・成功条件などを多角的にヒアリングし、README.md / docs/ 配下の設計文書（charter / plan /
  architecture / decisions）/ CLAUDE.md を体系的に整備する。文書を「揺るがない部分」と「揺らぎ得る部分」に分離して保守性を高めるのが特徴。Use when: (1)
  新しいリポジトリを作成した直後、(2) 既存リポジトリの目的やロードマップを整理し直したいとき、(3) 「このリポジトリって結局何のためにあるんだっけ」が曖昧になったとき。docs/ の文書群の分け方・名前・入口の設計し直しそのものは information-architecture の担当（この skill の作業中に必要になったら呼ぶ）。
---

# Repo Kickoff

新規リポジトリの「**なぜ・なに・どう・いつ・誰が**」を 9 視点でヒアリングし、文書の **更新頻度（不変・準不変・可変）に応じて分離** して出力する。

## このスキルが解く課題

新規リポジトリは作った直後が最も「目的が明確」な瞬間。しかし数か月後には「なぜ作ったか」「どこまでやる予定だったか」「何が完了条件か」が忘れられ、目的不明の負債と化す。

**最初に体系的に言語化し、文書を性質ごとに分離して残す** ことで、将来の自分・他人・AI が文脈を取り戻せるようにする。

## 設計原則: 揺るがない / 揺らぎ得る を分離する

文書の保守失敗パターンの多くは、**更新頻度の異なる情報を同一ファイルに混ぜる** ことに起因する。「不変であるべき存在意義」と「日々変わる技術スタック」を 1 ファイルに書くと、技術スタック更新のたびに不変領域も触られ、結果としてどちらも信頼できなくなる。

このスキルは出力ファイルを 3 段階の **Stability** に分離する:

| Stability | 意味 | 変更時の重み |
|-----------|------|--------------|
| 🪨 `stable` | プロジェクトのアイデンティティ。原則として変えない | 重い（ADR 必須） |
| 🌀 `evolving` | 計画・ロードマップ。フェーズ進行で更新される | 中（明示的な更新タイミング） |
| 🌊 `living` | 実装・運用の現状。日々書き換えられる | 軽い（自由に更新） |

各文書の冒頭に **Stability バッジ + 最終更新日 + 直近の変更 ADR リンク** をセットで配置する。

## 出力ファイル構成

```
flake.nix / flake.lock           — 開発依存（言語ランタイム / CLI ツール）の固定
.envrc                           — direnv: devShell 有効化 + .env / .env.local 読み込み
.env                             — 共有する非秘匿の環境変数（commit する）
.env.local.example               — .env.local（秘匿値・個人の上書き）の雛形
.worktreeinclude                 — worktree にコピーする gitignore 対象ファイル
README.md                        — 外部向け要約 + 使い方（Stability: 🌊 living）
CLAUDE.md                        — AI 協働の文脈情報（Stability: 🌊 living）
docs/
├── README.md                    — docs/ の読む順序ガイド
├── charter.md         🪨 stable    — Why / 課題 / 想定ユーザー / Out of Scope / 撤退条件
├── plan.md         🌀 evolving  — フェーズ / マイルストーン / 各フェーズの完了条件
├── architecture.md    🌊 living    — 技術スタック / 設計判断 / 運用
└── decisions/                   — ADR (Architecture Decision Record)
    ├── 0000-template.md
    └── 0001-record-architecture-decisions.md
```

### ADR の使い方

ADR は **「アーキテクチャ上重要な決定」** を context / decision / consequences の形で記録する（Michael Nygard 由来の標準的な使い方）。文書の変更履歴ではない（それは git log で十分）。

- **任意**: architecture.md の細かい設計判断
- **必須**: charter.md の改訂（不変領域が変わるときの履歴を残す）
- **推奨**: plan.md のフェーズ大幅見直し

## ワークフロー

### Step 1: 起点の確認

```
- 対象リポジトリのパス（カレントか、明示指定か）
- 既存ファイルの有無（README.md, docs/, CLAUDE.md）
- 「新規立ち上げ」か「既存リポジトリの再整理」か
```

**既存ファイルがある場合**: 上書きせず、内容を読み込んでヒアリングのベースラインに使う。最終アウトプットは差分提案として示す。

### Step 2: 多角的ヒアリング

[references/interview-questions.md](references/interview-questions.md) の 9 視点に沿って質問する。

**ヒアリング戦術**:

1. **必須視点を先に**: 視点 1（Why）, 2（Scope）, 5（Roadmap）, 6（Success/Sunset）は必ず聞く
2. **段階的に**: 一度に全項目を投げない。視点ごとに区切る
3. **「未定」を許す**: 必須項目以外は `TBD` で残してよい
4. **既存情報を活用**: 既に README.md などに書かれている内容は再ヒアリングしない
5. **自分の言葉で要約**: 答えを受けたら必ず「つまり〜という理解で合ってますか」と返して確認

### Step 3: 充足度判定（空欄拒否ルール）

ヒアリング後、以下を判定する:

```
必須項目（🔴）の充足率 = 埋まった必須項目数 / 全必須項目数
```

- **充足率 < 50%**: 生成を保留。「このまま生成すると `TBD` だらけになり、後で誰も読まない置物になります。あと N 項目だけ追加で考えてみませんか？」とユーザーに提案
- **充足率 >= 50%**: 生成に進む（ただし未充足項目は `TBD（次回更新時に決定）` と明示）

### Step 4: 構造化と出力先の決定

[references/output-templates.md](references/output-templates.md) のマッピング表に従って、ヒアリング結果を各ファイルに振り分ける。

**判断基準**:
- 内容が薄ければ docs/ 分割せず README.md / CLAUDE.md に節として含める
- 視点 9（AI 協働）は CLAUDE.md にのみ書く（README に混ぜない）
- 不変系の情報は charter.md にのみ書く（重複させない）
- 既存リポジトリの再整理で docs/ に文書が多い・増えていく見込みがあるときは、分け方と名前の付け方を **information-architecture skill** で決める（基準は同 skill の `references/docs-and-config.md`）（同じ階層で切り口を混ぜない、`misc` や `notes` のような余りの受け皿を作らない、ファイル名は読み手が探す言葉にする）

### Step 5: 出力生成

[references/output-templates.md](references/output-templates.md) のテンプレートを使い、ファイルごとにドラフトを生成する。

**出力時の必須要件**:

1. **Stability ヘッダ**: 各 docs/ ファイル冒頭に以下を付ける

   ```markdown
   > **Stability**: 🪨 stable
   > **最終更新**: 2026-04-30
   > **直近の変更 ADR**: なし（初版）
   ```

2. **空欄を残さない**: 未定項目は `TBD（次回更新時に決定）` のように明示する
3. **相互リンク**: README → docs/、docs/ 同士もリンクで繋ぐ
4. **AI 協働文脈は CLAUDE.md に集約**: ドメイン用語・触れてほしくない領域などは CLAUDE.md に
5. **docs/README.md を生成**: 各 docs/ ファイルの役割・読む順序・いつ読むかを 1 行ずつ案内する。どの文書にも検索やリンクで直接着地されるので、charter / plan / architecture の H1 直後の 1 文にも、何の文書か・上位の文書へのリンクを書く

### Step 6: 開発環境 scaffold の生成

文書だけでは「手元で動かすまで」が再現できない。以下の 3 領域は **ヒアリングせず既定の規約として固定で生成** する。

| 対象 | 既定の手段 | 生成物 |
|------|-----------|--------|
| 依存管理（言語ランタイム / CLI ツール） | nix flake + direnv | `flake.nix`, `.envrc` |
| 環境変数 | `.env`（非秘匿・commit）/ `.env.local`（秘匿・gitignore）を direnv が読む | `.env`, `.env.local.example`, `.gitignore` 追記 |
| worktree への持ち込み | `.worktreeinclude` | `.worktreeinclude` |

**規約の中身**:

- 依存はすべて `flake.nix` の `devShells.default` に集約する。グローバルインストール（`brew install` / `npm i -g`）に頼らない
- `.envrc` は `use flake` で devShell を自動有効化し、`dotenv_if_exists` で `.env` → `.env.local` の順に読む
- **commit してよい非秘匿値**（ポート番号、クラウド CLI のプロファイル名、公開エンドポイントなど）は `.env` に書いて commit し、チームで共有する。**秘匿値**（API キー・トークン）と個人ごとの上書きは `.env.local` に書き、`.env.local` だけを gitignore する
- `.env.local` に置くキーは、値を空にした雛形 `.env.local.example` を commit して共有する。`.env` には秘匿値を絶対に書かない（commit される）
- `.worktreeinclude` には `.env.local` を必ず載せる。gitignore 対象ファイルは worktree にコピーされないため、書き忘れると worktree 側で開発が成立しない（`.env` は tracked なので不要）
- `flake.nix` を書いたら `nix flake lock` で `flake.lock` を生成し、両方 commit する（lock が無いと版が固定されない）

テンプレートは [references/output-templates.md](references/output-templates.md) の「開発環境 scaffold テンプレート」を使う。

**既存スタック優先ルール**（唯一の分岐）:

対象リポジトリに **既に代替手段が指定されている場合は、そちらに従い上記を生成しない**。代替とみなす例:

- 依存管理: `mise.toml` / `.tool-versions` / `devbox.json` / `.devcontainer/` / Docker Compose のみで完結
- 環境変数: 1Password CLI（`op run`）/ SOPS / Doppler など

判定は「該当ファイルがリポジトリに既に存在するか」＋「視点 3.5 のヒアリングで明示されたか」で行う。判断がつかない場合はユーザーに確認する。

`.worktreeinclude` は依存管理の選択と独立している。代替スタックを採用した場合も生成し、コピー対象を各スタックのローカル設定ファイルに読み替える。

### Step 7: ユーザー確認とコミット

1. 生成したファイル一覧と各ファイルの目的を要約して提示
2. ユーザーが内容を確認して微調整
3. ユーザーが OK したら git add & commit を提案（コミット強行はしない）

## 9 視点と出力先の対応

| # | 視点 | 主要トピック | 出力先 |
|---|------|--------------|--------|
| 1 | プロダクト・事業 (Why) | 存在意義 / 課題 / 想定ユーザー | `docs/charter.md` 🪨 |
| 2 | スコープ (What) | やる / **やらないこと** / 隣接プロジェクトとの境界 | `docs/charter.md` 🪨 |
| 3 | エンジニアリング (How) | 技術スタック / アーキテクチャ / 主要設計判断 / **開発環境の再現手段** | `docs/architecture.md` 🌊 + 開発環境 scaffold（Step 6） |
| 4 | 品質・運用 (Quality) | 非機能要件 / テスト / 監視 / デプロイ | `docs/architecture.md` 🌊 |
| 5 | ロードマップ (When) | MVP / フェーズ / 完了条件 | `docs/plan.md` 🌀 |
| 6 | 成功・撤退 (Success/Sunset) | KPI / 完了条件 / **撤退条件** | `docs/charter.md` 🪨 |
| 7 | コラボレーション (Who) | メンテナ / 貢献ポリシー | `README.md` |
| 8 | リスク・制約 (Risks) | 技術的リスク / 法的制約 / 前提 | `docs/charter.md` 🪨（不変系）or `docs/architecture.md` 🌊（技術系） |
| 9 | AI 協働 (CLAUDE.md 特有) | AI ルール / ドメイン用語 / 触れてほしくない領域 | `CLAUDE.md` |

詳細な質問項目は [references/interview-questions.md](references/interview-questions.md) を参照。
詳細なテンプレートは [references/output-templates.md](references/output-templates.md) を参照。

## アンチパターン

このスキルが避けるべき失敗:

- **全項目を機械的に質問**: ユーザーが疲弊する。必須を絞り、未定を許す
- **既存の README を上書き**: 既存内容は読み込んでベースラインにし、差分提案にする
- **`TBD` だらけのドキュメントを生成**: 充足率 < 50% なら生成保留（Step 3 のルール）
- **CLAUDE.md と README に同じ内容を重複**: 役割を分離（README = 外部向け / CLAUDE.md = AI 協働文脈）
- **「やらないこと」を聞き逃す**: 視点 2 の Out of Scope は最重要。明示的に質問する
- **撤退条件を空欄で済ます**: 視点 6 の撤退条件は将来の判断に効く
- **charter.md を ADR なしで書き換える**: 不変領域の変更は必ず ADR で履歴を残す
- **既存の依存管理を無視して flake を足す**: mise / devcontainer 等が既にあるなら重複させない（Step 6 の既存スタック優先ルール）
- **architecture.md と ADR で同じ決定を二重管理**: ADR は「決定の根拠」、architecture.md は「現状の構成」。ADR から architecture.md にリンクするだけにする
- **置き場所の決まらない文書の受け皿を作る**: `docs/misc.md` や `docs/notes/` は、区分の切り口が定まっていない兆候で、そこから崩れる。新しい文書の置き場所が一意に決まる構成にする

## 連携するスキル

- **claude-code-rules**: プロジェクト固有のルール（`.claude/rules/`）を別途整備する場合に併用
- **tuning**: 既に立ち上げ済みのリポジトリの設定を後から調整する場合
- **information-architecture**: docs/ や wiki の文書が増えて、分け方・名前・入口を設計し直す場合
