---
name: glb-viewer
description: >
  .glb（glTF 2.0）の 3D モデルを、three.js でブラウザに表示する汎用ビューア。視点の切り替え・壁などの水平カット・
  部品のタップで寸法表示・部品ごとの表示切替ができ、使い方を利用側で選べる:
  (a) .glb を埋め込んだ 1 ファイルの HTML を生成（Moshi・tailscale serve・共有用）、
  (b) 既存の HTML にタグ 1 つ <glb-viewer> で差し込む、(c) JS の API で組み込み、ボタンやパネルを自前の UI にする。
  Use when: (1)「3D をブラウザで見せて」「glb を HTML で表示して」「three.js で見られるようにして」と言われたとき、
  (2) Sculta / Blender / CAD などで作った .glb を、回したり中に入ったりして確認できる形で人に見せたいとき、
  (3) 既存のページ・ドキュメント・ダッシュボードに 3D ビューを埋め込みたいとき、
  (4) 部屋・家具・部品の配置を、寸法を確かめながら見せたいとき。
  3D モデルそのものを作る作業（Sculta・Blender などの担当）、写真のような仕上がりのレンダリング、
  .glb 以外の形式（.stl / .obj / .step）をそのまま表示したいとき（先に .glb へ書き出す）には使わない。
---

# glb-viewer

`.glb` を three.js で表示する、埋め込み用のビューア。**モデルを作る道具とは切り離してあり**、どこで作った `.glb` でも表示できる。

## できること

- **視点の切り替え**: 名前付きの視点をボタンで切り替える。指定しなければ、モデルの大きさから「俯瞰・真上・正面」を自動で作る
- **水平カット**: 指定した部品（壁など）を、ある高さより上だけ描画しない。部屋を上から覗くドールハウス表示になる。視点ごとにオン / オフを決められる
- **部品の選択**: タップした部品を枠で強調し、名前と寸法（幅 × 奥行 × 高さ）を出す。選べる部品は絞れる
- **操作**: ドラッグで回転、ピンチ / ホイールでズーム、右ドラッグ / 2 本指で移動

部品の名前は `.glb` のノード名（Sculta なら `bed = ...` の `bed`）。

## 使い方を選ぶ

| やりたいこと | 使う入口 |
| --- | --- |
| 1 ファイルで渡したい・Moshi で見せたい・tailscale serve で公開したい | **standalone**: `scripts/build-standalone.ts` で HTML を生成 |
| 既存のページに 3D を差し込みたい | **Web Component**: `<glb-viewer src="model.glb">` |
| ボタン・パネルを自前で作りたい / 他の UI と連動させたい | **API**: `mountGlbViewer(container, options)` が返す controller を操作 |

### standalone（1 ファイルの HTML）

```bash
bun ${CLAUDE_PLUGIN_ROOT}/skills/glb-viewer/scripts/build-standalone.ts \
  --glb model.glb --config viewer.config.json --title "タイトル" --out viewer.html
```

- `.glb` を base64 で埋め込み、three.js だけ CDN（jsdelivr、`three@0.170.0` 固定）から読む。外部ファイルは要らない
- 設定は生成時に検証する（誤った `coords` などはここでエラーになる）
- URL の `#視点名` で最初の視点を選べる（例: `viewer.html#inside`）。読み込み後は `window.glbViewer` が controller
- bun が無い環境では `nix run nixpkgs#bun -- <script> ...` で動かす

### Web Component / API

`assets/glb-viewer.js` を利用側のページから読み込める場所に置く（コピーでよい）。three.js は利用側の importmap の `"three"` / `"three/addons/"` を使う。
書き方は `references/patterns.md`。

## 設定（共通）

すべての入口で同じ設定オブジェクトを使う。主な項目:

| 項目 | 既定 | 内容 |
| --- | --- | --- |
| `coords` | `{ up: "y", unit: "m" }` | **設定に書く座標の書き方**。Sculta・CAD なら `{ up: "z", unit: "cm" }` にすると、モデルと同じ座標で視点やカットの高さを書ける |
| `views` | 自動（俯瞰・真上・正面） | `{ 名前: { label, position, target, clip? } }` |
| `clip` | なし | `{ parts: ["walls"], height: 110, enabled?, label? }` |
| `labels` | `{}` | 部品名 → 表示名 |
| `pick` | 全部品 | `{ include?: [...], exclude?: [...] }` |
| `toolbar` / `info` | `true` | 組み込みのボタン列 / 情報欄を出すか。自前の UI にするなら `false` |
| `height` | `"460px"` | 3D 表示部分の高さ（CSS の値） |

全項目・controller のメソッド・イベント・CSS 変数は `references/api.md`。Sculta の部屋の設定例は `assets/examples/sculta-room.config.json`。

## 注意

- **座標の向き**: `.glb` は常に Y が上・メートル。Z が上のツールの `(x, y, z)` は three.js では `(x, z, -y)`。`coords` を正しく書けば換算は不要
- **file:// では `src` の .glb を読めない**（ブラウザが file:// の fetch を拒否する）。Web Component / API で URL を渡すときは HTTP で配信する。standalone は埋め込みなので file:// で開ける
- **Moshi で見せるとき**: `~/.moshi/visuals/` に standalone を置く。Moshi は 512 KB までなので、大きな `.glb` は入らない
- 確認はヘッドレス Chromium（`--use-angle=swiftshader --enable-unsafe-swiftshader --virtual-time-budget=8000 --screenshot`）で各視点を撮って見る
