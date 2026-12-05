# 貼る場所ごとの作法

## 1. GitHub（PR・issue・コメント）

### gh の --attach（gh 2.99 以降）

`gh pr create` / `gh pr edit` / `gh pr comment` / `gh issue create` / `gh issue edit` / `gh issue comment` は、`--attach` で画像・動画をアップロードできる。

```bash
gh pr create --title "..." --body-file <scratchpad>/pr-body.md \
  --attach <scratchpad>/before.png --attach <scratchpad>/after.png --attach <scratchpad>/flow.webm
```

- **本文ファイル（`pr-body.md`）と画像を同じディレクトリ（scratchpad の作業用ディレクトリ）に置き、本文では `![代替テキスト](./before.png)` と `./名前` で参照する**。gh は、本文の参照と `--attach` のファイルが同じファイルを指すとき、その参照をアップロード後の URL に書き換える。`--body-file` 内の相対パスはそのファイルのディレクトリ基準（無ければ作業ディレクトリ）で解決され、`--body` で渡すと作業ディレクトリ基準になる。同じファイルを指していないと、参照はそのまま残り、画像は本文の末尾に追記される。本文に絶対パスを書かない。
- 本文で参照しない添付は、フラグの順に本文の末尾へ追記される。置き場所を制御したいので、必ず本文から参照する。
- 本文で参照しない画像の代替テキストは `--attach './login.png#ログイン時のエラー表示'` のように `#` の後に書く。本文で参照するなら本文側の代替テキストが使われる。
- **動画**は本文中に `![](./flow.webm)` を**単独の段落**として書くとプレーヤーになる。文中に混ぜるとリンクになる。動画に代替テキストは付けられないので、直前の本文で内容を説明する。
- 1 コマンド 50 ファイルまで。一部の添付が失敗しても PR は作られ、終了コードが非 0 になる（URL は stdout に出る）。失敗したら `gh pr edit --attach` で付け直す。
- push 権限が要る。github.com と GitHub Enterprise Cloud だけで使え、GitHub Enterprise Server では使えない。

### --attach が使えないとき

古い gh（`gh pr create --help` に `--attach` が無い）・Enterprise Server・push 権限が無いとき。上から順に試す:

1. **ブラウザの添付欄でアップロードして URL だけ得る**（playwright-cli skill、ログイン済みの Agent 用 Chrome）: PR ページのコメント欄のファイル入力に画像を渡す → コメント欄に `https://github.com/user-attachments/assets/...` が入るのでその URL を読み取る → コメント欄を空に戻す（投稿しなくても URL は有効）→ `gh pr edit --body-file` で本文に入れる。**コメントは投稿しない**。
2. **ユーザーに頼む**: 本文の画像の位置に「（スクリーンショット: `<絶対パス>` を添付してください）」と書き、ブラウザでの添付を頼む。

使わない方法:
- **GitHub の非公開の upload エンドポイントを Cookie / CSRF トークンで直接叩く**: 仕様変更で壊れやすく、認証情報をスクリプトやログに出す危険がある。
- **画像用の orphan ブランチ（`pr-assets` など）に commit して `?raw=true` で参照する**: リポジトリに残り続け、private リポジトリでは表示に認証が要る。ユーザーが明示的に望んだときだけ。
- 外部の画像ホスティングサービス: 公開範囲を管理できない。

### CI の失敗の証跡

E2E テストが CI で失敗したときのスクリーンショット・動画（Playwright の `screenshot: 'only-on-failure'`、`video: 'retain-on-failure'`）も、`gh pr comment <番号> --attach ...` で PR に貼れる（ワークフローに `pull-requests: write` が要る）。ファイル名に空白があり得るので、引数は配列で渡す。

### 形式とサイズ（github.com）

| 種類 | 形式 | 上限 |
| --- | --- | --- |
| 画像 | PNG / JPEG / GIF / WebP / SVG | 10MB |
| 動画 | MP4 / MOV / WebM | 無料 10MB、有料プラン 100MB |

playwright-cli の録画は WebM のまま貼ってよい。再生できないという報告があれば、ffmpeg のある環境で H.264 の MP4 に変換する（`ffmpeg -i in.webm -c:v libx264 -pix_fmt yuv420p out.mp4`）。

### 見え方

- **公開範囲**: 公開リポジトリの添付は誰でも見られる。private リポジトリの添付は、そのリポジトリを見られる人だけが見られる。アップロード前に写っている内容を確認する（`capture-and-compare.md` 5 節）。
- **ダークテーマ**: 透過背景の PNG に黒い線や文字があると、ダークテーマで読めなくなる。スクリーンショットは不透明な背景で撮る。SVG を貼るなら背景の矩形を入れる。テーマごとに画像を出し分けたいなら `<picture>` と `prefers-color-scheme` を使う。
- **幅**: 画像は本文の幅に縮められる。細かい文字が読めなくなるなら、トリミングするか、`<img width="...">` で並べ方を変える。
- **畳む**: 補足の画像は `<details><summary>全状態のスクリーンショット</summary>…</details>` に入れる（`<summary>` の後に空行を入れないと Markdown が描画されない）。
- **Mermaid** は ```mermaid のコードブロックで描画される。

### リポジトリに画像を commit しない

PR を説明するための画像を、リポジトリの `docs/` などに commit しない（履歴に残り続け、クローンが重くなる）。README・リポジトリ内の設計 doc のように、図そのものがリポジトリの成果物である場合だけ commit する（5 節）。

## 2. Azure DevOps

PR の attachments API（`POST .../pullRequests/{id}/attachments/{fileName}`）でアップロードし、返ったフル URL を本文に書く。同じファイル名は再アップロードできないので、撮り直したら名前を変える（`after-v2.png`）。

## 3. GitLab

Mermaid は描画される。画像・動画の添付は `glab` の機能で可能か、その時点の `glab ... --help` を確認する。できなければ GitHub の古い gh と同じく、ユーザーにブラウザでの添付を頼む。

## 4. Slack・チャット

- 表と Mermaid は描画されない。before / after は **1 枚に合成**した画像にする（`capture-and-compare.md` 3 節）。
- 冒頭の 1〜2 行で結論を言い、画像をその直後に置く。長文はスレッドに分ける。
- 投稿は外部への公開になる。投稿前に内容と投稿先をユーザーに確認する。

## 5. 設計 doc・RFC（Markdown のリポジトリ文書、Notion、Google Docs など）

- 案の比較は、案ごとに**同じ形式**の図（wireframe なら同じ忠実度、構成図なら同じ範囲・向き）を並べ、比較表を添える。
- リポジトリ内の設計 doc は、図を Mermaid か SVG で書くと差分管理できる。ラスター画像（PNG）は編集できなくなるので、元データ（HTML・Mermaid のソース）の場所も書く。

## 6. ターミナル（Claude の返答そのもの）

- 画像は表示されない。Mermaid も描画されない。
- 会話で説明するときは、表・ASCII 図・コードブロックで視覚化する。
- 画像や HTML を作ったら、絶対パスを示し「ブラウザで開くと before / after を比べられる」のように何が見られるかを書く。
