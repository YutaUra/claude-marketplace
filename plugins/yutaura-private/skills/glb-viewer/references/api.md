# API リファレンス

`assets/glb-viewer.js` が export するもの。

## mountGlbViewer(container, options) → Promise<controller>

`container` の中にビューアを作る。

| options | 内容 |
| --- | --- |
| `source` | 必須。URL 文字列・`ArrayBuffer`・`Uint8Array`・`{ base64 }` のどれか |
| `config` | 設定オブジェクト（下記） |
| `three` | `{ THREE, OrbitControls, GLTFLoader }`。渡さなければ importmap の `"three"` から動的 import する。バンドラで three.js を入れている場合はこれで渡す |
| `onSelect` | 部品を選んだときに `detail`（下記）で呼ばれる |

## defineGlbViewerElement(tagName = "glb-viewer", three?)

Web Component を登録する。属性:

- `src`: .glb の URL
- `config`: 設定の JSON。長くなるなら属性の代わりに子要素 `<script type="application/json">` に書ける

要素の `controller` プロパティに controller が入る。イベントは `glb-ready`（detail = controller）、`glb-error`、`glb-select`。

## 設定

| 項目 | 既定 | 内容 |
| --- | --- | --- |
| `coords.up` | `"y"` | 設定に書く座標の上方向。`"y"` か `"z"` |
| `coords.unit` | `"m"` | 設定に書く座標の単位。`m` / `cm` / `mm` |
| `displayUnit` | `coords.unit`（m のときは cm） | 寸法表示の単位 |
| `views` | 自動 | `{ 名前: { label, position: [x,y,z], target: [x,y,z], clip?: boolean } }`。書いた順にボタンが並ぶ。`clip` を書いた視点では、切り替え時にカットのオン / オフも合わせる |
| `initialView` | 最初の視点 | 開いたときの視点名 |
| `clip.parts` | — | カットする部品名の配列（必須） |
| `clip.height` | — | この高さ（`coords.unit`）より上を描画しない（必須） |
| `clip.enabled` | `true` | 開いたときにカットするか |
| `clip.label` | `"{height}{unit} でカット"` | ボタンの文字 |
| `labels` | `{}` | 部品名 → 表示名 |
| `pick.include` / `pick.exclude` | なし | 選択できる部品を絞る（壁や床を外すなど） |
| `toolbar` | `true` | 組み込みのボタン列 |
| `info` | `true` | 操作説明・選択結果の情報欄 |
| `height` | `"460px"` | 3D 表示部分の高さ。`"100%"` なら親要素の高さに合わせる |
| `shadows` | `true` | 影を描くか（重いときは false） |

## controller

| メンバー | 内容 |
| --- | --- |
| `parts` | 部品名の配列 |
| `views` | 視点名の配列 |
| `setView(name)` | 視点を切り替える |
| `setClip(enabled, height?)` | カットのオン / オフと高さ（`coords.unit`）を変える |
| `select(name \| null)` | 部品を選ぶ / 選択を外す。`detail` を返す |
| `setVisible(name, visible)` | 部品を隠す / 出す |
| `three` | `{ THREE, scene, camera, renderer, controls, gltf }`。足りない機能は直接 three.js で足す |
| `dispose()` | 描画を止めて DOM から外す |

`detail` は `{ name, label, sizeMeters: [x, y, z], dimensions: "幅 … × 奥行 … × 高さ … cm" }`。
選択時には container から `glb-select` イベント（bubbles）も出る。

## 見た目（CSS 変数）

ページ側で上書きできる。指定が無ければ `--foreground` / `--border` / `--primary` / `--muted-foreground`（Moshi のテーマ変数）を使う。

| 変数 | 対象 |
| --- | --- |
| `--glbv-fg` | 文字色 |
| `--glbv-muted` | 情報欄の文字色 |
| `--glbv-border` | 枠線 |
| `--glbv-accent` / `--glbv-accent-fg` | 選択中のボタン |
| `--glbv-bg` | 3D 表示部分の背景 |

クラス名は `glbv-` で始まる（`.glbv-bar` / `.glbv-stage` / `.glbv-info`）。
