# 出力形式: HTML（既定）

## 作るもの

- **単一の自己完結した `.html` ファイル**。CSS と JS はインラインで書く
- 外部リソースを読み込まない（CDN のフォント・スクリプト・リモート画像は使わない）。オフラインでも、ファイルを送っただけでも同じ表示になるようにする
- ビルドツールは使わない。ブラウザでファイルを直接開けば動くこと
- ファイル名は `wireframe-<対象>.html`（例: `wireframe-checkout.html`）。thumbnail ボードは `wireframe-<対象>-thumbnails.html` として別ファイルにする（検討の段階が違うものを 1 ページに混ぜない）

## ページ構成

```
ページ（土台: 薄い背景 #fafaf8。ワイヤーフレームとは見た目を分ける）
├─ ヘッダー: タイトル「〇〇 ワイヤーフレーム」と、案の切り替え（案があるとき）
├─ セクション（フロー名・案名ごと）
│   ├─ フレーム名（枠の外、上に小さく。2 列をまたぐ）
│   ├─ 左: フレーム（端末枠 / ブラウザ枠の中にワイヤーフレーム）
│   └─ 右: 注釈カードの列（sticky。番号と相互にリンク。「番号注釈」の節）
└─ 未解決の問い
```

- 土台（ページの枠・見出し）とワイヤーフレームの中身と注釈は、見た目で区別する。土台の見出しが画面の中のヘッダーと混同されないようにする
- 複数の案は 1 ファイルにまとめ、キーボードでも操作できる小さな切り替え（`<button>` のタブ、または `<select>`）で比べられるようにする。全案で中身とタスクは揃える
- 複数画面なら、一覧（全フレームを縮小表示）とフレーム単体表示を切り替えられると便利だが、必須ではない。画面数が 4 つ以下なら縦か横に並べるだけでよい

## CSS の起点

共通の見た目のルール（SKILL.md）を CSS 変数にしたもの。これを起点にし、生の値を散らさない。

```css
:root {
  --w-canvas: #ffffff;   /* 画面の背景 */
  --w-surface: #f4f4f6;  /* 面・プレースホルダー */
  --w-border: #c9c9d1;   /* 線・入力欄 */
  --w-ink2: #62626b;     /* 補助文字 */
  --w-ink1: #26262e;     /* 本文・見出し */
  --w-accent: #4338ca;   /* 主要操作と選択状態だけ */
  --w-error: #b42318;    /* 入力エラー・破壊的操作だけ */
  --note: #d33;          /* 注釈だけ */
  --font: system-ui, -apple-system, "Hiragino Sans", "Noto Sans JP", sans-serif;
  --sp-1: 4px; --sp-2: 8px; --sp-3: 12px; --sp-4: 16px; --sp-6: 24px; --sp-8: 32px;
}
.wf { font-family: var(--font); color: var(--w-ink1); background: var(--w-canvas); }
.wf .t-caption { font-size: 12px; line-height: 16px; }
.wf .t-body    { font-size: 14px; line-height: 20px; }
.wf .t-heading { font-size: 18px; line-height: 24px; font-weight: 600; }
.wf .t-title   { font-size: 24px; line-height: 32px; font-weight: 700; }
.wf .media {   /* 画像プレースホルダー: 何の画像かをラベルで書く */
  background: var(--w-surface); border: 1px solid var(--w-border);
  display: grid; place-items: center; color: var(--w-ink2); font-size: 12px;
}
```

番号マーカーと注釈カードの CSS は「番号注釈」の節にまとめる。

- 影・グラデーション・Web フォントは足さない。角丸は 4px 程度まで
- 端末枠は CSS で描く: モバイルは `width: 375px; height: 812px; overflow: auto` の箱、PC は `width: 1440px` のブラウザ枠（大きすぎるときは土台側で `transform: scale()` して縮小表示し、中身自体は実寸で組む）

## 番号注釈

番号と注釈は、フレームの**横**に並べ、互いに押して行き来できるようにする。下にまとめると、番号と説明を見比べるたびに上下にスクロールすることになるからだ。

### 置き方

- 番号マーカー `.nm` は、注釈する部品の**見出しや説明文の末尾にインラインで**置く（`<span class="nm" aria-label="注釈 1">1</span>`）。UI の上に `position: absolute` で重ねない。重ねると下の文字や操作が隠れ、レイアウトが変わるとずれる
- 注釈は `<ol class="notes">` の `<li>` 1 つを 1 枚のカードにする。`li` の順番と番号を一致させる（JS は「何番目の `li` か」と「マーカーの数字」で両者を結ぶ）
- カードの中身:
  - `.nt`: 見出し 1 行。読み手がこの部品で何を得るか（「いつ失敗したかが分かる」）
  - `.nb`: 本文 1〜3 文。配置の理由・条件で変わる表示・押した結果
  - `.ask`（あれば）: 見出し「確認したいこと」と、この要素に結び付く問い
- 画面の中のタブ・案で注釈の組が変わるときは、`<ol class="notes" data-tab-panel="…">` を組ごとに作り、表示中の組以外に `hidden` を付ける。番号は組ごとに 1 から振る

### CSS と JS の起点

```html
<section class="frame">
  <h3 class="fname">案A 一覧</h3>
  <div class="scaler"><!-- 端末枠 / ブラウザ枠。中に .nm を置く --></div>
  <ol class="notes">
    <li><span class="nm" aria-label="注釈 1">1</span><span>
      <b class="nt">いつ失敗したかが分かる</b>
      <span class="nb">下の段が書き込めなかった回数です。棒を押すと、下の表がその日の分になります。</span>
      <span class="ask"><span class="ask-h">確認したいこと</span>失敗の割合に、対応を始める目安はありますか？</span>
    </span></li>
  </ol>
</section>
```

```css
.frame { display: grid; grid-template-columns: max-content minmax(260px, 1fr); column-gap: 20px; align-items: start; }
.frame > .fname { grid-column: 1 / -1; }
.frame > [hidden] { display: none !important; }
.nm { /* 注釈の番号マーカー */
  width: 20px; height: 20px; border-radius: 50%; flex: none;
  background: var(--note); color: #fff; font-size: 12px; font-weight: 600;
  display: inline-grid; place-items: center; vertical-align: middle;
}
.scaler .nm { cursor: pointer; }
.scaler .nm.hl { outline: 3px solid var(--note); outline-offset: 3px; animation: nm-pulse .6s ease-out 2; }
@keyframes nm-pulse { 50% { transform: scale(1.35); } }
@media (prefers-reduced-motion: reduce) { .scaler .nm.hl { animation: none; } }
.frame > .notes { list-style: none; margin: 0; padding: 2px; display: flex; flex-direction: column; gap: 10px;
  position: sticky; top: 16px; max-height: calc(100vh - 32px); overflow: auto; }
.frame > .notes li { display: flex; gap: 10px; align-items: flex-start; cursor: pointer;
  background: #fff; border: 1px solid #d6d6dc; border-radius: 6px; padding: 10px 12px; font-size: 13px; line-height: 1.6; }
.frame > .notes li:hover { border-color: #b0b0ba; }
.frame > .notes li.hl { border-color: var(--note); box-shadow: 0 0 0 2px var(--note) inset; background: #fff6f6; }
.frame > .notes li > span { display: flex; flex-direction: column; gap: 4px; }
.frame > .notes li:focus-visible, .scaler .nm:focus-visible { outline: 2px solid var(--w-accent); outline-offset: 2px; }
.nt { font-size: 14px; color: var(--w-ink1); }
.nb { font-size: 13px; color: #3a3a44; line-height: 1.65; }
.ask { margin-top: 4px; padding: 8px 10px; background: #fbf7ee; border: 1px solid #e9dcb9; border-radius: 6px;
  display: flex; flex-direction: column; gap: 6px; }
.ask-h { font-size: 11px; font-weight: 700; color: #8a6a1c; }
```

`.sticky` の `top` は、ページ上部に固定のヘッダー（案の切り替え）があるならその高さだけ足す。

```js
(() => {
  const pick = (frame, n, from) => {
    frame.querySelectorAll('.hl').forEach(e => e.classList.remove('hl'));
    const card = frame.querySelectorAll(':scope > .notes:not([hidden]) > li')[n - 1];
    const marks = [...frame.querySelectorAll('.scaler .nm')].filter(m => m.textContent.trim() === String(n));
    if (card) { card.classList.add('hl'); if (from === 'screen') card.scrollIntoView({ block: 'nearest', behavior: 'smooth' }); }
    marks.forEach(m => { void m.offsetWidth; m.classList.add('hl'); }); // offsetWidth で reflow させ、連続で押してもアニメーションをやり直す
    if (from === 'card' && marks[0]) marks[0].scrollIntoView({ block: 'center', behavior: 'smooth' });
  };
  const isKey = e => e.key === 'Enter' || e.key === ' ';
  document.querySelectorAll('.frame').forEach(frame => {
    // 画面を JS で描き直してもマーカーを押せるように、追加されたマーカーにも role を付け直す
    const prep = () => frame.querySelectorAll('.scaler .nm:not([role])').forEach(m => { m.setAttribute('role', 'button'); m.tabIndex = 0; });
    prep();
    new MutationObserver(prep).observe(frame.querySelector('.scaler'), { childList: true, subtree: true });
    const fromScreen = e => { const m = e.target.closest('.scaler .nm'); if (m) { e.preventDefault(); pick(frame, Number(m.textContent.trim()), 'screen'); } };
    frame.addEventListener('click', fromScreen);
    frame.addEventListener('keydown', e => { if (isKey(e)) fromScreen(e); });
    frame.querySelectorAll(':scope > .notes > li').forEach(li => {
      li.tabIndex = 0;
      const go = () => pick(frame, [...li.parentElement.children].indexOf(li) + 1, 'card');
      li.addEventListener('click', go);
      li.addEventListener('keydown', e => { if (isKey(e)) { e.preventDefault(); go(); } });
    });
  });
})();
```

## 部品

- **本物の要素を使う**: ボタンは `<button>`、入力は `<input>` / `<textarea>` / `<select>`、スイッチは `<button role="switch">`。`<div>` をボタン風に塗らない
- 見出し・リスト・ランドマーク（`<header>` `<nav>` `<main>`）を正しく使う。読み上げ順と見た目の順番を揃える
- フォーカスリングを消さない（`outline: 2px solid var(--w-accent)`）
- アイコンは未確定なら灰色の丸・四角のプレースホルダーにする。▾ × ⚙ などの文字をアイコン代わりにしない。アイコンだけのボタンには `aria-label` を付ける

## 動き

- 問いの確認に役立つときだけ、クリックで画面が切り替わる程度の動きを入れる（タブ切り替え、開閉、次へ・戻る）
- 遷移は、実際に押すボタン・行に付ける。画面全体のどこを押しても進む、のようにはしない
- 配線していない操作は、押しても何も起きないことが分かるようにするか、「対象外」と書く
- アニメーション・保存・API の模擬・状態管理は作らない

## 確認

ブラウザで開いて確認してから返す（`playwright-cli` skill があればそれでスクリーンショットを撮る）:

- [ ] PC 向けは 1440px と 1280px、モバイル向けは 375px と 360px の幅で、意図しない横スクロール・はみ出し・文字の重なりが無い
- [ ] 実装したクリックの道筋をすべて辿れる。案の切り替えが動く
- [ ] 画面の中の番号すべてに対応する注釈カードがあり、番号を押すとカードが、カードを押すと番号が強調される（画面の中のタブを切り替えた後も）
- [ ] PC 向けのフレームでは 1280px 幅でも注釈の列が 260px 以上あり、潰れない（足りなければ `.scaler` の縮小率を上げる）
- [ ] キーボード（Tab）でフォーカスが見え、順番が自然
- [ ] 外部リソースを読んでいない（`http` で始まる `src` / `href` / `url()` / `@import` が無い）
- [ ] lorem ipsum・「テキスト」「ボタン」のような仮の文字列が残っていない
- [ ] 色が付いているのは主要操作・選択状態・エラー・注釈だけ
