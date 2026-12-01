# 関係・相関・多変量・集合・テキスト

2 つ以上の変数の関係、たくさんの変数をまとめて見る方法、集合の重なり、テキストの要約を扱う。

前提として押さえておく研究知見:

- **知覚の精度には順位がある**: 共通の軸上の位置 > 揃っていない軸上の位置 > 長さ・方向・角度 > 面積 > 体積・曲率 > 濃淡・彩度（Cleveland & McGill 1984）。Heer & Bostock 2010 のクラウドソーシング追試でも、順位はおおむね再現された。ただし著者ら自身が書いているとおり、この順位だけでグラフの作り方が決まるわけではない。
- **要約統計量だけでは関係はわからない**: Anscombe の四つ組（1973）と Datasaurus Dozen（Matejka & Fitzmaurice 2017）は、平均・標準偏差・相関係数が同じでも散布図の形がまったく違うデータを示した。相関係数を出すなら、元の点も見せる。
- **相関は因果ではない**: 関係を示すグラフは、注記がないと因果関係として読まれやすい（FT Visual Vocabulary の Correlation カテゴリの説明）。
- **相関の読み取りには散布図が強い**: Harrison et al. 2014 は 9 種類の可視化で相関の判断精度を比べ、精度が Weber の法則に従うことと、手法の順位が相関の強さや正負で入れ替わることを示した。再分析した Kay & Heer 2016（"Beyond Weber's Law"）は、散布図が正負どちらの相関でも精度が高く、人によるばらつきも小さいと報告している。

---

## このカテゴリで手法を選ぶ判断表

| 問い / 条件 | 推奨手法 |
| --- | --- |
| 2 つの量的変数に関係はあるか、どんな形か（数百点まで） | 散布図 |
| 2 つの量的変数の関係が時間とともにどう動いたか | 接続散布図（読み慣れていない読者が相手なら 2 本の折れ線か small multiples） |
| 上に加えて 3 つ目の量的変数も大まかに見せたい | バブルチャート（3 つ目を正確に読ませたいなら色か facet、または SPLOM） |
| 点が数千〜数百万あって重なっている | ヘックスビン / 2D ヒストグラム、または 2D 密度・等高線 |
| 分布の形（山がいくつあるか）を滑らかに見せたい | 2D 密度・等高線 |
| 全体の傾向線も添えたい | 散布図 + 回帰線（直線）または LOESS（曲線）。点がばらばらなら線を引かない |
| 3〜8 個くらいの量的変数を、どの組の関係も一度に見たい | 散布図行列（SPLOM） |
| 変数が 10 個以上あり、どこに強い相関があるか知りたい | 相関行列ヒートマップ（コレログラム）。並べ替えを入れる。気になる組は散布図で確かめる |
| 多数の量的変数を持つ個体を比べたい、外れた個体を探したい | 平行座標（操作できる場面向け） |
| 少数の個体それぞれの「プロファイル」を形で見比べたい | スター／レーダーグリフの small multiples（値を読ませたいなら棒の facet） |
| 高次元データのまとまり（クラスタ）を俯瞰したい | 次元削減の散布図（PCA → まず。非線形の構造を探すなら t-SNE / UMAP） |
| 行も列も多い数値行列で、似た行・似た列のまとまりを見たい | クラスタヒートマップ |
| 2〜3 個のカテゴリ変数の組み合わせの割合・独立性 | モザイク図、または XY ヒートマップ |
| 2〜3 個の集合の重なり | ベン図 / オイラー図（数値を書き込む） |
| 4 個以上の集合の重なり、どの組み合わせが大きいか | UpSet プロット |
| 文章でよく出る語を正確に比べたい | 単語頻度の棒グラフ（ワードクラウドは雰囲気づくり向け） |
| 個々の値を正確に引きたい、かつ傾向も見せたい | 表 + セル内ヒートマップ / テーブル内バー |
| グループ（地域・カテゴリ）ごとに同じ関係を比べたい、線や点が重なりすぎる | small multiples / facet |

---

### 散布図（Scatter plot）
- 答える問い: X が大きいと Y も大きい（小さい）か。関係は直線的か曲線的か。外れ値やまとまりはあるか。
- 向くデータ: 量的変数 2 つ。数十〜数千点（それ以上は重なり対策が要る）。色や形で 1 つのカテゴリ変数（目安 5 グループ程度まで）を足せる。
- 達成できること: 相関の向き・強さ・形・外れ値・クラスタを一度に見せる。グループで色分けすれば、傾向がグループ内でも成り立つか確かめられる（Wilke）。
- メリット: 両方の値が「共通の軸上の位置」で表されるので、知覚精度が最も高い。相関の判断精度も他の手法より高い（Li et al. 2010、Kay & Heer 2016）。
- デメリット・限界: 点が多いと重なって密度がわからなくなる。一般読者には慣れていない人もいるので、読み方の注記が要ることがある（Datawrapper Academy）。3 変数以上は苦手。
- 注意点（よくある誤用と対策）:
  - 重なり → 点を小さく・半透明にする、ジッター（片方の軸が離散的なとき）、ヘックスビン・等高線に切り替える（data-to-viz の overplotting、Wilke）。ジッターをかけすぎると、実在しない位置に点が動く。
  - 相関があっても因果とは書かない。第三の変数（交絡）を疑う。
  - 軸が 0 から始まる必要はないが、0 を含めないなら読者が誤解しないかを確かめる。値が何桁にも広がるなら対数軸にする（ただし一般読者には読みにくい）。
  - 2 つの指標を「対応するペア」で比べるとき（前後比較など）は、x = y の対角線を引くと上下のずれが読める（Wilke）。
  - 注目する点だけに名前を付け、全点にラベルを付けない。
- バリエーション: 周辺分布付き散布図（軸の外にヒストグラムや箱ひげ図。片方ずつの分布も見たいとき）、強調散布図（注目グループだけ色、他は灰色）、ジッター付きストリップ（片方がカテゴリ）、対数散布図。
- 代わりに使うもの: 点が数千を超えて重なる → ヘックスビン / 2D 密度。時系列の 2 変数 → 接続散布図か 2 本の折れ線。変数が 3〜8 → SPLOM。相関係数の一覧が欲しい → 相関行列ヒートマップ。

### 接続散布図（Connected scatterplot）
- 答える問い: 2 つの変数の関係は時間とともにどう動いたか（例: 失業率と求人率、インフレと失業）。
- 向くデータ: 同じ時点で測った量的変数 2 つの時系列。数点〜数十点。
- 達成できること: 2 つの量が「同時にどう動いたか」を 1 本の軌跡で見せる。ループ（循環）や、片方だけが動いた時期（水平・垂直の線分）が見える。
- メリット: 物語性があり読者を引き込みやすい。Haroz, Kosara & Franconeri 2016 では、単純なものなら説明が少なくても理解でき、読者は従来のグラフよりこちらを見ようとする傾向があった。
- デメリット・限界: 同じ研究で、折れ線グラフより時間の順序や向きを取り違えやすく、相関を報告しにくいことがわかっている。点が多く線が交差すると読めない。
- 注意点（よくある誤用と対策）: 時間の向きを矢印・年ラベルで強く示す（読者は左から右へ時間が流れると思い込みやすい）。線を点より薄くし、時期ごとに色を変える（Datawrapper ブログ）。注釈を付けて読み方を案内する。
- バリエーション: 年ラベル付きの軌跡、時期で色分け、アニメーション（Gapminder 型。比較より動きの印象向け）。
- 代わりに使うもの: 正確な値の推移を読ませたい → 2 本の折れ線（2 軸は避け、small multiples か指数化）。関係の時間変化が物語の中心でないなら折れ線のほうが速く読める。

### バブルチャート（Bubble chart）
- 答える問い: 散布図の問いに加えて、どの点が「大きい」か（人口、売上など 3 つ目の量）。
- 向くデータ: 量的変数 3 つ（X・Y・大きさ）。点は数十程度まで。色でカテゴリをもう 1 つ。
- 達成できること: 3 つの量を 1 枚で見せる。大きいものに目を引かせる。
- メリット: 見た目の印象が強く、プレゼンや記事で注目を集めやすい。FT Visual Vocabulary でも相関カテゴリの定番。
- デメリット・限界: 面積は位置や長さより正確に判断しにくい（Cleveland & McGill 1984）。大きさの変数は X・Y より読みにくく、関係の強さも判断しにくくなる（Wilke）。大きな円が小さな円を隠す。
- 注意点（よくある誤用と対策）:
  - **半径ではなく面積を値に比例させる**（data-to-viz）。半径に比例させると、値 2 倍で面積 4 倍に見えてしまう。
  - 大きさの凡例（基準の円）を必ず付ける。
  - 大きい円を後ろ、小さい円を前に描く。半透明と輪郭線で重なりを見せる。
  - 主張したい関係を X・Y に置く。大きさに割り当てた変数は「おおまかな順位」しか伝わらない前提で設計する。
- バリエーション: アニメーションバブル（Gapminder。時間変化）、ラベル付きバブル、パックドサークル（位置に意味がない別物なので混同しない）。
- 代わりに使うもの: 3 つ目の変数を正確に比べたい → その変数で facet する、または SPLOM。大きさが主役なら棒グラフを並べる。

### ヘックスビン / 2D ヒストグラム（Hexbin plot / 2D histogram）
- 答える問い: 点が多すぎて重なっているとき、どこに点が集中しているか。
- 向くデータ: 量的変数 2 つ。数千〜数百万点。
- 達成できること: 平面を六角形（または正方形）のマスに区切り、各マスの点数を色の濃さで示す。重なりで隠れていた密度の差が見える。
- メリット: 大量データでも描画が軽い。六角形は同じ面積の正方形より中心から各点までの平均距離が短く、データをやや忠実に表す（Carr et al. 1987、Wilke）。
- デメリット・限界: 個々の点（特に外れ値）が見えなくなる。濃さ（彩度・明度）は知覚精度が低く、量の正確な比較には向かない。マスの大きさで印象が変わる。
- 注意点（よくある誤用と対策）: マスの大きさを複数試す。件数の分布が偏っているなら色スケールを対数にする（そのことを凡例に書く）。虹色のカラーマップは明るさが単調に変わらず、存在しない境界が見えるので避ける（Borland & Taylor 2007）。点数 0 のマスは塗らないで区別する。
- バリエーション: 正方形の 2D ヒストグラム（実装が簡単）、ヘックスビン地図（地理データ）、マス内のカテゴリ比率を示す hextri。
- 代わりに使うもの: 点が数百程度 → 半透明の散布図で十分。密度が滑らかに変わる・形を強調したい → 2D 密度・等高線。外れ値が主役 → 散布図（外れ値だけ点で重ねる）。

### 2D 密度・等高線（2D density / contour plot）
- 答える問い: 点がどの領域に集まっているか、山（モード）はいくつあるか。
- 向くデータ: 量的変数 2 つ。数百〜数百万点。
- 達成できること: カーネル密度推定で点の密度を推定し、同じ密度の線（等高線）や塗り分けで示す。
- メリット: 密度がなだらかに変わるデータで形がわかりやすい（Wilke）。散布図に重ねても点を隠しにくい。
- デメリット・限界: 推定結果なので、バンド幅（平滑化の強さ）で山の数や形が変わる。データがない場所まで滑らかに塗られ、実在しない構造に見えることがある。一般読者には読みにくい。
- 注意点（よくある誤用と対策）: バンド幅を変えても構造が残るか確かめる。点数が少ない（数十点程度）なら推定は不安定なので、点をそのまま見せる。グループごとに色を変えた等高線を重ねられるのは、2〜3 グループがはっきり分かれているときだけ。それ以上は facet にする（Wilke）。
- バリエーション: 塗りつぶし等高線、散布図 + 等高線の重ね描き、3D 密度曲面（目を引くが読みにくい）、ridgeline（1 変数の密度を並べる、別カテゴリ）。
- 代わりに使うもの: 外れ値やマスの件数を正確に見せたい → ヘックスビン。点が少ない → 散布図。

### 回帰線 / LOESS の重ね方（Trend line: linear regression / LOESS）
- 答える問い: ばらつきの中にある全体の傾向はどんな形か。
- 向くデータ: 散布図に重ねる。量的変数 2 つ。点が十分にあること（目安は文脈による。少数点での曲線当てはめは避ける）。
- 達成できること: 目で追いにくい傾向を線で示す。LOESS（局所重み付き回帰。Cleveland 1979）は直線を仮定せず、曲がった関係も示せる。
- メリット: 読者の視線を傾向に向けられる。直線と LOESS を比べると、直線で要約してよいか確かめられる。
- デメリット・限界: 線があると、読者は点のばらつきより線を信じやすい。外れ値に引っ張られる。Correll & Heer 2017 は、人は目で見て傾向をかなり正確に推定できるが、外れ値などのデータの特徴や見た目の設計で、最小二乗回帰からずれることがあると報告している。
- 注意点（よくある誤用と対策）:
  - **点がばらばらなら線を引かない**（Datawrapper Academy）。弱い相関に線を引くと、関係が強く見える。
  - 信頼区間（帯）を付けて不確かさを示す。データ範囲の外まで線を延ばさない。
  - LOESS は平滑化の幅（span）で形が変わる。端の点が少ない部分のうねりは信用しない。
  - 対数軸なら対数の当てはめを使う。グループ別の線は 3〜4 本までにし、それ以上は facet。
  - 単純な相関の線を引いても、因果関係を示したことにはならない。
- バリエーション: 線形回帰 + 信頼区間、LOESS / GAM 平滑、グループ別回帰線、x = y の参照線（ペア比較）、分位点回帰。
- 代わりに使うもの: 傾向でなく分布の形が知りたい → 2D 密度。関係がない・弱いことが結論 → 線を引かず散布図だけ。

### 散布図行列（Scatterplot matrix, SPLOM）
- 答える問い: 複数の量的変数のうち、どの組に関係があるか。外れ値はどの変数で外れているか。
- 向くデータ: 量的変数 3〜8 個程度（それ以上はマスが小さすぎる）。点は数百〜数千（大量ならマスごとにビン化。Carr et al. 1987 のヘックスビンは元々 SPLOM の大量データ対策として提案された）。
- 達成できること: すべての変数の組の散布図を格子に並べ、相関の有無・形・外れ値を一覧する。対角に各変数の分布を置ける。
- メリット: 相関係数だけでなく生の点が見えるので、非線形や外れ値に気づける（Wilke は相関行列より生データを見せるほうがよいと述べる）。ブラッシング（ある図で選んだ点を全図で強調）と組み合わせると強力。
- デメリット・限界: 変数が増えると組の数が二次的に増えて (n(n−1)/2) 小さくなる。3 変数以上の同時の関係（交互作用）は見えにくい。一般向け発表には情報が多すぎる。
- 注意点（よくある誤用と対策）: 上三角と下三角は同じ情報なので、片側を相関係数や密度に使う。変数を似たもの同士が隣になるよう並べ替える。各マスの軸目盛りを揃える。
- バリエーション: 一般化ペアプロット（カテゴリ変数には箱ひげ図やモザイクを入れる）、対角にヒストグラム・密度、上三角に相関係数、インタラクティブ SPLOM（ブラッシング）。
- 代わりに使うもの: 変数が 10 個以上 → 相関行列ヒートマップで当たりを付けてから個別の散布図。個体ごとのプロファイル → 平行座標。

### 相関行列ヒートマップ / コレログラム（Correlation matrix heatmap / Corrgram）
- 答える問い: どの変数の組に強い正・負の相関があるか。似た変数のまとまりはあるか。
- 向くデータ: 量的変数が 4 個以上、数十個まで（Wilke は 3〜4 個を超えて SPLOM が扱いにくくなったときに勧める）。
- 達成できること: 相関係数の行列をマスの色（正負で色相を変える発散型カラースケール）や円・楕円で示す。変数を並べ替えると相関の強いまとまりがブロックとして浮かび上がる（Friendly 2002）。
- メリット: 多数の変数を一覧できる。省スペース。
- デメリット・限界: 生データを隠した派生値なので、非線形の関係・外れ値に引っ張られた相関・まとまりの違い（Anscombe の四つ組）を見落とす。色の濃さで値を正確に比べるのは難しい。
- 注意点（よくある誤用と対策）:
  - 0 を中心にした発散型カラースケールを使い、−1 と +1 を両端に固定する。虹色は避ける。
  - 変数の並び順をアルファベット順にしない。クラスタリングや主成分で並べ替える（Friendly 2002、R の corrplot）。
  - 円の大きさを相関の絶対値に比例させると弱い相関が目立たなくなる（Wilke）。
  - 対角（常に 1）と片側の三角は冗長なので省いてよい。数値を書き込むと正確に読める。
  - 気になる組は必ず散布図で確かめる。多数の組で検定すると偶然の「有意」が混ざる。
- バリエーション: 楕円・円・パイで相関を示すコレログラム、上三角に数値・下三角に色、偏相関行列、相関係数 + 有意でないマスを空白にする版。
- 代わりに使うもの: 変数が少ない（〜8） → SPLOM。行・列が個体×変数の生データ → クラスタヒートマップ。

### 平行座標（Parallel coordinates plot）
- 答える問い: 多数の量的変数を持つ個体はどんなプロファイルか。似た個体のまとまり、外れた個体、変数間のトレードオフはあるか。
- 向くデータ: 量的変数 4〜十数個。個体は数十〜数千（多いと線が塗りつぶされる）。単位が違う変数も並べられる。
- 達成できること: 変数ごとに縦軸を並べ、個体を軸をつなぐ折れ線として描く（Inselberg 1985 が体系化）。隣り合う軸間で線がほぼ平行なら正の関係、X 字に交差すれば負の関係を示す。
- メリット: 次元数が多くても 2D に収まる。ブラッシング（ある軸の範囲で絞り込む）と組み合わせた探索に強い。
- デメリット・限界: **相関の判断は散布図より劣る**。Li, Martens & van Wijk 2010 では、散布図は平行座標のおよそ 2 倍の相関レベルを区別でき、平行座標では負の相関を過大に報告する偏りがあった。各軸は隣の 2 軸としか比べられない。線が多いと「スパゲッティ」になる。
- 注意点（よくある誤用と対策）: 軸の順序で見えるものが変わる。交差が減るよう並べ替えるか、並べ替えられる UI にする。各軸の尺度（最小–最大正規化、標準化）を明示する。注目する個体・グループだけ色を付け、他は灰色にする（data-to-viz）。静的な一般向け資料には向かない。
- バリエーション: 平行座標 + ブラッシング、軸の向きを反転、曲線（バンドル）化、カテゴリ軸を持つ parallel sets（別手法）、スロープグラフ（2 軸だけの特殊形。前後比較向け）。
- 代わりに使うもの: 2 変数の相関 → 散布図。変数が少数 → SPLOM。少数の個体のプロファイル比較 → 棒グラフの facet かスター。

### スター / レーダーグリフ（Star glyph / Radar chart / Spider chart）
- 答える問い: 個体ごとのプロファイル（各変数の値の組み合わせ）はどんな形で、どの個体同士が似ているか。
- 向くデータ: 共通の尺度にそろえた量的変数 3〜10 個程度。1 枚に重ねる系列は 2〜3 まで。グリフとして並べるなら個体は数十まで。
- 達成できること: 各変数を放射状の軸に取り、値を結んだ多角形の「形」で個体の特徴を一目で示す。
- メリット: 形がゲシュタルトとして記憶に残り、似た形の個体を見つけやすい。スポーツ選手の能力値など一般向け表現で定着している。
- デメリット・限界:
  - 値の比較は放射状の軸（揃っていない軸上の位置）で行うので、棒グラフより読みにくい。始点・終点がなく順位がわかりにくい（data-to-viz）。
  - **軸の並び順で形が変わる**。同じデータでも並べ替えると別の印象になる。
  - 面積は値の 2 乗に比例して増えるので、差が誇張される（全項目 2 倍で面積は 4 倍）。
  - Fuchs et al. 2017 のグリフ実験研究のレビューでは、研究によって成績の順位が異なり、一般的な優劣は言いにくいとされる（要確認: 個別の比較結果はタスク依存）。
- 注意点（よくある誤用と対策）: 系列を重ねすぎない（2〜3 本まで。それ以上は small multiples）。全軸を同じ尺度・同じ向き（外側が良い等）にそろえる。単位が違うなら軸ごとに目盛りを示す。意味のある順序で軸を並べる。
- バリエーション: 塗りなしのスター、small multiples としてのスターグリフ、円形バー（radial bar）、Nightingale 風の扇形グリフ。
- 代わりに使うもの: 値を正確に比べたい → 棒グラフ・ロリポップ（系列が多ければ facet）。個体が多い・尺度が違う → 平行座標（data-to-viz）。

### チャーノフの顔（Chernoff faces）※原則として使わない
- 答える問い: 多変量の個体を「顔」の表情で区別できるか（Chernoff 1973 の提案）。
- 向くデータ: 量的変数を十数個まで、目・口・眉などの特徴に割り当てる。個体は数十。
- 達成できること: 多変量データを人間の顔認識に頼って一覧する、という発想の実験的手法。
- メリット: 目を引く。教材として「グリフ設計の失敗例」を示すのに使える。
- デメリット・限界:
  - 顔の特徴ごとに目立ちやすさが違い、どの変数をどの特徴に割り当てるかで結果が大きく変わる。
  - Morris, Ebert & Rheingans 2000 の実験では、顔の特徴の知覚は前注意的（一瞬でわかる）ではなく、1 つずつ見比べる逐次的な処理だった。
  - 二値データでの比較実験では、チャーノフの顔もスターグリフも、遅く不正確で確信度の低い回答につながった（Lee et al. 2003, 要確認: 一次資料未読）。
  - 表情が「怒っている」「悲しい」と感情的に読まれ、データにない意味を帯びる。
- 注意点（よくある誤用と対策）: 実務の分析・報告では使わない。どうしても使うなら、最重要の変数を目立つ特徴（研究では目の大きさや眉の傾きが比較的正確との報告がある。要確認）に割り当て、凡例を付ける。
- バリエーション: 簡略化した顔、アイコンの表情（単一指標の満足度表示などは別物）。
- 代わりに使うもの: 平行座標、スターグリフの small multiples、ヒートマップ（個体×変数）、次元削減の散布図。

### 次元削減の散布図（PCA / t-SNE / UMAP embedding plot）
- 答える問い: 高次元のデータに、まとまり（クラスタ）や連続的な構造はあるか。ラベル（既知のグループ）はどのくらい分かれるか。
- 向くデータ: 量的変数が数十〜数千個ある個体。数百〜数百万点（t-SNE は大規模だと遅い）。
- 達成できること: 多数の変数を 2 次元に写して、似た個体を近くに置いた散布図として俯瞰する。
- メリット:
  - **PCA**: 線形で決定的（毎回同じ結果）。軸（主成分）が元の変数の重み付き和として解釈でき、説明分散の割合で情報の残り具合がわかる。変数の矢印も描けばバイプロットになる（Wilke は成分の構成と個体の投影の両方を見せることを勧める）。
  - **t-SNE / UMAP**: 非線形の局所的な近さをよく保ち、PCA では重なるクラスタが分かれて見える。
- デメリット・限界（読み方の注意）:
  - **t-SNE**（Wattenberg, Viégas & Johnson 2016）: パラメータ perplexity で見た目が大きく変わる（目安 5〜50、点数より小さく）。安定するまで反復する。**クラスタの大きさに意味はない**（密なクラスタは広げられ、疎なクラスタは縮められる）。**クラスタ間の距離も意味がない場合がある**。perplexity が低いと**ただのノイズでもクラスタに見える**。形（トポロジー）を読むには複数の設定・乱数で比べる必要がある。
  - **UMAP**（umap-learn ドキュメント）: n_neighbors が小さいと局所構造に寄り、ノイズ由来の細かいクラスタや分断が出る。大きいと大域構造寄りになり細部が消える。min_dist はクラスタの詰まり具合（見た目の密度）を変える。t-SNE と同様に**密度は完全には保存されない**。クラスタに偽の裂け目ができることもある。大域構造をどこまで保つかは研究者の間でも評価が分かれる。
  - 軸（t-SNE / UMAP の X・Y）には単位も意味もない。
- 注意点（よくある誤用と対策）: 結論でなく仮説の出発点として扱う。パラメータと乱数シードを変えて、構造が残るか確かめる（小さな倍数で並べる）。クラスタは元の高次元空間で検証する。軸目盛りを消して「距離に意味はない」と注記する。まず PCA を見る。
- バリエーション: PCA バイプロット、MDS（距離の保存を重視）、t-SNE、UMAP、TriMap / PaCMAP（大域構造の保存を狙う後発手法）、パラメータ違いの small multiples。
- 代わりに使うもの: 変数が 10 個前後で解釈を重視 → SPLOM・平行座標・相関行列。個体×変数の値そのものを見せたい → クラスタヒートマップ。

### クラスタヒートマップ（Clustered heatmap）
- 答える問い: 行列データの中で、似た振る舞いをする行（個体）と列（変数）のまとまりはどこか。
- 向くデータ: 量的な行列（例: 遺伝子 × サンプル、ユーザー × 機能利用）。行・列ともに数十〜数千。
- 達成できること: 行と列をそれぞれ階層クラスタリングで並べ替え、値を色で塗り、樹形図（デンドログラム）を添える。似た値のブロックが浮かび上がる。19 世紀の陰影付き表に起源があり、Wilkinson が 1980〜90 年代に現在の形にまとめ、Eisen et al. 1998 以降に遺伝子発現解析で標準になった（Wilkinson & Friendly 2009）。
- メリット: 大きな行列全体を 1 枚で俯瞰でき、まとまりと例外が同時に見える。
- デメリット・限界:
  - 色の濃さで値を正確に比べるのは難しい。
  - 結果は距離の定義・連結法・正規化で大きく変わる。
  - 樹形図は構造を変えずに 2^(n−1) 通りに左右を入れ替えられるので、**隣に並んだ = 似ている、とは限らない**（Bar-Joseph et al. 2001 は隣同士の類似度を最大化する最適葉順序を提案）。
- 注意点（よくある誤用と対策）: 変数の単位が違うなら行や列ごとに標準化し（z スコア等）、そのことを凡例に書く。正負がある値は 0 を中心にした発散型、量だけなら順序型のカラースケール。虹色は明るさが単調でなく偽の境界を作るので避ける（Borland & Taylor 2007）。クラスタは実データで検証する。
- バリエーション: 行・列の注釈バー（グループの色帯）付き、最適葉順序、行だけクラスタリング、XY ヒートマップ（並べ替えなし、カテゴリ×カテゴリ）。
- 代わりに使うもの: 変数間の相関だけ知りたい → 相関行列ヒートマップ。行が少なく値を読ませたい → ヒートマップ付き表。個体の配置を俯瞰 → 次元削減の散布図。

### モザイク図 / XY ヒートマップ（Mosaic plot / XY heatmap）
- 答える問い: 2〜3 個のカテゴリ変数の組み合わせはどのくらいの割合か。変数同士は独立か、偏りがあるか（例: 客室クラス × 性別 × 生存）。
- 向くデータ: カテゴリ変数 2〜3 個とその件数（クロス集計表）。各変数のカテゴリ数は数個まで。
- 達成できること: モザイク図は面積を件数に比例させたタイルで構成比と組み合わせを示す（Hartigan & Kleiner 1981、Friendly 1994）。独立なら区切り線が揃い、ずれが関係を示す。XY ヒートマップはカテゴリ × カテゴリのマスを色で塗る。
- メリット: クロス集計の構成比と周辺分布を同時に見せる。残差で色付けすると、独立からのずれ（どの組み合わせが多すぎ・少なすぎか）が見える。
- デメリット・限界: 面積で値を表すので正確な比較が難しく、件数そのものは読みにくい。変数の順序で見た目が変わり、変数が多いと混乱する。信頼区間を示せない（Wikipedia "Mosaic plot"）。XY ヒートマップは細かい量の差を示すのが苦手（FT Visual Vocabulary）。
- 注意点（よくある誤用と対策）: 主張に合わせて分割の順序を決める（最初に分けた変数が比較の基準になる）。タイル内に割合や件数を書き込む。Marimekko（横幅も値）の市場シェア図はビジネスでよく使われるが、幅と高さの両方を読ませるので要点を注記する。
- バリエーション: スパインプロット（1 変数版）、Marimekko / Mekko チャート、残差で塗る拡張モザイク図、ダブルデッカープロット、XY ヒートマップ。
- 代わりに使うもの: 1 つの変数の構成比を比べたい → 100% 積み上げ棒、または比率の dot plot。正確な件数 → 表。

### ベン図 / オイラー図（Venn diagram / Euler diagram）
- 答える問い: 2〜3 個の集合はどれくらい重なっているか。共通部分と固有部分はどれか。
- 向くデータ: 集合 2〜3 個とその要素数（共通部分の件数）。
- 達成できること: 集合を閉曲線で描き、重なりで共通部分を示す。ベン図はすべての組み合わせ領域を描き（空でも描く）、オイラー図は実在する関係だけを描く。面積を件数に比例させた area-proportional 版もある。
- メリット: 2〜3 集合なら直感的で誰でも読める。概念図（包含関係の説明）としても使える。
- デメリット・限界:
  - 4 集合以上は非常に読みにくく、避けるべき（data-to-viz）。円では 4 集合のすべての組み合わせ（16 領域）を描けない（ベン自身は楕円で 4 集合を描いた）。
  - 3 集合でも、円で正確に面積比例させられないことが多い。Micallef & Rodgers 2014 の eulerAPE は楕円を使って 3 集合の面積比例図を描く。
  - 面積で量を比べるのは不正確。
- 注意点（よくある誤用と対策）: 各領域に件数を書き込む（data-to-viz）。面積比例でない図なら、大きさに意味がないことを明記する（大きさが重要度に見えてしまう）。概念図として使うときは量的な図と混同させない。
- バリエーション: 面積比例オイラー図（eulerr、eulerAPE）、ベン図（全領域を描く）、概念説明のための包含図。
- 代わりに使うもの: 4 集合以上、または組み合わせの大小を比べたい → UpSet プロット。集合が 2 つで重なりの割合だけ → 積み上げ棒や数値。

### UpSet プロット（UpSet plot）
- 答える問い: 多数の集合のうち、どの組み合わせ（共通部分）に要素が多いか。
- 向くデータ: 集合 4 個以上（数十まで）、各要素がどの集合に属するかのデータ。組み合わせは最大 2^k 通りなので、表示は上位の組み合わせに絞る。
- 達成できること: 行に集合、列に組み合わせを取った点の行列（どの集合が含まれるかを塗りつぶした点と線で示す）と、組み合わせごとの件数の棒グラフを並べる（Lex et al. 2014）。
- メリット: 共通部分の大きさを「共通の軸上の長さ」で比べられるので、面積で比べるベン図より正確。件数順に並べ替えれば最大の重なりが一目でわかる。集合が増えても破綻しない。
- デメリット・限界: 初見の読者には読み方の説明が要る。「A と B の両方を含むすべて」（包含的な集計）と「A と B だけ」（排他的な集計）の区別が混乱を招きやすい。全体が一体の形として記憶に残りにくい。
- 注意点（よくある誤用と対策）: 排他的な数か包含的な数かを明記する。件数順・集合の数順など、問いに合った並べ方を選ぶ。件数の少ない組み合わせは省き、その件数を注記する。集合ごとの大きさの棒も添える。
- バリエーション: UpSetR（R）、UpSetPlot（Python）、要素の属性分布（箱ひげ図など）を組み合わせごとに付けた版、横向き UpSet。
- 代わりに使うもの: 集合が 2〜3 個で一般向け → ベン図 / オイラー図（件数入り）。

### ワードクラウド（Word cloud / Tag cloud）※正確な比較には使わない
- 答える問い: テキストの中でどの語が目立つか（おおまかな雰囲気）。
- 向くデータ: 語とその頻度（または重要度）。数十〜100 語程度。
- 達成できること: 語の文字の大きさで頻度を示し、印象的に並べる。
- メリット: 一般の人にも知られていて、見た瞬間に「主な語」の雰囲気が伝わる。Felix, Franconeri & Bertini 2018 では、特定の語を探すタスクでは文字の大きさや色の濃さによる表現のほうが速かった。Alexander et al. 2018 は、差が大きければ人はワードクラウドをそれなりに読めると報告している。
- デメリット・限界:
  - 量の比較は不正確。Felix et al. では、2 語の大きさを比べるタスクで、棒や円の表現より誤りが多かった。
  - **語の長さ（文字数・幅）が大きさの判断を歪める**。長い語は同じ文字サイズでも大きく見える（Alexander et al. 2018 "Perceptual Biases in Font Size as a Data Encoding"）。
  - 単語の数え上げにすぎず、文脈・否定・同義語・概念をとらえない（Harris 2011 "Word clouds considered harmful"）。並びの位置に意味がない。
- 注意点（よくある誤用と対策）: 分析の結論を語らせない。ストップワード・表記ゆれを処理する。日本語は分かち書き（形態素解析）の質が結果を左右する。装飾目的と割り切るか、数値を添える。
- バリエーション: 意味でグループ化したクラウド（EdWordle 等）、2 つの文書を比べる比較クラウド、色でカテゴリを示すクラウド。
- 代わりに使うもの:
  - 頻度を比べたい → 単語頻度の棒グラフ・ロリポップ（data-to-viz）。
  - 語がどんな文脈で使われるか → ワードツリー（Wattenberg & Viégas 2008）、KWIC（Key Word In Context）一覧。
  - 文書群の主題 → トピックモデルの結果を棒や表で、語より句・テーマ単位で集計する（Harris 2011）。
  - 2 つの文書・時期の比較 → 語ごとの頻度差の散布図や dot plot。

### 表を可視化として使う（Table as visualization: heatmap table / in-cell bars）
- 答える問い: 個々の正確な値は何か、かつどれが大きい・小さいか、どこに傾向があるか。
- 向くデータ: 行（項目）× 列（指標・期間）の数値。数行〜数十行。
- 達成できること: 正確な値の参照（表の強み）と、パターンの把握（グラフの強み）を 1 つにまとめる。セルの背景色（ヒートマップ）や、セル内の横棒・スパークラインで視覚的な手がかりを足す。
- メリット: Few（"Show Me the Numbers"）の整理では、個々の値を引く・正確な値が必要なら表、データの形（傾向・パターン・例外）が主役ならグラフ。両方が必要なら両方を見せる。ヒートマップ付き表はその折衷になる。
- デメリット・限界: 色の濃さは知覚精度が低いので、背景色だけで細かい差は比べられない。全セルを塗ると読みにくい。行が多いと全体傾向は見えにくい。
- 注意点（よくある誤用と対策）:
  - 色を塗るのは比較に意味がある列（同じ単位の列）だけ。列ごとに単位が違うなら色のスケールも列ごとに分け、そのことを示す。
  - 背景色が濃いセルでも文字のコントラストを保つ（文字色を反転する等）。
  - テーブル内バーは 0 起点で、同じ列の中で尺度を揃える。数値は右揃え、桁を揃える。
  - 並べ替え（値の大きい順など）を用意し、意味のない順序で並べない。色だけに頼らない（色覚多様性）。
- バリエーション: ヒートマップ付き表、セル内バー（データバー）、セル内スパークライン、カレンダーヒートマップ、条件付き書式で例外だけ強調、small multiples としての表。
- 代わりに使うもの: 正確な値が不要でパターンだけ → 棒・折れ線・ヒートマップ。値が少数で 1 つの主張 → 大きな数字（KPI）や注釈付きグラフ。

### Small multiples / facet（Small multiples / Trellis / Faceting）
- 答える問い: 同じ関係・同じ推移が、グループ（地域・カテゴリ・期間）ごとにどう違うか。
- 向くデータ: 1 つのグラフを、カテゴリ変数で分割した複数パネル。パネルは数個〜数十個。
- 達成できること: 同じ軸・同じ尺度の小さなグラフを格子に並べ、パネル間で比較させる。Tufte が「Compared to what?（何と比べて）」に答える手法として広めた。Cleveland らの trellis display（1996）も同じ考え方。
- メリット: 1 枚に重ねると絡まる線・点（スパゲッティ、重なり）をほどける。読み方を一度覚えればすべてのパネルに適用できる。特定の時点の比較では、アニメーションより比べやすい。
- デメリット・限界: 各パネルが小さく、細部や正確な値は読みにくい。パネル間の比較は「揃っていない軸上の位置」なので、同じパネル内の比較より精度は落ちる。パネルが多すぎると探すのに時間がかかる。
- 注意点（よくある誤用と対策）:
  - **軸の尺度は原則としてすべてのパネルで揃える**。揃えないなら（各系列の形を見せたいとき）、そのことを明示する。
  - パネルの並び順に意味を持たせる（値の大きい順、地理的配置、時間順）。アルファベット順は最後の手段。
  - 各パネルに全体（他のグループ）を灰色で薄く重ねると、比較の基準ができる（data-to-viz の overplotting 対策）。
  - 軸ラベルは外周だけにして、余白を減らす。
- バリエーション: facet_wrap（1 変数で折り返し）、facet_grid（2 変数で行・列）、地理配置の small multiples（タイルグリッド地図）、スパークラインの一覧、背景に全体を灰色で置いた強調 facet。
- 代わりに使うもの: グループが 2〜3 個で、正確に重ねて比べたい → 1 枚に重ねて色分け。動きの印象を伝えたい → アニメーション。

---

## 出典

- William S. Cleveland, Robert McGill, "Graphical Perception: Theory, Experimentation, and Application to the Development of Graphical Methods", JASA 79(387), 1984. https://math.pku.edu.cn/teachers/xirb/Courses/biostatistics/Biostatistics2016/GraphicalPerception_Jasa1984.pdf
- Jeffrey Heer, Michael Bostock, "Crowdsourcing Graphical Perception: Using Mechanical Turk to Assess Visualization Design", CHI 2010. https://doi.org/10.1145/1753326.1753357
- F. J. Anscombe, "Graphs in Statistical Analysis", The American Statistician, 1973. https://en.wikipedia.org/wiki/Anscombe%27s_quartet
- Justin Matejka, George Fitzmaurice, "Same Stats, Different Graphs", CHI 2017. https://www.autodesk.com/research/publications/same-stats-different-graphs
- Lane Harrison, Fumeng Yang, Steven Franconeri, Remco Chang, "Ranking Visualizations of Correlation Using Weber's Law", IEEE TVCG 2014. https://www.cs.tufts.edu/~remco/publications/2014/InfoVis2014-JND.pdf
- Matthew Kay, Jeffrey Heer, "Beyond Weber's Law: A Second Look at Ranking Visualizations of Correlation", IEEE TVCG 2016. https://dl.acm.org/doi/10.1109/TVCG.2015.2467671
- Jing Li, Jean-Bernard Martens, Jarke J. van Wijk, "Judging Correlation from Scatterplots and Parallel Coordinate Plots", Information Visualization 9(1), 2010. https://www.sci.utah.edu/~kpotter/Library/Papers/li:2010:JCSP/index.html
- Michael Correll, Jeffrey Heer, "Regression by Eye: Estimating Trends in Bivariate Visualizations", CHI 2017. https://doi.org/10.1145/3025453.3025922
- Steve Haroz, Robert Kosara, Steven Franconeri, "The Connected Scatterplot for Presenting Paired Time Series", IEEE TVCG 22(9), 2016. https://eagereyes.org/papers/the-connected-scatterplot-for-presenting-paired-time-series
- Datawrapper, "Are connected scatterplots so bad?". https://www.datawrapper.de/blog/connected-scatterplots
- Daniel B. Carr et al., "Scatterplot Matrix Techniques for Large N", JASA, 1987（巻号は資料により 82 / 83 と表記ゆれ。要確認）. https://cran.r-project.org/web/packages/hexbin/hexbin.pdf
- Claus O. Wilke, "Fundamentals of Data Visualization" — Ch. 12 Visualizing associations / Ch. 18 Handling overlapping points. https://clauswilke.com/dataviz/visualizing-associations.html / https://clauswilke.com/dataviz/overlapping-points.html
- Yan Holtz, Conor Healy, "From Data to Viz" — overplotting / parallel / venn / wordcloud / bubble / spider caveat. https://www.data-to-viz.com/caveat/overplotting.html , https://www.data-to-viz.com/graph/parallel.html , https://www.data-to-viz.com/graph/venn.html , https://www.data-to-viz.com/graph/wordcloud.html , https://www.data-to-viz.com/graph/bubble.html , https://www.data-to-viz.com/caveat/spider.html
- Financial Times, "Visual Vocabulary"（Correlation カテゴリ）. https://github.com/Financial-Times/chart-doctor/tree/main/visual-vocabulary
- Datawrapper Academy, scatter plot / trend line 関連記事. https://academy.datawrapper.de/article/65-how-to-create-a-scatter-plot
- Michael Friendly, "Corrgrams: Exploratory Displays for Correlation Matrices", The American Statistician 56(4), 2002. https://www.datavis.ca/papers/corrgram.pdf
- Leland Wilkinson, Michael Friendly, "The History of the Cluster Heat Map", The American Statistician 63(2), 2009. https://www.datavis.ca/papers/HeatmapHistory.pdf
- Ziv Bar-Joseph, David K. Gifford, Tommi S. Jaakkola, "Fast optimal leaf ordering for hierarchical clustering", Bioinformatics 17(Suppl 1), 2001. https://people.csail.mit.edu/tommi/papers/BarGifJaa-ismb01.pdf
- David Borland, Russell M. Taylor II, "Rainbow Color Map (Still) Considered Harmful", IEEE CG&A, 2007. https://doi.org/10.1109/MCG.2007.323435
- Alfred Inselberg, "The plane with parallel coordinates", The Visual Computer, 1985（Wikipedia の解説経由で確認）. https://en.wikipedia.org/wiki/Parallel_coordinates
- Johannes Fuchs, Petra Isenberg, Anastasia Bezerianos, Daniel A. Keim, "A Systematic Review of Experimental Studies on Data Glyphs", IEEE TVCG, 2017. https://bib.dbvis.de/publications/view/663
- Herman Chernoff, "The Use of Faces to Represent Points in k-Dimensional Space Graphically", JASA, 1973. https://en.wikipedia.org/wiki/Chernoff_face
- Christopher J. Morris, David S. Ebert, Penny Rheingans, "An Experimental Analysis of the Effectiveness of Features in Chernoff Faces", SPIE 3905, 2000. https://engineering.purdue.edu/~ebertd/papers/Chernoff_990402.PDF
- Martin Wattenberg, Fernanda Viégas, Ian Johnson, "How to Use t-SNE Effectively", Distill, 2016. https://distill.pub/2016/misread-tsne/
- Leland McInnes et al., UMAP documentation — "Basic UMAP Parameters" / "Using UMAP for Clustering". https://umap-learn.readthedocs.io/en/latest/parameters.html , https://umap-learn.readthedocs.io/en/latest/clustering.html
- Andy Coenen, Adam Pearce, "Understanding UMAP", Google PAIR, 2019（本文は取得できず二次資料で参照）. https://pair-code.github.io/understanding-umap/
- Yingfan Wang, Haiyang Huang, Cynthia Rudin, Yaron Shaposhnik, "Understanding How Dimension Reduction Tools Work: An Empirical Approach to Deciphering t-SNE, UMAP, TriMAP, and PaCMAP", JMLR, 2021. https://arxiv.org/abs/2012.04456
- Wikipedia, "Mosaic plot"（Hartigan & Kleiner 1981, Friendly 1994 の解説）. https://en.wikipedia.org/wiki/Mosaic_plot
- Alexander Lex, Nils Gehlenborg, Hendrik Strobelt, Romain Vuillemot, Hanspeter Pfister, "UpSet: Visualization of Intersecting Sets", IEEE TVCG 20(12), 2014. https://sci.utah.edu/~vdl/papers/2014_infovis_upset.pdf / https://upset.app/
- Luana Micallef, Peter Rodgers, "eulerAPE: Drawing Area-Proportional 3-Venn Diagrams Using Ellipses", PLoS ONE, 2014. https://journals.plos.org/plosone/article?id=10.1371/journal.pone.0101717
- Christin Felix, Steven Franconeri, Enrico Bertini, "Taking Word Clouds Apart: An Empirical Investigation of the Design Space for Keyword Summaries", IEEE TVCG 24, 2018. https://pubmed.ncbi.nlm.nih.gov/28866593
- Eric Alexander, Chih-Ching Chang, Mariana Shimabukuro, Steven Franconeri, Christopher Collins, Michael Gleicher, "Perceptual Biases in Font Size as a Data Encoding", IEEE TVCG, 2018. https://graphics.cs.wisc.edu/Papers/2017/ACSFCG17/main_tvcg.pdf
- Robert Kosara, "IEEE VIS 2017: Word clouds, stories, interaction", eagereyes. https://eagereyes.org/blog/2017/ieee-vis-2017-word-clouds-sparklines-stories-interaction
- Jacob Harris, "Word clouds considered harmful", Nieman Lab, 2011. https://www.niemanlab.org/2011/10/word-clouds-considered-harmful/
- Martin Wattenberg, Fernanda B. Viégas, "The Word Tree, an Interactive Visual Concordance", IEEE TVCG, 2008. https://doi.org/10.1109/TVCG.2008.172
- Stephen Few, "Show Me the Numbers" / Perceptual Edge articles（表とグラフの使い分け。二次資料経由で確認）. https://www.perceptualedge.com/
- Edward Tufte, "Envisioning Information" (1990) ほか（small multiples）／ Wikipedia "Small multiple". https://en.wikipedia.org/wiki/Small_multiple
- Richard A. Becker, William S. Cleveland, Ming-Jen Shyu, "The Visual Design and Control of Trellis Display", JCGS, 1996. https://doi.org/10.1080/10618600.1996.10474701
