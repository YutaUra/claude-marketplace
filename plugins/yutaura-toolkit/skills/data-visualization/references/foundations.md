# 基礎原則: 知覚・色・軸・注釈・アクセシビリティ・誤解を招く表現

どの手法にも効く横断ルール。各項目を「原則 / 根拠 / やること / やらないこと」で書く。
個別の手法の選び方はカテゴリ別の reference を、UI・ダッシュボード・インタラクション・状態設計（7〜12 節）は `ui-dashboard.md` を参照する。
研究の結果が割れているもの・一次資料を確認しきれていないものは「要確認」と明記している。

---

## 0. 判断表（問い/条件 → 推奨）

| 問い・状況 | 推奨 | 参照節 |
| --- | --- | --- |
| 量を正確に比べさせたい | 共通軸上の位置（ドット・棒・折れ線）、次点で長さ | 1.2 |
| 量の大小を「ざっくり」だけ伝えたい（正確さ不要） | 面積・色の濃さでも可（ただし凡例と数値ラベルを添える） | 1.2, 1.9 |
| 重要な 1 系列だけ目立たせたい | 他をグレーにし、強調色 1 色（前注意属性） | 1.5 |
| 連続値を色で表す（0→最大） | sequential（明度が単調に変わる。viridis 等） | 2.1, 2.2 |
| 中央に意味のある基準点がある（0、平均、目標） | diverging（中央を無彩色に） | 2.1 |
| カテゴリを色で区別する | categorical。目安 7 色以下、超えたら統合・小分割・直接ラベル | 2.1, 2.4 |
| 棒グラフの縦軸 | 必ず 0 起点 | 3.1 |
| 折れ線の縦軸 | 変化が主題なら 0 でなくてよい。0 付近のデータや比率なら 0 を入れる | 3.1 |
| 単位の違う 2 指標の関係を見せたい | 二軸より「縦に並べた 2 枚（x 軸共有）」か「指数化（基準=100）」か散布図 | 3.2 |
| 桁が大きく違う値・成長率を見せたい | 対数軸（読み手に明示）。一般読者向けなら線形との併記も検討 | 3.3 |
| 外れ値 1 本のせいで他が潰れる | 軸切断より、外れ値に注記・別パネル・対数 | 3.4 |
| 読み手に結論を伝えたい | 結論を言うタイトル + 図中注釈 + 直接ラベル | 4 |
| スクリーンリーダー利用者にも伝える | 短い alt + 長い説明 + データ表 | 5 |
| 平均値だけで比較しようとしている | 分布（ドット・箱ひげ・ヒストグラム）か区間を併記 | 6.5 |

---

## 1. 基礎理論・知覚

### 1.1 Bertin の視覚変数（Visual Variables）
- 原則: グラフは「マーク（点・線・面）」に「視覚変数」を割り当てて作る。視覚変数ごとに表せるデータの性質が違う。
- 根拠: Bertin『Semiology of Graphics』(1967)。位置（平面の 2 次元）に加え、網膜変数として サイズ・明度(value)・テクスチャ・色相・方向・形 を挙げ、それぞれを「選択的（それだけ拾える）」「連合的（まとめて見える）」「順序的」「量的」の性質で分類した。量的とされたのは位置とサイズのみ。明度・サイズは「解離的」（目立ち方が値に引きずられ、他の変数と組み合わせると読みにくい）。※変数の数や分類は文献により差がある（後続研究で透明度・ぼかし等が追加されている）。
- やること:
  - 量（数値）→ 位置・長さ・サイズ。順序（低/中/高）→ 明度・サイズ。カテゴリ → 色相・形・テクスチャ。
  - 一番重要な変数を一番精度の高いチャネル（位置）に割り当てる。
- やらないこと:
  - カテゴリに明度のグラデーションを使う（順序があるように見える）。
  - 量を色相（虹色）や形で表す。

### 1.2 Cleveland & McGill の知覚精度ランキングと追試
- 原則: 人が量を比べるときの正確さは、使う視覚チャネルで大きく変わる。正確に比べさせたいなら「共通軸上の位置」を使う。
- 根拠:
  - Cleveland & McGill "Graphical Perception" (JASA, 1984)。正確な順に: 共通軸上の位置 > 揃っていない軸上の位置 > 長さ・方向・角度 > 面積 > 体積・曲率 > 濃淡・彩度。
  - Heer & Bostock (CHI 2010) が Mechanical Turk で追試し、順位はおおむね再現。矩形面積の判断精度は円面積とほぼ同等、チャートのアスペクト比やグリッド間隔の影響も調べている。
  - 円グラフについて: Spence & Lewandowsky (1991) は「割合の判断では円と棒に大差なし、複雑な比較ではむしろ円がわずかに有利、どちらも表より優れる」と報告。Kosara & Skau (EuroVis 2016) は円/ドーナツの読み取りで「中心角」は最も効いていない手がかりで、弧の長さ・面積が使われていること、ドーナツの精度は円とほぼ同等であることを示した。→「円グラフは常に悪い」は研究から言えない。言えるのは「多数の値の大小を正確に比べるなら棒の方が向く」「部分と全体（特に 1/4・1/2 付近）を示すなら円も使える」。
- やること:
  - 大小比較・ランキングは棒（共通ベースライン）かドットプロット。
  - 部分と全体で、項目が少なく（2〜5 程度）大まかな割合を伝えたいだけなら円/ドーナツも可。数値ラベルを付ける。
- やらないこと:
  - 細かい差を面積・色の濃さ・角度だけで比べさせる。
  - 積み上げ棒の中間セグメント同士を比べさせる（ベースラインが揃っていない＝「揃っていない位置」の比較になる）。

### 1.3 Mackinlay の表現力（Expressiveness）と有効性（Effectiveness）
- 原則: まず「データの事実をすべて・事実だけ表せるエンコードか（表現力）」で候補を絞り、次に「知覚的に正確に読めるか（有効性）」で順位を付ける。
- 根拠: Mackinlay "Automating the Design of Graphical Presentations of Relational Information" (ACM TOG, 1986)。APT というシステムで Bertin を形式化し、データ型（量・順序・名義）ごとにチャネルの有効性順位を定義した。重要な情報ほど有効なチャネルに割り当てる。
- やること: 名義データに順序を暗示するエンコード（グラデーション・数値順の並び）を使っていないか点検する。
- やらないこと: 「存在しない事実」を図に持ち込む（例: 名義カテゴリを線でつなぐと連続・推移があるように見える）。

### 1.4 Munzner の What–Why–How とタスク分類（Brehmer & Munzner）
- 原則: 手法を選ぶ前に「何のデータか（What）」「なぜ見るのか＝タスク（Why）」「どう見せるか（How: エンコード・操作）」を分けて決める。
- 根拠: Munzner『Visualization Analysis and Design』(2014)。Brehmer & Munzner "A Multi-Level Typology of Abstract Visualization Tasks" (IEEE TVCG, 2013) は、Why（consume: 提示/発見/楽しむ、search: lookup/browse/locate/explore、query: identify/compare/summarize）、How（encode, select, navigate, arrange, filter, aggregate など）、What（入力と出力）でタスクを記述する。
- やること: 依頼を「誰が・どのタスク（探す? 比べる? 要約する?）を・どのデータで」に言い直してから手法を選ぶ。wireframe ではチャートの枠に「このチャートで答える問い」を 1 行書く。
- やらないこと: 「見栄えのするチャート種類」から先に決める。

### 1.5 前注意属性（Preattentive Attributes）
- 原則: 色相・明度・サイズ・方向・動きなどの一部の差は、注意を向ける前に（並列・自動で）検出される。強調に使える一方、乱用すると全部が目立って何も目立たない。
- 根拠: Healey & Enns "Attention and Visual Memory in Visualization and Computer Graphics" (IEEE TVCG, 2012) のサーベイ。複数特徴の組み合わせ（例: 赤い円かつ大きい）は前注意的に検出されにくい（conjunction search）。
- やること: 強調したい 1 要素だけ色を変え、他はグレー。強調は 1 種類の属性で行う。
- やらないこと: 全系列に彩度の高い色を付ける。2 つ以上の属性の組み合わせでしか見分けられない強調。

### 1.6 ゲシュタルト原則
- 原則: 近接・類似・閉合・連続・囲み・結合によって、人は要素をまとまりとして見る。レイアウトと凡例の配置はこれに沿わせる。
- 根拠: ゲシュタルト心理学。可視化では Few、Munzner、Ware『Information Visualization: Perception for Design』などが解説。
- やること: 関連する KPI は近くに置き、背景の囲みや余白でグループを作る。ラベルはデータの近く（近接）。同じ指標は全チャートで同じ色（類似）。
- やらないこと: 無関係な要素を罫線で囲んで同じグループに見せる。凡例をデータから遠く離す。

### 1.7 Tufte の data-ink と chartjunk、それへの反証的研究
- 原則: データを表さないインク（重い罫線・背景・装飾・3D 効果）は減らす。ただし「装飾は常に悪い」とは研究から言えない。目的が記憶・関心なら適度な装飾は有害とは限らない。
- 根拠:
  - Tufte『The Visual Display of Quantitative Information』(1983): data-ink ratio、chartjunk。
  - Bateman et al. "Useful Junk?" (CHI 2010): 装飾的なグラフ（Holmes スタイル）は、表示中の読み取り精度でプレーンと有意差なし、2〜3 週間後の想起は有意に良かった（5 分後は差なし）。
  - Borkin et al. "What Makes a Visualization Memorable?" (IEEE TVCG, 2013): 人が認識できる物体の画像を含む図は記憶されやすい。著者自身が「記憶に残る ≠ 良い可視化」と注意している。
  - Haroz, Kosara & Franconeri "ISOTYPE Visualization" (CHI 2015): データを表すピクトグラム（ISOTYPE）は記憶・関与を改善し、読み取り速度の低下はなかった。一方で無関係な（superfluous）画像は気を散らす。
- やること: 業務・分析用途では装飾を削り、グリッド線は薄く。広報・記事用途で記憶させたいなら、データを表す（またはテーマに関係する）図像は検討してよい。
- やらないこと: 「data-ink を最大化」を目的化して軸ラベル・注釈・単位まで削る（理解に必要なインクは data-ink 以外にもある）。

### 1.8 Tufte の Lie Factor
- 原則: 図で示した効果の大きさは、データの効果の大きさと一致させる。
- 根拠: Tufte (1983)。Lie Factor = 図に示された効果の大きさ ÷ データの効果の大きさ。1 が理想で、0.95〜1.05 を外れたら大きな歪みとした。例: NYT の燃費グラフ（1978）は 14.8。
- やること: 1 次元の値を面積・アイコンの大きさで表すときは、面積（長さではなく）を値に比例させる。
- やらないこと: 値が 2 倍のときにアイコンの縦横をそれぞれ 2 倍にする（面積 4 倍）。

### 1.9 Stevens のべき法則（面積・体積の過小評価）
- 原則: 知覚される大きさは物理量のべき乗に比例し、面積・体積は実際より小さく感じられる。面積・体積で量を表すと差が過小評価される。
- 根拠: Stevens の精神物理学。表では視覚的面積の指数は約 0.7（投影された正方形の刺激）、長さはほぼ 1。体積はさらに小さい指数とされる（値は刺激・課題で変わる）。円の大きさについて Flannery が見かけの大きさに合わせて半径を補正する方式を提案したことが知られる（指数の正確な値は要確認）。
- やること: 量を正確に伝えるなら長さ・位置。バブルを使うなら面積比例にし、凡例に参照円と数値ラベルを付ける。
- やらないこと: 3D の立体（体積）で量を表す。半径を値に比例させる（面積は二乗で誇張される）。

### 1.10 Shneiderman の情報探索マントラ
- 原則: "Overview first, zoom and filter, then details-on-demand."（まず概要、次にズームとフィルタ、詳細は求められたら）。
- 根拠: Shneiderman "The Eyes Have It: A Task by Data Type Taxonomy for Information Visualizations" (1996)。7 つのタスク（overview, zoom, filter, details-on-demand, relate, history, extract）と 7 つのデータ型。著者自身が「出発点」と位置付けている。
- やること: ダッシュボード・探索 UI は、初期表示で全体像、操作で絞り込み、ホバー/クリックで詳細。
- やらないこと: 初期表示で全明細を出す。詳細を見るために全体像を失わせる（戻る導線がない）。

---

## 2. 色

### 2.1 色のスキームは 3 種類（sequential / diverging / categorical）
- 原則: データの性質で色スキームを決める。
- 根拠: Brewer の ColorBrewer、Munzner (2014)、Datawrapper Academy。
- やること:
  - sequential: 低→高の量。明度を単調に変える（1 色相の濃淡、または viridis 系）。
  - diverging: 中央に意味のある基準（0・平均・目標・賛否）がある量。両端を別色相、中央を無彩色/明るい色。
  - categorical: 順序のないカテゴリ。明度が近く色相の異なる色。
- やらないこと: 基準点のないデータに diverging を使う（存在しない「中央」を作る）。カテゴリに明→暗のグラデーション（序列を暗示する。Datawrapper も同様に注意している）。

### 2.2 知覚的に均一なカラーマップ（viridis 等）
- 原則: 連続値の色は、値の等間隔が見た目の等間隔になるよう、明度が単調に変わるものを使う。
- 根拠: viridis は van der Walt & Smith が matplotlib 用に設計（SciPy 2015）、CAM02-UCS 色空間で明度が一定率で変化するよう作られ、matplotlib 2.0 の既定。一般的な色覚多様性でも読みやすく、グレースケールでも順序が保たれるとされる。同系統に magma / inferno / plasma / cividis。
- やること: ヒートマップ・コロプレスは viridis 系か 1 色相の濃淡。グレースケール印刷で順序が読めるか確認。
- やらないこと: 明度が上下する独自グラデーション。

### 2.3 rainbow / jet の問題
- 原則: 虹色（rainbow, jet）は量の表現に原則使わない。
- 根拠: Borland & Taylor "Rainbow Color Map (Still) Considered Harmful" (IEEE CG&A, 2007): 知覚的な順序がない、明度が制御されず不規則に変わる、データにない境界（帯）を作る。matplotlib が jet から viridis に既定を変えた理由も同様。一方 "Rainbow Colormaps Are Not All Bad" (IEEE CG&A, 2023) のように、知覚的に整えた虹系（例: turbo）や、カテゴリ的に領域を識別する用途では利点があるという反論もある。
- やること: 量には viridis 系。どうしても多色相が必要なら知覚的に調整されたもの（turbo 等）を選び、凡例を明示。
- やらないこと: 既定の jet / rainbow をそのまま使う。

### 2.4 カテゴリ色の上限
- 原則: 1 つのビューで色だけで区別させるカテゴリは 7 色程度まで。それ以上は別の手段で。
- 根拠: Healey (1996) は等輝度の色から最大 7 色を素早く正確に検出できたと報告。Datawrapper Academy も 7 色以下を推奨。ただし 2023 年の CHI 論文は大きなパレットでも区別自体は可能（主観的負荷は増え、パレットにより頑健性が違う）と報告しており、「7」は経験則であって硬い閾値ではない。
- やること: 上位数カテゴリだけ色、残りは「その他」でグレーに。小分割（small multiples）や直接ラベルで色依存を減らす。同じカテゴリは全画面で同じ色に固定。
- やらないこと: 15 系列の折れ線をそれぞれ別色で凡例だけで区別させる。

### 2.5 色覚多様性への配慮
- 原則: 色だけで情報を伝えない。特に赤と緑の対比に頼らない。
- 根拠: 赤緑の色覚多様性は北欧系の男性で約 8%、女性で約 0.5% とよく引用される（集団により異なり、日本人男性では約 4〜5% とされる。要確認: 出典により幅あり）。WCAG 1.4.1 Use of Color（レベル A）は色だけで情報を伝えることを禁じる。Okabe & Ito の Color Universal Design パレット（8 色、Wong 2011 Nature Methods で普及）がカテゴリ用の定番。
- やること: 色 + 形/線種/直接ラベル/パターンの二重符号化。シミュレータ（Chrome DevTools の色覚エミュレーション等）で確認。良い/悪いは赤緑でなく青/オレンジ、またはアイコン・符号（▲▼）も添える。
- やらないこと: 赤=悪い、緑=良い を色だけで示す。

### 2.6 コントラスト（WCAG）
- 原則: 図の理解に必要なグラフィカル要素（線・棒・点・区切り）は隣接色と 3:1 以上、文字は 4.5:1 以上（大きい文字は 3:1）。
- 根拠: WCAG 2.1/2.2 SC 1.4.11 Non-text Contrast（AA）: 「理解に必要なグラフィカルオブジェクトの部分」は隣接色と 3:1。W3C の Understanding 文書は、スライス間のコントラストが 3:1 未満でラベル以外に頼れない円グラフを不適合例として挙げる。直接ラベルなど他の手段で理解できる場合は満たし方がある。文字は SC 1.4.3。
- やること: 薄い色の系列には境界線を付ける、背景との 3:1 を確認。隣接する面同士は白い区切り線で分ける。
- やらないこと: 淡いパステルのみで区別させる。グリッドより薄いデータ線。

---

## 3. 軸

### 3.1 ゼロ起点の要否
- 原則: 長さ・面積で値を表す（棒・面）なら 0 起点は必須。位置・傾きで値を表す（折れ線・ドット）なら文脈で決める。
- 根拠: 棒の長さが値に比例しないと Lie Factor が 1 から外れる。Datawrapper Academy は棒の 0 以外の起点を許さず、折れ線は 0 起点不要（ただしデータが 0 に近いなら 0 を入れることを推奨）。Correll, Bertini & Franconeri "Truncating the Y-Axis: Threat or Menace?" (CHI 2020) は、起点を上げるほど知覚される効果は大きくなり、棒でも折れ線でも同様に効き、切断を示す記号やグラデーションでもこの誇張は確実には減らなかったと報告。著者らは「切断は常に悪」ではなく、意図する効果の大きさに合わせて軸範囲を選ぶべきという立場。Pandey et al. (CHI 2015) も切断軸が判断を変えることを示した。
- やること: 棒は 0 から。折れ線は「意味のある変化幅」が見える範囲にし、0 でない場合は軸ラベルではっきり示す。比率・件数など 0 に意味がある量では 0 を入れることを優先。
- やらないこと: 棒グラフの起点を上げて差を誇張する。逆に、意味のある小さな変化（体温など）を 0 起点で平らにする。

### 3.2 二軸（Dual axis）
- 原則: 二軸は避ける。使うなら関係が強く読み手が慣れているとき（気温と降水量など）に限る。
- 根拠: 2 本の軸範囲は任意に選べるため、交点・傾き・相関の見え方を作れてしまう。Datawrapper は一般読者には誤読されやすく、線の交点に意味はないと注意。Isenberg et al. "A Study on Dual-Scale Data Charts" (IEEE TVCG, 2011) では重ね合わせ型（superimposed）の二重スケールが精度・時間とも悪かった（ただしこの研究の刺激は二軸折れ線そのものではなく一般化には注意）。
- やること: x 軸を共有して上下に 2 枚並べる、基準時点=100 に指数化して 1 軸にする、散布図（連結散布図）にする。どうしても二軸なら色で軸と系列を対応させ、軸範囲の決め方（両方 0 起点など）を揃える。
- やらないこと: 交点を「逆転」「一致」と解釈させる。棒と棒の二軸。

### 3.3 対数軸
- 原則: 桁が大きく異なる値、乗法的な変化（成長率・倍率）を見せたいなら対数軸。ただし一般読者は対数の読み方に慣れていない。
- 根拠: 対数では等間隔が等倍率を表し、一定の成長率は直線になる。COVID-19 グラフの研究（Romano et al. 2020, 要確認）では一般読者が対数スケールを線形より誤読しやすいと報告されている。
- やること: 軸に「対数」と明記し目盛を 1, 10, 100… のように実値で振る。一般向けは線形との切替や併記を検討。
- やらないこと: 0 や負値を含むデータに対数軸（定義できない）。対数軸で棒グラフ（長さの意味が壊れる）。

### 3.4 軸の切断（broken axis）
- 原則: 軸の切断は外れ値を収めるための最終手段。
- 根拠: Correll et al. (2020) は切断記号を付けても誇張が確実には減らないと報告。Isenberg et al. (2011) は二重スケールの中では「切り抜き（cut-out）」型が良かったとする。
- やること: 外れ値に注記して枠外へ、外れ値だけ別パネル、対数軸、を先に検討。
- やらないこと: 棒グラフで切断して棒の長さ比を壊す。

### 3.5 アスペクト比と並び順
- 原則: 折れ線の傾きの印象はアスペクト比で変わる。カテゴリの並びは読み手のタスクに合わせる。
- 根拠: Cleveland の banking to 45°（平均的な線分の傾きを 45° 付近にすると傾きの比較がしやすい）。Pandey et al. (2015) はアスペクト比も歪み手法として検証。
- やること: 名義カテゴリの棒は値でソート（大小を読みやすい）。順序・時間のあるカテゴリはその順を保つ。複数の小さなグラフで同じ並び順・同じ軸範囲。
- やらないこと: アルファベット順（検索性が主目的でない限り）。small multiples でパネルごとに軸範囲を変える（比較の誤り。変えるなら明示）。

---

## 4. 注釈・タイトル・ラベル

### 4.1 結論を言うタイトル
- 原則: 説明・報告用のグラフは、タイトルで「何がわかるか」を言う（例: 「売上」ではなく「売上は 3 月から 2 か月連続で減少」）。軸・単位・期間はサブタイトルで。
- 根拠: Kong, Liu & Karahalios (CHI 2018) はタイトルの切り口（slant）が読み手の解釈に影響することを示した（その一方、偏ったタイトルでも多くの人は図を公平と感じ続けた）。Kim, Setlur & Agrawala (CHI 2021) は、キャプションと図が同じ目立つ特徴を強調すると読み手がそれを主な読み取りとして採用することを示した。Borkin et al. (2016, "Beyond Memorability") はタイトルが想起に寄与することを報告（要確認: 詳細）。
- やること: 説明用はタイトルで主張、探索・監視用（ダッシュボード）は中立的な指標名 + 期間 + 単位。主張とデータが一致しているか確認。
- やらないこと: データが支持しない結論をタイトルにする（タイトルは解釈を強く誘導するため、誤誘導の手段になりうる）。

### 4.2 凡例より直接ラベル
- 原則: 系列名は線・棒の近くに直接書く。凡例との往復（視線移動と記憶）を減らす。
- 根拠: ゲシュタルトの近接。Few、Datawrapper、FT Visual Vocabulary の実務指針。色だけに頼らない点で WCAG 1.4.1 にも効く。
- やること: 折れ線は右端に系列名、強調系列のみラベル、他はグレーで「その他」。
- やらないこと: 系列が多いのに凡例を下にまとめて置くだけ。

### 4.3 注釈を惜しまない
- 原則: 読み手に伝えたい点（急変の理由、目標線、イベント）は図の中に書く。
- 根拠: Stokes et al. "Striking a Balance" (IEEE TVCG, 2022): 注釈の多いグラフは読み手に好まれ、図だけ・文章だけの版が最も好まれなかった。統計的・関係的な内容の文は比較・統計に関する読み取りを増やした。著者らは「最大限のミニマリズム」より関連する文での注釈を推奨。
- やること: 目標線・前年線・閾値は線 + ラベルで。急変点に短い注記。
- やらないこと: 注釈でデータを隠す。全点にラベルを付けて図を埋める。

---

## 5. アクセシビリティ

### 5.1 代替テキストと長い説明
- 原則: チャートには「何の図か + 主な結論」を短い代替テキストで、詳細（軸・値・傾向）を長い説明かデータ表で提供する。
- 根拠: W3C WAI Images Tutorial "Complex Images": 短い説明で画像を特定し長い説明の場所を示す、長い説明はスケール・値・関係・傾向を含む。figure + figcaption、aria-describedby、近くのリンクで結びつける方法を挙げる。
- やること: alt 例「2024 年の月別売上の折れ線。3 月をピークに 5 月まで減少。詳細は下の表」。
- やらないこと: alt="chart" や空 alt（装飾ではないのに）。全データ点を alt に詰め込む。

### 5.2 データ表の併記
- 原則: 図の元データを表（または CSV ダウンロード）で提供する。
- 根拠: W3C の指針と各国政府ガイドで長い説明として表を推奨。Chartability（Elavsky, Bennett & Moritz, EuroVis 2022）はデータ表の提供を含む約 50 のヒューリスティックを POUR + CAF（Compromising, Assistive, Flexible）で整理している。
- やること: 「表で見る」切替、またはチャート下の折りたたみ表。表は見出しセルを正しくマークアップ。
- やらないこと: 画像だけで値に到達できない構成。

### 5.3 パターン・形・線種
- 原則: 色に加えて、塗りのパターン、マーカーの形、線種で区別できるようにする。
- 根拠: WCAG 1.4.1（色だけに頼らない）、1.4.11（3:1）。
- やること: 系列が 2〜4 程度なら線種/マーカー形を変える。印刷・モノクロでも判別できるか確認。
- やらないこと: パターンを多用して視覚ノイズにする（直接ラベルで済むならそちらを優先）。

### 5.4 キーボード操作とスクリーンリーダー
- 原則: インタラクティブなチャートの機能（ツールチップ、フィルタ、ドリルダウン）はキーボードでも使え、支援技術に名前・値・状態が伝わる。
- 根拠: WCAG 2.1.1 Keyboard、2.4.7 Focus Visible、4.1.2 Name, Role, Value、1.4.13 Content on Hover or Focus（ホバー/フォーカスで出る内容は「閉じられる・ポインタを載せられる・持続する」の 3 条件）、2.5.8 Target Size (Minimum)（WCAG 2.2、24×24 CSS px）。Chartability。
- やること: データ点に Tab/矢印キーで移動、フォーカス時にツールチップ、Esc で閉じる。SVG に role と aria-label。動くアニメは prefers-reduced-motion を尊重。
- やらないこと: ホバーでしか出ない情報（タッチ・キーボードで見られない）。小さすぎるクリック対象（細い線を直接クリックさせる等）。

---

## 6. 誤解を招く表現の典型

| 典型 | 何が起きるか | 対策 |
| --- | --- | --- |
| 3D（立体棒・3D 円） | 透視で手前が大きく見え、値の読み取りが歪む。体積は過小評価（1.9）。奥の要素が隠れる | 2D に。奥行きにデータがない限り 3D にしない |
| 切断軸（棒） | 差が誇張される（Correll 2020, Pandey 2015） | 棒は 0 起点。折れ線は範囲を明示 |
| 二重軸 | 軸範囲の任意性で相関・交点を演出できる | 2 枚並べる、指数化 |
| 面積の誤用 | 1 次元値を縦横両方に拡大して二乗で誇張（Lie Factor） | 面積を値に比例、または長さで |
| チェリーピッキング（期間・対象の選択） | 都合の良い期間だけ切り出すと傾向が逆転して見える | 期間の根拠を示す、長期の文脈を併記、ベースラインを明示 |
| 平均だけ表示 | 分布・ばらつき・外れ値・サンプル数が隠れる（Anscombe の四つ組、Datasaurus Dozen: 同じ要約統計で全く違う分布） | 分布（ドット/箱ひげ/バイオリン）、区間、n を併記 |
| 逆さ軸 | 上が小さい軸を正の値が下に伸びると誤読（Pandey 2015 の inverted axis） | 慣習的な向きを守る。逆にするなら明示 |
| 累積だけ表示 | 累積は常に増えるので減速が見えない | 期間ごとの値も併記 |
| 不揃いな時間間隔 | 等間隔に並べると傾きが歪む | 時間軸は実時間スケール |
| 率と実数の取り違え | 人口の多い地域が多く見えるだけ（コロプレスで実数） | 人口当たりに正規化 |

### 6.5 平均だけ・エラーバーの注意（補足）
- 原則: 不確かさとばらつきを見せる。ただしエラーバーは誤読されやすい。
- 根拠: 平均の棒にエラーバーを付けると、棒の内側に値がある方が確率が高いと誤読される「within-the-bar bias」（Newman & Scholl 2012）。Correll & Gleicher "Error Bars Considered Harmful" (IEEE TVCG, 2014) は区間の代替表現（グラデーション、バイオリン）を検討（要確認: 詳細結果）。
- やること: 平均はドット + 区間、または分布そのものを描く。区間が何（標準偏差・標準誤差・95%CI）かを明記。
- やらないこと: 何の区間か書かずにエラーバーを付ける。

---

## 出典

基礎・知覚
- Jacques Bertin, *Semiology of Graphics* (1967; 英訳 1983). 解説: Axis Maps "Cartography Guide: Visual Variables" https://www.axismaps.com/guide/visual-variables
- William S. Cleveland & Robert McGill, "Graphical Perception: Theory, Experimentation, and Application to the Development of Graphical Methods", JASA 79(387), 1984.
- Jeffrey Heer & Michael Bostock, "Crowdsourcing Graphical Perception: Using Mechanical Turk to Assess Visualization Design", CHI 2010. http://vis.stanford.edu/papers/crowdsourcing-graphical-perception
- Jock Mackinlay, "Automating the Design of Graphical Presentations of Relational Information", ACM TOG 5(2), 1986. https://doi.org/10.1145/22949.22950
- Tamara Munzner, *Visualization Analysis and Design*, CRC Press, 2014. https://www.cs.ubc.ca/~tmm/vadbook/
- Matthew Brehmer & Tamara Munzner, "A Multi-Level Typology of Abstract Visualization Tasks", IEEE TVCG 19(12), 2013. https://www.cs.ubc.ca/labs/imager/tr/2013/MultiLevelTaskTypology/
- Christopher G. Healey & James T. Enns, "Attention and Visual Memory in Visualization and Computer Graphics", IEEE TVCG 18(7), 2012. https://doi.org/10.1109/TVCG.2011.127
- Colin Ware, *Information Visualization: Perception for Design*, Morgan Kaufmann.
- Edward R. Tufte, *The Visual Display of Quantitative Information*, 1983 / *Beautiful Evidence*, 2006. https://www.edwardtufte.com/
- Scott Bateman et al., "Useful Junk? The Effects of Visual Embellishment on Comprehension and Memorability of Charts", CHI 2010. https://vis.csail.mit.edu/classes/6.859/readings/pdfs/Bateman-UsefulJunk.pdf
- Michelle Borkin et al., "What Makes a Visualization Memorable?", IEEE TVCG 19(12), 2013. http://vcg.seas.harvard.edu/publications/what-makes-a-visualization-memorable
- Steve Haroz, Robert Kosara & Steven Franconeri, "ISOTYPE Visualization: Working Memory, Performance, and Engagement with Pictographs", CHI 2015. https://doi.org/10.1145/2702123.2702275
- Ian Spence & Stephan Lewandowsky, "Displaying Proportions and Percentages", Applied Cognitive Psychology 5, 1991.
- Drew Skau & Robert Kosara, "Arcs, Angles, or Areas: Individual Data Encodings in Pie and Donut Charts", EuroVis 2016. https://eagereyes.org/publications/Skau-EuroVis-2016
- Robert Kosara & Drew Skau, "Judgment Error in Pie Chart Variations", EuroVis Short Papers 2016. https://eagereyes.org/publications/Kosara-EuroVis-2016
- Stephen Few, "Save the Pies for Dessert", Perceptual Edge, 2007. https://www.perceptualedge.com/articles/visual_business_intelligence/save_the_pies_for_dessert.pdf
- Stevens's power law（概説）: https://en.wikipedia.org/wiki/Stevens%27s_power_law
- Ben Shneiderman, "The Eyes Have It: A Task by Data Type Taxonomy for Information Visualizations", IEEE Symposium on Visual Languages, 1996. https://www.cs.umd.edu/~ben/papers/Shneiderman1996eyes.pdf

色
- David Borland & Russell M. Taylor II, "Rainbow Color Map (Still) Considered Harmful", IEEE CG&A 27(2), 2007. https://www.sci.utah.edu/~kpotter/Library/Papers/borland:2007:RCCH/index.html
- "Rainbow Colormaps Are Not All Bad", IEEE CG&A, 2023. https://doi.org/10.1109/MCG.2023.3246111
- Stéfan van der Walt & Nathaniel Smith, "A Better Default Colormap for Matplotlib", SciPy 2015. https://bids.github.io/colormap/
- Masataka Okabe & Kei Ito, "Color Universal Design". https://jfly.uni-koeln.de/color/
- Bang Wong, "Points of view: Color blindness", Nature Methods 8, 2011.
- Christopher G. Healey, "Choosing Effective Colours for Data Visualization", IEEE Visualization 1996.
- Cynthia Brewer, ColorBrewer. https://colorbrewer2.org/
- Datawrapper Academy, "What to consider when choosing colors for data visualization". https://academy.datawrapper.de/article/140-what-to-consider-when-choosing-colors-for-data-visualization
- W3C, Understanding SC 1.4.11 Non-text Contrast. https://www.w3.org/WAI/WCAG22/Understanding/non-text-contrast.html
- W3C, Understanding SC 1.4.1 Use of Color. https://www.w3.org/WAI/WCAG22/Understanding/use-of-color.html

軸・誤解を招く表現
- Michael Correll, Enrico Bertini & Steven Franconeri, "Truncating the Y-Axis: Threat or Menace?", CHI 2020. https://arxiv.org/abs/1907.02035
- Anshul Vikram Pandey et al., "How Deceptive are Deceptive Visualizations?: An Empirical Analysis of Common Distortion Techniques", CHI 2015. https://doi.org/10.1145/2702123.2702608
- Petra Isenberg et al., "A Study on Dual-Scale Data Charts", IEEE TVCG 17(12), 2011. https://doi.org/10.1109/TVCG.2011.160
- Datawrapper Blog, "Dual axis charts" / Datawrapper Academy, "Do bar/line charts need to start at zero?". https://www.datawrapper.de/blog/dualaxis , https://academy.datawrapper.de/
- Justin Matejka & George Fitzmaurice, "Same Stats, Different Graphs (Datasaurus Dozen)", CHI 2017. https://www.autodesk.com/research/publications/same-stats-different-graphs
- Michael Correll & Michael Gleicher, "Error Bars Considered Harmful", IEEE TVCG 20(12), 2014.
- George E. Newman & Brian J. Scholl, "Bar graphs depicting averages are perceptually misinterpreted: The within-the-bar bias", Psychonomic Bulletin & Review, 2012.
- Alessandro Romano et al., "The scale of COVID-19 graphs affects understanding, attitudes, and policy preferences", Health Economics, 2020（要確認）.
- William S. Cleveland, *Visualizing Data* (1993)（banking to 45°）.

注釈・タイトル
- Ha-Kyung Kong, Zhicheng Liu & Karrie Karahalios, "Frames and Slants in Titles of Visualizations on Controversial Topics", CHI 2018. https://doi.org/10.1145/3173574.3174012
- Dae Hyun Kim, Vidya Setlur & Maneesh Agrawala, "Towards Understanding How Readers Integrate Charts and Captions: A Case Study with Line Charts", CHI 2021. https://doi.org/10.1145/3411764.3445443
- Chase Stokes et al., "Striking a Balance: Reader Takeaways and Preferences when Integrating Text and Charts", IEEE TVCG, 2022. https://arxiv.org/abs/2208.01780
- Financial Times, Visual Vocabulary. https://github.com/Financial-Times/chart-doctor/tree/main/visual-vocabulary

アクセシビリティ
- W3C WAI, Images Tutorial: Complex Images. https://www.w3.org/WAI/tutorials/images/complex/
- W3C, WCAG 2.2（1.4.1, 1.4.3, 1.4.11, 1.4.13, 2.1.1, 2.2.2, 2.4.7, 2.5.8, 4.1.2）. https://www.w3.org/TR/WCAG22/
- Frank Elavsky, Cynthia Bennett & Dominik Moritz, "How accessible is my visualization? Evaluating visualization accessibility with Chartability", EuroVis 2022. https://chartability.fizz.studio/ , https://www.domoritz.de/papers/2022-Chartability.pdf

UI / ダッシュボード / インタラクション
- Stephen Few, *Information Dashboard Design*, O'Reilly 2006（2nd ed. 2013）/ "Common Pitfalls in Dashboard Design", 2006. https://www.perceptualedge.com/articles/Whitepapers/Common_Pitfalls.pdf
- Stephen Few, "Bullet Graph Design Specification", 2006/2013. https://www.perceptualedge.com/articles/misc/Bullet_Graph_Design_Spec.pdf
- Steve Wexler, Jeffrey Shaffer & Andy Cotgreave, *The Big Book of Dashboards*, Wiley 2017.
- Nielsen Norman Group, "F-Shaped Pattern of Reading on the Web: Misunderstood, But Still Relevant". https://www.nngroup.com/articles/f-shape-pattern-reading-web-content/
- Nielsen Norman Group, "Skeleton Screens 101" / "Progress Indicators Make a Slow System Less Insufferable". https://www.nngroup.com/articles/skeleton-screens/ , https://www.nngroup.com/articles/progress-indicators/
- Richard A. Becker & William S. Cleveland, "Brushing Scatterplots", Technometrics 29(2), 1987.
- George W. Furnas, "Generalized Fisheye Views", CHI 1986.
- Hyeok Kim, Dominik Moritz & Jessica Hullman, "Design Patterns and Trade-Offs in Responsive Visualization for Communication", EuroVis 2021. https://arxiv.org/abs/2104.07724
- ダッシュボード種別（operational / analytical / strategic / tactical）の実務解説例: Klipfolio https://www.klipfolio.com/blog/starter-guide-to-dashboards （分類の初出は要確認）
