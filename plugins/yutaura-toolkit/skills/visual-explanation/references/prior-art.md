# 先行する skill から取り入れたもの

2026-12 時点で公開されている、PR に視覚情報を付ける skill・図を作る skill を読み、取り入れた点と、取り入れなかった点を記録する。
多くはコミュニティ製で、内容の正しさは各自で確かめている。読めたのは一部で、読めなかった部分は推測していない。

| skill | 取り入れた点 | 取り入れなかった点（理由） |
| --- | --- | --- |
| github/awesome-copilot `pr-screenshots`（visual-pr プラグイン） | before は変更前に撮る / 等倍で撮って縮小しない、表示幅は `<img width>` で / 主要な画像は `<details>` に畳まない / 変更点ごとに見出し＋before・after / 1 画像につき 1〜2 文 / Azure DevOps の attachments API の注意 | GitHub では orphan ブランチに画像を commit する回避策（gh の `--attach` が使えるようになったため。リポジトリに残り、private では表示に認証が要る） |
| playwright-core 同梱 `playwright-cli` の `references/pr-attachments.md` | `gh --attach` の使い方、本文のローカルパスの書き換え、push 権限と github.com / Enterprise Cloud 限定、CI の失敗の証跡を PR コメントに貼る方法、「リファクタ・バックエンドだけの変更には付けない」 | — |
| tonkotsuboy `github-upload-image-to-pr` | `--attach` を第一に、使えない環境ではブラウザのコメント欄の添付で URL だけ得て投稿せずに本文へ入れる | Chrome DevTools MCP 前提の手順（このリポジトリでは playwright-cli skill に置き換え） |
| oh-my-opencode `github-attachment-upload` | 証跡ファイルはリポジトリの外に置く、認証情報をログや本文に出さない、撮れなかったときは理由を書いて先に進む | 非公開の upload エンドポイントを Cookie / CSRF トークンで直接叩く方式（壊れやすく、認証情報を扱うため） |
| fellowship-dev `visual-evidence` | 撮影は best effort（失敗しても PR 作成を止めない）、タイミング・操作のバグ（ダブルクリック、読み込み中、競合）は動画で、バックエンド・設定・CLI・テストだけの変更には付けない | クラウドストレージへのアップロード（公開範囲を管理できない） |
| coleam00 `excalidraw-diagram-skill`（解説記事経由） | 図の形を中身の性質に合わせる（層・パイプライン・分岐・並置・時間軸）、テキスト除去テスト、描画して見て直すループを 2〜4 回で打ち切る | Excalidraw JSON の生成（GitHub で描画されず差分管理しにくい。Mermaid を第一にした） |

## この skill がこれらと違う点

- PR に限らず、issue・設計 doc・作業報告・Slack など「人に伝える文書」全般を対象にする。
- 「スクリーンショットを撮る手順」より前に、**読み手の問いから視覚情報の要否と種類を選ぶ**段階を置く（画面の無い変更では図か表、付けない判断も含む）。
- 実画面と wireframe を、状況ごとに選び分ける（実装前・構造だけを見せたいときは wireframe）。
- 判断の根拠を、マルチメディア学習・認知負荷・視覚的比較・アニメーション研究に置き、俗説を退ける（`research-basis.md`）。
