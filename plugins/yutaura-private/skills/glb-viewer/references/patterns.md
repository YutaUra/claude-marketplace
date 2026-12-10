# 埋め込みパターン

どれも three.js の importmap が要る（standalone はテンプレートに入っている）。

```html
<script type="importmap">{"imports":{
  "three":"https://cdn.jsdelivr.net/npm/three@0.170.0/build/three.module.js",
  "three/addons/":"https://cdn.jsdelivr.net/npm/three@0.170.0/examples/jsm/"}}</script>
```

## 1. 既存のページにタグ 1 つで差し込む（Web Component）

```html
<glb-viewer src="room.glb">
  <script type="application/json">{"coords":{"up":"z","unit":"cm"},"height":"300px"}</script>
</glb-viewer>
<script type="module">
  import { defineGlbViewerElement } from "./glb-viewer.js";
  defineGlbViewerElement();
</script>
```

- 記事・ドキュメント・ダッシュボードの途中に置ける。幅は親要素に合わせ、高さは `height`
- 同じページに何個置いてもよい（それぞれ独立）
- タグ名を変えたいなら `defineGlbViewerElement("room-view")`

## 2. 自前の UI で操作する（API）

```html
<button id="inside">室内</button><div id="panel"></div>
<main id="stage"></main>
<script type="module">
  import { mountGlbViewer } from "./glb-viewer.js";
  const stage = document.getElementById("stage");
  stage.addEventListener("glb-select", (e) => {
    document.getElementById("panel").textContent = e.detail.label + ": " + e.detail.dimensions;
  });
  const viewer = await mountGlbViewer(stage, {
    source: "room.glb",
    config: { coords: { up: "z", unit: "cm" }, toolbar: false, info: false, views: { /* ... */ } },
  });
  document.getElementById("inside").onclick = () => viewer.setView("inside");
</script>
```

- `toolbar: false` / `info: false` で組み込みの UI を消し、controller とイベントだけで組む
- grid / flex の中に置いてよい（canvas はレイアウトの計算に加わらない）
- 足りない機能（ラベルの 3D 表示、アニメーションなど）は `viewer.three` の `scene` / `camera` に直接足す

## 3. バンドラ（Vite など）で使う

```js
import * as THREE from "three";
import { OrbitControls } from "three/addons/controls/OrbitControls.js";
import { GLTFLoader } from "three/addons/loaders/GLTFLoader.js";
import { mountGlbViewer } from "./glb-viewer.js";

await mountGlbViewer(el, { source: url, config, three: { THREE, OrbitControls, GLTFLoader } });
```

`three` を渡すと動的 import をしないので、利用側の three.js（バージョンも利用側の選択）がそのまま使われる。

## 4. 1 ファイルで配る（standalone）

```bash
bun scripts/build-standalone.ts --glb room.glb --config room.config.json --title "部屋" --out room.html
```

- **Moshi**: 出力先を `~/.moshi/visuals/<名前>.html` にして `::moshi-visual{file="..."}` で見せる（512 KB まで）
- **iPhone / Mac のブラウザで開く**: `~/public_html` が tailscale serve で配信されている環境（linux-pc）なら、tailnet-share skill の手順で置いて URL を渡す。serve の設定を自分で足さない

## Sculta の .glb を表示する

Sculta は Z が上・`units("cm")` などで書くので、設定も `coords: { up: "z", unit: "cm" }` にすると、Sculta のスクリプトと同じ数値で視点やカットの高さを書ける。
部品名は Sculta の変数名（`_` で始まる一時的なものは書き出されない）。`--scene` / `scene: true` で全部品を 1 つの .glb に書き出すこと。

部屋（壁を 110cm でカット、室内の視点ではカットしない）の例: `assets/examples/sculta-room.config.json`
