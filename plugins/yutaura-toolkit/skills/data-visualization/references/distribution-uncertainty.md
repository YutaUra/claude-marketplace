# 分布 と 不確実性の可視化手法

> 担当カテゴリ: 分布（Distribution）／不確実性（Uncertainty）
> 方針: 主張は出典で裏付けたものだけを書いた。研究結果は「どの課題・どの読者で確かめられたか」を併記する。数値の目安のうち実務家の経験則にすぎないものは「目安」と書き、確証のないものは「要確認」と書いた。

---

## A. 分布（Distribution）

### このカテゴリで手法を選ぶ判断表

| 問い・条件 | 推奨手法 |
| --- | --- |
| 1 変数の形（山の数・歪み・裾）を見たい。n は数十以上 | ヒストグラム（ビン幅を複数試す）／密度曲線 |
| 1 変数で n が小さい（目安 30 未満）、または個々の値に意味がある | ストリップ／ジッター、ビースウォーム、Wilkinson ドットプロット |
| 数群〜十数群の分布を並べて比べたい | 箱ひげ図＋生データ点、バイオリン（n が十分なとき）、レインクラウド |
| 群が多い（十数〜数十）、または時系列で分布の変化を見せたい | リッジライン |
| 分位点（「下位 20% はいくら以下か」）を正確に読ませたい、群を重ねて比べたい | ECDF |
| 理論分布（正規など）に合っているか、裾が重いかを確かめたい | QQ プロット |
| 年齢 × 性別のように 2 群を軸の左右に対称に並べたい | 人口ピラミッド |
| 複数群のヒストグラムを 1 枚に重ねたい | 度数ポリゴン（または小さな複数パネル） |
| n が非常に大きく（数万〜）、箱ひげ図の「外れ値」が大量に出る | レターバリュープロット、ヒストグラム、密度 |
| 外れ値・欠損・丸め・重複などデータ品質を確かめたい | ストリップ／ドットプロット、細かいビンのヒストグラム（集約しすぎない） |

> 前提: 要約統計（平均・SD・相関）が同じでも分布はまったく違いうる（Anscombe、Matejka & Fitzmaurice の Datasaurus Dozen）。同じ箱ひげ図になる異なるデータが作れることも示されている。分布を語るときは「生データに近い表現」を最低 1 つ確認すること。

### ヒストグラム（Histogram）
- 答える問い: 値はどのあたりに集中し、山はいくつあり、どちらに裾が伸びているか。
- 向くデータ: 連続量 1 変数（＋群分け 1 つまで）。n は数十〜数百万。
- 達成できること: 分布の形（単峰・多峰・歪み・裾・ギャップ・上限下限での打ち切り）を一目で把握する。
- メリット: 最も広く読まれていて説明がほぼ不要。件数（度数）がそのまま読める。大量データでも描画が軽い。
- デメリット・限界: 見た目がビン幅とビンの開始位置で大きく変わる。広すぎると小さな山やくぼみが消え、狭すぎるとノイズだらけになる（Wilke）。複数群の比較は苦手。
- 注意点（よくある誤用と対策）:
  - ソフトの既定ビン数を鵜呑みにしない。ビン幅を何通りか試し、結論が変わらないか確かめる（Wilke は Titanic の年齢で 1 年は細かすぎ、15 年は粗すぎ、3〜5 年が妥当と例示）。Sturges／Freedman–Diaconis などの規則は出発点にすぎない。
  - ビンの幅は等しくする。不等幅にするなら縦軸を度数ではなく密度にする。
  - 積み上げヒストグラムで複数群を比べない（上の群の形が読めない）。重ねるなら半透明か度数ポリゴン、または小さな複数パネル。
  - 縦軸は 0 から始める（棒の長さで量を読むため）。
  - 設計パラメータの選び方次第で外れ値や欠損などデータの欠陥が見えなくなる（Correll ら 2018）。品質チェックでは細かいビンも見る。
- バリエーション: 度数／相対度数／密度ヒストグラム、累積ヒストグラム（→ ECDF の方が正確）、2 群を背中合わせにする（→ 人口ピラミッド）、2 次元ヒストグラム・hexbin（2 変数の密度）。
- 代わりに使うもの: n が小さい → ドットプロット／ストリップ。群の比較 → 箱ひげ＋点、バイオリン、リッジライン。分位点を読ませたい → ECDF。

### 密度曲線・カーネル密度推定（Density plot / KDE）
- 答える問い: 分布はどんな滑らかな形をしているか。群ごとに形はどう違うか。
- 向くデータ: 連続量 1 変数。n は目安として数十以上（少ないと形が平滑化の産物になる）。
- 達成できること: ビンの境界に左右されない滑らかな形を示し、数群を重ねて形を比べる。
- メリット: ビン開始位置の恣意性がない。2〜3 群なら重ねても読める。バイオリン・リッジラインの部品になる。
- デメリット・限界: 帯域幅（bandwidth）とカーネルで形が変わる（ヒストグラムのビン幅と同じ問題, Wilke）。面積が 1 に正規化されるため、群ごとの件数の違いが見えない。統計に不慣れな読者には縦軸「密度」の意味が伝わりにくい。
- 注意点（よくある誤用と対策）:
  - 取りえない値に裾がはみ出す（負の年齢、0〜1 の外の割合など）。境界補正するか範囲を切る（Wilke）。
  - 件数が大きく違う群を正規化密度で重ねると、少数群が多数群と同じ大きさに見える。件数を見せたいなら度数スケールにするか n を併記する。
  - n が小さいときは生データ（ラグ・点）を添える。
  - 帯域幅を変えて形が安定しているか確かめる。
- バリエーション: 重ね描き（半透明の塗り）、積み上げ密度（全体と内訳。各群の形は読みにくい）、ミラー（左右対称 → バイオリン）、リッジライン、2 次元密度の等高線。
- 代わりに使うもの: 一般読者向け → ヒストグラム。n が小さい → ドットプロット。分位点の比較 → ECDF。

### 箱ひげ図（Box plot / Box-and-whisker plot）
- 答える問い: 中央値・四分位範囲・外れ値は群ごとにどう違うか。
- 向くデータ: 連続量 1 変数 × カテゴリ（群）数個〜数十。各群 n は目安として 5 以上。
- 達成できること: 多数の群の中心とばらつきを省スペースで並べて比較する（Tukey 1977 が導入）。
- メリット: 分布の仮定を置かない頑健な要約。狭いスペースに多くの群を並べられる。統計に慣れた読者には読み方が共有されている。
- デメリット・限界: 多峰性・ギャップ・クラスターを隠す。異なるデータが同一の箱ひげ図になることが示されている（Matejka & Fitzmaurice 2017）。サンプルサイズが見えない。一般読者はひげの意味（1.5×IQR など）を知らないことが多い。n が大きいと「外れ値」点が大量に出て誤解を招く（Hofmann, Wickham & Kafadar 2017）。
- 注意点（よくある誤用と対策）:
  - ひげの定義（最小最大か 1.5×IQR か）を凡例・注記に明記する。
  - n が小さい群や形が気になるときは生データの点（ジッター／ビースウォーム）を重ねる。
  - n を軸ラベルに併記する。
  - 平均を示したいなら別のマークで重ねる（箱ひげ図の中心線は中央値）。
- バリエーション: ノッチ付き（中央値の目安の比較区間。McGill, Tukey & Larsen 1978）、可変幅（幅を √n に比例）、レターバリュープロット（大規模データで四分位より外側の分位も段階的に描く）、点を重ねた箱ひげ図、ミニマル版（Tufte 式の線と点だけ）。
- 代わりに使うもの: 形を見せたい → バイオリン／レインクラウド。n が小さい → ストリップ／ビースウォーム。一般読者向け → ドットプロット＋中央値線、ヒストグラム。

### バイオリンプロット（Violin plot）
- 答える問い: 各群の分布の形（山の数・偏り）はどう違うか。
- 向くデータ: 連続量 1 変数 × 群数個〜十数。各群 n は目安として数十以上。
- 達成できること: 箱ひげ図では見えない多峰性などの形を、群ごとに並べて比べる。
- メリット: 箱ひげ図より形の情報が多い。箱ひげや区間を内側に重ねられる。
- デメリット・限界: KDE なので帯域幅に依存する。n が小さいと形の大半が平滑化の産物になるが、図からはそれが分からない（実務家の目安: 群あたり 20〜30 未満は危険）。一般読者になじみが薄い。左右対称のミラーは情報が重複している。
- 注意点（よくある誤用と対策）:
  - 小標本で使わない、または点を重ねて n が分かるようにする。
  - 幅のスケール（各群の面積を同じにするか、n に比例させるか、最大幅をそろえるか）を意識して選ぶ。既定の「面積同一」は群の大きさの違いを隠す。
  - 取りえない範囲に裾がはみ出さないよう、データ範囲で切る。
- バリエーション: 箱ひげ内蔵、半バイオリン（split violin で 2 条件を左右に）、点の付いた半バイオリン（→ レインクラウド）、区間を重ねた eye / half-eye plot（→ 不確実性の節）。
- 代わりに使うもの: 群が多い → リッジライン。n が小さい → ビースウォーム／ストリップ。一般読者向け → ヒストグラムの小さな複数パネル。

### ストリップチャート・ジッター（Strip plot / Jittered dot plot）
- 答える問い: 個々のデータ点はどこにあり、何点あるか。
- 向くデータ: 連続量 1 変数 × 群数個。n は数個〜数百。
- 達成できること: 要約せずに全データを見せる。外れ値・重複・丸め・欠損などの品質問題を発見する。
- メリット: 生データそのものなので、ビン幅や帯域幅のような恣意的パラメータがない。n がそのまま見える。
- デメリット・限界: 点が多いと重なって密度が読めない。ジッターは乱数なので描くたびに見た目が変わる。
- 注意点（よくある誤用と対策）:
  - ジッターは値の軸と直交する方向だけにかける（値そのものを動かさない）。
  - 重なりには半透明・小さい点・ジッターで対処する。
  - 棒グラフ（平均）＋エラーバーの代わりに、点＋平均／中央値＋区間を描くと、データの量とばらつきが正直に伝わる。
- バリエーション: バーコードプロット／ラグプロット（1 次元の短い線。ヒストグラム・密度の軸に添える）、ドットストリップ（FT Visual Vocabulary）、箱ひげやバイオリンへの重ね描き。
- 代わりに使うもの: 重なりなく並べたい → ビースウォーム。n が大きい → ヒストグラム／バイオリン。

### ビースウォーム（Beeswarm plot）
- 答える問い: 各点がどこにあり、どこに密集しているか（点を数えられる精度で）。
- 向くデータ: 連続量 1 変数 × 群数個。各群 n は数十〜数百程度。
- 達成できること: 点を重ならないように横へずらして並べ、個々の点と分布の形を同時に見せる。
- メリット: ジッターと違い重なりがなく、配置が決定的。形（幅）も読める。点の色で別属性（政党・地域など）を載せられる。
- デメリット・限界: 大規模データには向かない（seaborn・ggbeeswarm の文書も、点が多いと隙間に押し出されて重なると注意）。点の横位置に意味がないことを読者が誤解することがある。点が値の位置から少しずれる実装もある。
- 注意点（よくある誤用と対策）:
  - 群の幅が足りなくなったら点を小さくするか、ヒストグラム／バイオリンに切り替える（「数百点を超えたら塊になる」は実務家の目安）。
  - 横方向のずれは見やすくするためだけのものと注記する。
- バリエーション: quasirandom（ggbeeswarm。密度に応じた幅に点をばらす）、点＋箱ひげ、ニュース図版で使われる 1 軸の大きなビースウォーム（点＝人・国など）。
- 代わりに使うもの: n が大きい → バイオリン／ヒストグラム。厳密な度数を見せたい → Wilkinson ドットプロット。

### Wilkinson ドットプロット（Dot plot / Dot histogram）
- 答える問い: 値の分布はどうなっているか（1 点＝1 件として数えられる形で）。
- 向くデータ: 連続量または離散量 1 変数。n は数個〜百程度。
- 達成できること: ヒストグラムの棒を「積み上げた点」に置き換え、件数と形を同時に示す。
- メリット: 1 点ずつ数えられるので小標本で正直。各点の位置が値にできるだけ近い（Wilkinson 1999 の dot-density アルゴリズム）。quantile dotplot の土台。
- デメリット・限界: n が大きいと積み上げが高くなりすぎる（点を「k 件を表す」にすると数えやすさが落ちる）。点の大きさ＝ビン幅の役割をするのでその選択に依存する。
- 注意点（よくある誤用と対策）:
  - Cleveland の「ドットチャート」（カテゴリ別の値を点で示す棒グラフ代替）とは別物。名前の混同に注意し、図の種類を明記する。
  - 点の大きさを変えると見た目の分布が変わるので、いくつか試す。
  - ソフトによっては単純なビン分け（histodot）で、値の位置から点がずれる。
- バリエーション: histodot（固定ビン）、点＝k 件、quantile dotplot（不確実性の節）、ドットプロット＋中央値線。
- 代わりに使うもの: n が大きい → ヒストグラム。群比較 → ビースウォーム、レインクラウド。

### リッジラインプロット（Ridgeline plot / Joyplot）
- 答える問い: 多数の群（または時点）で分布の形がどう変化・推移しているか。
- 向くデータ: 連続量 1 変数 × 群・時点が多数（十数〜数十以上）。各群 n は密度推定できる程度。
- 達成できること: 縦にずらして少し重ねた密度曲線を並べ、全体の傾向（山の位置の移動、多峰化）を一望させる（Wilke は多数の分布や時間変化に有用、バイオリンの代替になると記述）。
- メリット: 多数の分布を省スペースで並べられる。並び順を値で揃えると推移が読みやすい。見た目の訴求力が高い。
- デメリット・限界: 重なりで各曲線の上部が隠れる。共通の縦軸がないため、群間で密度の高さ・件数を正確に比べられない。密度曲線の限界（帯域幅依存、小標本で偽の形）をそのまま引き継ぐ。
- 注意点（よくある誤用と対策）:
  - 群を意味のある順（時間・中央値）に並べる。
  - 重なり量は控えめにし、輪郭線を描いて隠れを減らす。
  - 群が数個なら普通の重ね描きやバイオリンで十分。
- バリエーション: ヒストグラム型のリッジライン、分位点の線や色分け付き、時系列のスペクトルのような積層（Joy Division のジャケット由来の呼称 joyplot）。
- 代わりに使うもの: 群が少ない → バイオリン、重ねた密度。正確な比較 → 小さな複数パネル、箱ひげの並び。

### レインクラウドプロット（Raincloud plot）
- 答える問い: 各群の生データ・分布の形・要約統計を、1 枚で同時に見たい。
- 向くデータ: 連続量 1 変数 × 群数個（条件・被験者内デザインなど）。n は十数〜数百。
- 達成できること: 半バイオリン（雲）＋ジッター点（雨）＋箱ひげ（または平均と区間）を組み合わせ、要約だけでも生データだけでもない透明な図にする（Allen ら 2019, Wellcome Open Research。R/Python/Matlab の実装付き）。
- メリット: 各部品が他の部品の弱点を補う（小標本なら点が見え、多峰性なら雲が示す）。学術発表で「棒＋エラーバー」の代替として普及している。
- デメリット・限界: 部品が多く、インクが多い。群が多いと横に長くなる。Correll（2023, "Teru Teru Bōzu: Defensive Raincloud Plots"）はレインクラウドの設計空間をシミュレーションで検証し、部品同士が互いの見落としを補う「防御的」な組み合わせとそうでないものがあると示した（どれでもよいわけではない）。
- 注意点（よくある誤用と対策）:
  - 雲（密度）の帯域幅と点の重なりの両方を調整する。
  - 被験者内デザインでは、同じ被験者の点を線でつなぐと変化が読める（Allen らの例）。
  - 部品の意味（雲＝密度、箱＝四分位、点＝個人）を凡例で示す。
- バリエーション: 雲＋点のみ、雲＋点＋平均±CI、横向き、群間を線でつなぐ版、ヒストグラムの雲。
- 代わりに使うもの: 一般読者・狭いスペース → ドットプロット＋中央値、または箱ひげ＋点。群が多い → リッジライン。

### 経験累積分布関数（ECDF: Empirical cumulative distribution function）
- 答える問い: 値 x 以下のデータは何割か。中央値・パーセンタイルはいくつか。2 群で分布全体がずれているか。
- 向くデータ: 連続量 1 変数 × 群 1〜数個。n は 1 から数百万まで。
- 達成できること: 全データを恣意的パラメータなしで忠実に表し（Wilke: 常に忠実だが解釈は難しめ）、任意の分位点を正確に読ませる。
- メリット: ビン幅・帯域幅が不要。分位点や「〜以下の割合」が縦軸から直読できる。複数群を重ねても隠れが少ない。確率的優越（片方がどこでも上か）が見える。
- デメリット・限界: 形（山・歪み）が直感的に読めない。密度の高い場所＝傾きが急な場所、と読み替えが必要。一般読者には説明が要る。
- 注意点（よくある誤用と対策）:
  - 「ある値を超える割合」を問う場面（遅延・待ち時間・故障）では、補累積分布（1−CDF, CCDF/生存関数）の方が問いに直結する。
  - 裾を見たいときは対数軸の CCDF（べき分布の確認など）。
  - 一般読者向けには補助線（中央値・90 パーセンタイル）と読み方の注記を付ける。
- バリエーション: CCDF／生存曲線（Kaplan–Meier は打ち切りデータ向け）、累積度数曲線（FT Visual Vocabulary の cumulative curve）、ローレンツ曲線（不平等）、CDF による不確実性表示（Fernandes ら 2018）。
- 代わりに使うもの: 形を見せたい → ヒストグラム／密度。理論分布との比較 → QQ プロット。

### QQ プロット（Quantile-quantile plot）
- 答える問い: このデータは理論分布（正規など）や別のデータ群と同じ形か。どこ（裾・中心）がずれているか。
- 向くデータ: 連続量 1 変数（対 理論分布）、または 2 標本。n は目安として十数以上。
- 達成できること: 分位点同士を散布図にし、直線からのずれで分布の違い（裾の重さ・歪み・外れ値）を診断する。回帰残差の正規性チェックの定番。
- メリット: ずれの位置と種類（両裾が上下に反る＝裾が重いなど）が分かる。ヒストグラムより小標本で裾の違いを見やすい。
- デメリット・限界: 専門家向け。直線からのずれのパターンを読む訓練が要る。小標本では偶然でも直線からぶれる。
- 注意点（よくある誤用と対策）:
  - 参照線と、可能なら信頼帯（シミュレーション包絡線）を添えて、偶然のぶれの大きさを示す。
  - 一般向けの説明資料には使わない。
- バリエーション: 正規 QQ、2 標本 QQ、PP プロット（累積確率同士。中心の違いに敏感）、worm plot（QQ のずれを水平化）、detrended QQ。
- 代わりに使うもの: 一般読者 → ヒストグラムに理論曲線を重ねる。2 群の分布全体の比較 → ECDF の重ね描き。

### 人口ピラミッド（Population pyramid）
- 答える問い: 年齢（階級）ごとの人数構成は 2 群（男女など）でどう違い、どんな形（つぼ型・釣鐘型）か。
- 向くデータ: 順序カテゴリ（年齢階級）× 2 群 × 件数または割合。
- 達成できること: 2 つのヒストグラムを縦軸を共有して左右に背中合わせにし、構成と非対称性を示す。
- メリット: 人口統計では読み方が広く共有されている。2 群の違いと全体の形を同時に読める。Datawrapper では「Split Bars」で作れる。
- デメリット・限界: 左右で同じ量を比べるには、基準線が別々なので長さ比較になる。2 群を超える比較には向かない。時点比較は難しい。
- 注意点（よくある誤用と対策）:
  - 左右の軸スケールを必ず同じにする。
  - 件数か構成比（％）かを明記する（総人口が違う集団の比較は構成比）。
  - 年齢階級の幅をそろえる（そろわないなら密度に換算）。
  - 時点比較は、別時点を線（輪郭）で重ねるか、小さな複数パネルにする。
- バリエーション: 構成比ピラミッド、輪郭線で別時点を重ねる版、アニメーション（年次推移）、属性（既婚など）で内訳を塗り分けた版、人口以外の 2 群比較（バタフライチャート）。
- 代わりに使うもの: 2 群の差だけを見たい → 差分の棒グラフ。3 群以上 → 度数ポリゴンの重ね描き、小さな複数パネル。

### 度数ポリゴン（Frequency polygon）
- 答える問い: 複数群の分布の形を 1 枚に重ねて比べるとどう違うか。
- 向くデータ: 連続量 1 変数 × 群 2〜5 程度。ビン分けできる程度の n。
- 達成できること: ヒストグラムの各ビン中点を線で結び、複数の分布を重ねても隠れないようにする。
- メリット: 重ねても互いを隠しにくい（積み上げ・重ね塗りのヒストグラムより比較しやすい）。度数スケールのままなので件数の違いも残る。FT Visual Vocabulary の分布カテゴリにも含まれる。
- デメリット・限界: ヒストグラムと同じくビン幅に依存する。線の形が滑らかな真の分布だと誤解されやすい。
- 注意点（よくある誤用と対策）:
  - 両端を 0 の度数まで閉じるかどうかを統一する。
  - 群の件数が大きく違うなら相対度数で揃えるか、両方見せる。
  - 群が多すぎると線が絡む → 小さな複数パネルかリッジライン。
- バリエーション: 相対度数ポリゴン、累積度数ポリゴン（→ ECDF に近い）。
- 代わりに使うもの: 滑らかな形 → 密度曲線。群が多い → リッジライン。

### レターバリュープロット（Letter-value plot / Boxen plot）
- 答える問い: 大規模データで、裾（上位 1%、0.1% など）がどうなっているか。
- 向くデータ: 連続量 1 変数 × 群数個。n は数千〜数百万。
- 達成できること: 四分位の外側に 8 分位・16 分位…の箱を、推定が信頼できる深さまで積み重ね、裾の形を示す（Hofmann, Wickham & Kafadar 2017）。外れ値扱いは最も外側の箱の外の点だけになる。
- メリット: 通常の箱ひげ図で大量に出る「予想どおりの極端値」を外れ値として描かずに済む。描かれる特徴はすべて実際の観測値。
- デメリット・限界: 知名度が低く、読み方の説明が必要。小標本では通常の箱ひげ図と変わらない。
- 注意点（よくある誤用と対策）: 箱の段数の決め方（停止規則）を注記する。一般読者向けには避ける。
- バリエーション: seaborn の boxenplot、R の lvplot。
- 代わりに使うもの: 一般読者 → ヒストグラム（対数軸）。裾の確率 → 対数軸の CCDF。

### 幹葉図（Stem-and-leaf plot）
- 答える問い: 小さなデータの分布の形と、個々の値そのものを同時に知りたい。
- 向くデータ: 数値 1 変数、n は数十程度まで。
- 達成できること: ヒストグラムの棒を数字そのもので作り、形と生の値を両方保存する（Tukey の探索的データ解析の道具）。
- メリット: 表とグラフの両方の役割を持ち、等幅文字だけで描ける（テキスト環境・ASCII でも可）。
- デメリット・限界: n が大きいと使えない。一般読者にはなじみが薄い。
- 注意点: 幹の単位（例: 幹＝10 の位）を凡例として必ず書く。
- バリエーション: 背中合わせの幹葉図（2 群比較）。
- 代わりに使うもの: 一般向け → Wilkinson ドットプロット、ヒストグラム。

---

## B. 不確実性（Uncertainty）

### 先に知っておくべき研究知見（全手法共通）

1. **何の不確実性かを区別する**: 推定量の不確実性（平均の信頼区間など「推論の不確実性」）と、個々の結果のばらつき（予測区間・データの分布「結果の不確実性」）は別物。Hofman, Goldstein & Hullman（CHI 2020）の事前登録実験では、95% 信頼区間を見せた読者は 95% 予測区間を見せた読者より治療効果を過大評価し、効果に多く支払おうとした。軸の再スケーリングは誤差を減らしたが、予測区間や HOPs ほどではなかった。続報（PNAS 2023）では専門家でも同じ混同が起きたと報告されている。→ 読者が個々の結果について判断するなら、結果の不確実性（予測区間・分布）を見せる。
2. **読者は不確実性を無視・誤読しがち**: Joslyn & Savelli（2021）は、不確実性の表示を「確定した値」と読んでしまう誤り（deterministic construal error）を報告した（例: 気温予報の不確実性の幅を確定的な最高・最低気温と読む）。誤読した人は判断も変わった。Padilla, Kay & Hullman の総説は、推定値と不確実性を視覚的に分けて描く（エラーバーなど）と不確実性が無視されやすいことを整理している。
3. **平均を強調すると不確実性が割り引かれる**: Kale, Kay & Hullman（TVCG 2021）は区間・HOPs・密度・quantile dotplot の 8 デザインを比べ、平均を追記すると効果量の推定と判断にわずかな偏りが生じた。約 35%（442 人中 155 人）が平均の距離を手がかりにしたと回答した。また、推定が最も正確なデザインと判断が最も良いデザインは一致しなかった。→ 「推定させたいのか、判断させたいのか」で手法を選ぶ。
4. **頻度で見せると伝わりやすい**: 確率を「100 回中 k 回」のような離散的な結果として見せる表現（quantile dotplot、HOPs、icon array）は、一般読者の確率判断を助けるという結果が繰り返し報告されている（Kay ら 2016、Fernandes ら 2018、Hullman ら 2015、Galesic ら 2009）。ただし課題によって優劣は入れ替わる。
5. **作り手は不確実性を省きがち**: Hullman（TVCG 2019）の作り手 90 人の調査と 13 人の著名デザイナーへのインタビューでは、価値を認めながらも「散らかる」「誤読される」「信頼性が下がって見える」などの理由で省くのが慣行になっていた。省略は「確実だ」という誤ったメッセージになりうる。

### このカテゴリで手法を選ぶ判断表

| 問い・条件 | 推奨手法 |
| --- | --- |
| 専門家向けに推定値の精度（平均・係数）を示す | 点＋信頼区間（エラーバー）。区間の種類を明記 |
| 一般読者が「どのくらいの確率で〜か」で判断する（遅延・待ち時間・リスク） | quantile dotplot、CDF／CCDF、icon array |
| 2 群の比較で「B が A を上回る確率」を直感的に掴ませたい | HOPs（アニメーション可の媒体）、quantile dotplot |
| 推定値の分布の形まで見せたい（ベイズ事後分布など） | half-eye / eye plot（区間＋密度）、gradient plot |
| 時系列の予測・推定の幅 | 信頼帯（区間帯）、ファンチャート（複数の確率水準） |
| 将来の不確実性が時間とともに広がる予測（経済・人口） | ファンチャート |
| 地図上の進路・範囲予測 | アンサンブル（スパゲッティ）表示や確率の地図。単一の予測コーンは誤読に注意 |
| 確率・リスクを数に強くない人に伝える | icon array（分母を見せる）＋数値 |
| 地図・ヒートマップで値と不確実性を同時に | Value-Suppressing Uncertainty Palette（VSUP）、不確実な部分を薄く・ハッチ |
| 静的な紙面で、平均の比較をしたいが棒グラフが誤読されそう | 棒グラフをやめて点＋区間、gradient plot、violin |

### エラーバー・信頼区間（Error bars / Confidence intervals）
- 答える問い: 推定値はどのくらい確かか。2 つの推定値の差は誤差の範囲を超えるか。
- 向くデータ: 推定値（平均・比率・回帰係数など）× 群数個〜数十 ＋ 区間の上下限。
- 達成できること: 点推定に区間を添え、精度を示す。フォレストプロットのように多数の推定を並べて比べる。
- メリット: 最も一般的で、ほぼどのツールでも描ける。専門家間の慣習がある。省スペース。
- デメリット・限界:
  - 区間の種類（SD・SE・95%CI・予測区間）を研究者ですら区別できていない。Belia ら（2005）は心理学・神経科学・医学の論文著者に「2 群の差が p<.05 になるまで」図を調整させ、多くが CI と SE バーを混同し、独立群と反復測定の違いも考慮しなかったと報告した。
  - 区間の内側は一様、外側はゼロ、のように二値で読まれやすく、区間内の確率の濃淡が伝わらない（Correll & Gleicher 2014）。
  - 平均の棒グラフ＋エラーバーは、棒の内側の値の方が起こりやすいと読まれる（within-the-bar bias, Newman & Scholl 2012）。約 2 割の人は棒の先端を平均ではなく上限と読む（Bar-Tip Limit error, Kerns & Wilmer 2021: 551 グラフ中 22.1%）。
- 注意点（よくある誤用と対策）:
  - 何の区間か（例: 「95% 信頼区間」「±1 SE」）を必ず凡例・注記に書く。
  - 平均を棒で描かない。点＋区間にする（棒は「量」を表す形なので、内側に値があると誤読される）。
  - 「区間が重ならない＝有意」「重なる＝有意でない」は誤り。独立 2 群の 95%CI は、重なりが片側の誤差幅の半分程度でも p≈.05 になりうる（Cumming & Finch 2005 の rules of eye。n≥10 程度で、区間の幅が 2 倍以上違わないとき）。反復測定では使えない。差そのものの区間を示すのが確実。
  - 読者が個々の結果について判断するなら、CI ではなく予測区間やデータ分布を見せる（Hofman ら 2020）。
- バリエーション: 複数水準の区間（太線 66%＋細線 95% など）、フォレストプロット、キャップなしの線分、点＋区間＋生データ、差の区間を別パネルに出す（推定統計／estimation plot）。
- 代わりに使うもの: 分布の形が大事 → half-eye / violin、gradient plot。一般読者の確率判断 → quantile dotplot、HOPs。

### 信頼帯・区間帯（Confidence band / Ribbon）
- 答える問い: 時系列や回帰曲線の推定・予測は、各時点でどのくらいの幅で不確かか。
- 向くデータ: 連続 x（時間など）× 推定値 × 下限・上限。
- 達成できること: 線の周りに半透明の帯を描き、曲線全体の不確実性を示す（回帰の信頼帯・予測帯、時系列予測区間）。
- メリット: エラーバーを多数並べるより読みやすい。線と帯で推定値と幅が同時に伝わる。
- デメリット・限界: 帯の端が「ここまでしか起きない」という硬い境界に見える。帯の中で線がどう動きうるか（個々の軌跡の形）は表せない（各時点ごとの区間を結んだもので、帯の中に収まる経路の確率とは違う）。
- 注意点（よくある誤用と対策）:
  - 信頼帯（平均の推定）か予測帯（個々の観測）かを明記する。データ点が帯からはみ出すのは予測帯でなければ普通のこと。
  - 帯は薄い色にし、推定線を目立たせすぎない（推定線だけが読まれる問題があるため、帯と線のコントラストを意図して決める）。
  - 複数系列の帯が重なるなら小さな複数パネルにする。
- バリエーション: 複数水準の帯（50%／80%／95%）→ ファンチャート、グラデーションの帯、サンプルの軌跡を重ねる（スパゲッティ）。
- 代わりに使うもの: 軌跡のありうる形を見せたい → スパゲッティ／HOPs。確率水準を段階で → ファンチャート。

### ファンチャート（Fan chart）
- 答える問い: 将来の値はどの範囲にどのくらいの確率で収まり、不確実性は先に行くほどどう広がるか。
- 向くデータ: 時系列の実績＋予測分布（複数の分位点）。
- 達成できること: 中心から外側へ色の濃さを段階的に薄くした帯で、予測を一本の線ではなく確率分布として見せる。Bank of England が 1996 年 2 月のインフレーション・レポートで導入し、単一経路と「硬い帯」の誤読を避ける狙いがあった（Britton, Fisher & Whitley 1998）。後に Riksbank などの中央銀行が採用。
- メリット: 予測が幅を持つことが一目で伝わる。先に行くほど不確実になることも自然に示せる。
- デメリット・限界: 外側の帯の外は「起こらない」と読まれうる（帯は通常 90% など一部の確率しか覆わない）。中心帯だけが注目される。帯の作り方（モデル・主観判断）が見えない。
- 注意点（よくある誤用と対策）:
  - 帯が何％区間かを凡例で示し、帯の外にも 10% などの確率が残ることを書く。
  - 中央の線を引くか否かは意図して決める（BoE は中心線を描かない版も使った。中心線は単一予測として読まれやすい）。
  - 実績と予測の境目を明示する。
- バリエーション: 対称／非対称（リスクの偏り）、中心線あり／なし、色ではなく線で分位を描く版、過去の予測と実績を重ねて予測精度を見せる版。
- 代わりに使うもの: 経路のありうる形 → スパゲッティ・HOPs。一点の分布 → quantile dotplot。

### グラディエントプロット（Gradient plot）
- 答える問い: 推定値の周りで、どの値がどのくらいもっともらしいか（区間の内側の濃淡）。
- 向くデータ: 推定値 × 群数個 ＋ 分布（正規近似や事後分布）。
- 達成できること: 区間を、確率密度に応じて透明度（濃さ）を変えた帯で描き、区間の端が硬い境界ではないことを示す。
- メリット: Correll & Gleicher（TVCG 2014）のクラウドソーシング実験で、棒＋エラーバーより推論課題での読み取りが良く、エラーバーの既知の欠点（within-the-bar bias や区間の二値的な読み）を一部補正した。
- デメリット・限界: 濃淡（透明度）は量の読み取り精度が低い視覚変数なので、確率の具体的な値は読めない。帯の端がどこか分かりにくく、印刷やコントラストの低い画面で消えやすい。
- 注意点（よくある誤用と対策）:
  - 主要な区間（例: 95%）を細線や目盛りで併記して端を読めるようにする。
  - 背景色とのコントラストを確認する（ダークモード含む）。
- バリエーション: 1 次元のグラデーション区間（ggdist の gradientinterval）、時系列の帯をグラデーションにする版。
- 代わりに使うもの: 数値で確率を読ませたい → quantile dotplot、CDF。形も見せたい → half-eye / violin。

### バイオリン／アイプロットで区間を示す（Violin, Eye / Half-eye plot）
- 答える問い: 推定値（事後分布・ブートストラップ分布など）の分布の形と主要な区間はどうなっているか。
- 向くデータ: 推定値の分布（サンプルまたは解析的分布）× 群数個〜十数。
- 達成できること: 密度の形（幅）と、点推定＋区間（太線・細線）を同じ図で示す。ベイズ分析の事後分布表示で定番（ggdist の halfeye / eye）。
- メリット: Correll & Gleicher（2014）はバイオリンを gradient plot とともにエラーバーの代替として提案した。Hullman ら（2015）は 1 変量の単純な推論ではエラーバーもバイオリンもよく機能したと報告している。
- デメリット・限界: 2 つの分布の差（Pr(B>A)）のような多変量の判断では HOPs に劣った（Hullman ら 2015）。密度の縦軸の意味が一般読者に伝わりにくい。
- 注意点（よくある誤用と対策）:
  - 「データの分布」か「推定値の分布」かを明記する（分布の節のバイオリンと見た目が同じで混同しやすい）。
  - 区間の確率水準を凡例に書く（例: 太線 66%、細線 95%）。
  - 比較の問いが差なら、差の分布そのものを 1 本描く方が確実。
- バリエーション: half-eye（片側の密度＋区間）、eye（左右対称）、CCDF バー、slab の濃淡を密度で塗る版。
- 代わりに使うもの: 一般読者の確率判断 → quantile dotplot。比較の直感 → HOPs。

### 分位ドットプロット（Quantile dotplot）
- 答える問い: 「この結果が x 以下（以上）になる確率はどのくらいか」を、点を数えて答える。
- 向くデータ: 1 つの予測分布（連続）。点の数は 20〜100 程度に固定。
- 達成できること: 予測分布の分位点（例: 20 等分）を Wilkinson ドットプロットとして描き、「20 個中 2 個が遅れ側」のように頻度で確率を読ませる。Kay, Kola, Hullman & Munson（CHI 2016, "When (ish) is my bus?"）がバス到着予測のモバイル表示として提案。
- メリット: Kay ら（2016）の実験では、密度プロットに比べて確率推定のばらつきを約 1.15 倍小さくし、利用者の確信も高めた。Fernandes ら（CHI 2018）の、実際の結果に応じた報酬を伴うバス乗車判断の実験では、quantile dotplot や CDF の不確実性表示が、不確実性を示さない表示より良い判断につながった。小さな画面にも収まる。
- デメリット・限界: 点の数で分解能が決まる（20 点なら 5% 刻み）。極端な裾（1% 未満）は表せない。分布の滑らかな形は粗くなる。
- 注意点（よくある誤用と対策）:
  - 点の数を「数えやすさ」と「分解能」のバランスで決める（20 か 50 などきりのよい数。研究では 20・50 などが使われた）。
  - 「1 点＝5% の確率」のように点の意味を書く。
  - 判断の閾値（出発時刻・在庫の発注点）に線を引くと、閾値の外側の点を数えるだけで済む。
- バリエーション: 点数違い（20／50／100）、閾値線つき、密度との併記、ggdist の stat_dots。
- 代わりに使うもの: 正確な累積確率 → CDF。複数の予測の比較 → HOPs、複数の quantile dotplot を並べる。

### HOPs（Hypothetical outcome plots）
- 答える問い: ありうる結果の 1 つ 1 つはどう見えるか。何回に 1 回 B が A を上回るか。
- 向くデータ: 分布からのサンプル（シミュレーション・事後サンプル・ブートストラップ）。アニメーションまたは操作できる媒体。
- 達成できること: 分布から引いた結果を 1 フレーム 1 つずつアニメーションで見せ、読者が頻度として不確実性を体感する（Hullman, Resnick & Adar, PLOS ONE 2015）。
- メリット: Hullman ら（2015）では、1 変量の単純な判断ではエラーバー・バイオリンと同程度、2 変数の関係（Pr(B>A) など）の推定では HOPs が誤差を減らした。Kale ら（TVCG 2019）は、ノイズの多い時系列の傾向判断で、訓練を受けていない読者の判断を HOPs が助けたと報告した。Hofman ら（2020）でも CI より治療効果の誤解が少なかった。グラフの種類を問わず（棒・地図・線）適用できる。
- デメリット・限界: 静的な紙面・PDF・スクリーンショットでは使えない。見る時間で読み取りが変わり、要約値（区間の幅など）は読めない。動きに注意が奪われ、アクセシビリティ（前庭障害・動きの抑制設定）への配慮が要る。
- 注意点（よくある誤用と対策）:
  - フレームの速さは、1 フレームを認識できる程度にゆっくりにする（研究では数百 ms／フレーム程度が使われたが、最適値は要確認）。
  - 一時停止・コマ送りを用意し、prefers-reduced-motion では静止表示（スパゲッティや quantile dotplot）に切り替える。
  - 平均線を常時表示するかは慎重に決める（平均が手がかりとして使われ、不確実性が割り引かれる。Kale ら 2021）。
- バリエーション: 静的な代替としてのスパゲッティ（サンプルの重ね描き）・ensemble plot、NYT の選挙予測の針のような動く表示、小さな複数パネルにサンプルを並べる版（静的 HOPs）。
- 代わりに使うもの: 静的媒体 → quantile dotplot、スパゲッティ、区間＋分布。精密な値が要る → 区間・CDF。

### アイコン配列（Icon array）
- 答える問い: 100 人（1000 人）中何人に起きるか。リスクは対照群と比べてどのくらい違うか。
- 向くデータ: 確率・割合 1〜数個（リスク・効果）。分母 100 または 1000。
- 達成できること: 人型や四角のアイコンを格子に並べ、該当数を塗り分けて、割合を「人数」として見せる。
- メリット: Galesic, Garcia-Retamero & Gigerenzer（Health Psychology 2009）は、計算が苦手な人（低ニューメラシー）も得意な人も、医療リスクの理解が向上したと報告した。数値だけだと分子ばかりに目が行く「分母の無視」を、icon array が分母に注意を向けて減らした（Garcia-Retamero ら 2010）。
- デメリット・限界: 非常に小さい確率（1/10,000 など）は表せない、またはアイコンが多すぎて読めない。精密な比較には向かない。見せ方次第で感じ方が変わる: 同じリスクでも数値よりアイコン配列の方が深刻に感じられにくく、1000 個の配列は 100 個より深刻に感じられた（Galesic ら 2009）。
- 注意点（よくある誤用と対策）:
  - 分母（全体）を必ず描く。分子だけの図はリスクを過大に感じさせ行動を変えやすい（Ancker ら 2006 の総説: 全体との関係を示す図は正確な理解を、分子だけの図は過大評価を招く傾向）。
  - 該当アイコンはばらまかずにまとめて配置する（数えやすくするため。ランダム配置は偶然性の表現にはなるが数えにくい）。
  - 比較する配列は同じ分母・同じ並びにする。
  - 数値も併記する。
- バリエーション: 100 個／1000 個、2 つの配列を並べる（治療あり／なし）、内訳の色分け（効果あり・副作用など）、ランダム配置（偶然性の強調）。
- 代わりに使うもの: 確率の分布 → quantile dotplot。多数の比較・精密な値 → 棒グラフ（分母つき）。

### 予測コーン（Cone of uncertainty）とその誤読
- 答える問い: 台風・ハリケーンの中心はどの範囲を進む可能性が高いか。
- 向くデータ: 地図上の予測進路＋時刻ごとの位置誤差。
- 達成できること: 予測時刻ごとの円（過去 5 年の予報誤差の約 2/3 が収まる半径）をつないだ領域で、進路予測の不確実性を示す（米国 NHC の定義。中心が外にそれるのは約 3 回に 1 回）。
- メリット: 1 枚の地図で予報の不確実性の拡大が伝わり、広く普及している。
- デメリット・限界（研究で確認された誤読）:
  - コーンの広がりを「嵐が大きくなる」と読む（Ruginski ら 2016）。
  - 境界を硬い限界と読み、外側は安全だと考える（同上）。実際は 1/3 程度外れ、また暴風域の大きさや被害範囲はコーンでは表されていない。
  - 中心線（予測進路）に近いほど危険と過度に集中して読む。
  - アンサンブル（多数の進路線）表示では「大きくなる」誤読が減った一方、コーン表示とは強さ・大きさの判断が逆方向にずれた（Padilla, Ruginski & Creem-Regehr 2017: 同じデータでも表示形式で解釈が変わる）。
- 注意点（よくある誤用と対策）:
  - 「境界の外は安全ではない」「コーンは嵐の大きさではない」を図中に明記する。
  - 位置の不確実性と、影響（風・雨・高潮）の範囲は別の図で示す。
  - 単一の境界線の代わりに、確率の地図（その地点を通る確率）や、代表的な少数の進路を選んだアンサンブル（Liu ら 2018）を検討する。
- バリエーション: 中心線なしのコーン、確率等値線、アンサンブル（スパゲッティ）、代表サンプル（Liu ら）。
- 代わりに使うもの: 地点ごとの判断 → 確率の地図。経路の形 → アンサンブル／HOPs。

### スパゲッティプロット・アンサンブル表示（Spaghetti plot / Ensemble display）
- 答える問い: ありうる経路（時系列・地図上の進路）はどんな形に散らばるか。
- 向くデータ: モデルのアンサンブル実行・シミュレーション・事後サンプルの経路（数十〜数百本）。
- 達成できること: サンプルを細い線で重ね描きし、経路の分岐・ばらつきを静的に見せる（HOPs の静的版に近い）。
- メリット: 要約した帯では消える「経路の形」（例: 2 方向に分かれる）が見える。ハリケーン予測で、コーンよりサイズ増大の誤読が少なかった（Ruginski ら 2016、Padilla ら 2017）。
- デメリット・限界: 線の本数が多いと塊になる。個々の線が実際の予測モデルや確定した経路だと誤解される。どの線を描くか（本数・選び方）で印象が変わる。端にある 1 本が強い印象を残す。
- 注意点（よくある誤用と対策）: 線を半透明・細くする。本数と選び方を明記する。代表サンプルを選ぶ（Liu ら 2018）か、中央の区間帯と併用する。
- バリエーション: 半透明の重ね描き、代表サンプル抽出、帯（ファンチャート）との併用。
- 代わりに使うもの: 確率の大きさを数値で → ファンチャート、確率の地図。

### 累積分布表示による不確実性（CDF / CCDF for uncertainty）
- 答える問い: 「x 分以内に来る確率は？」「損失が x を超える確率は？」を直接読みたい。
- 向くデータ: 1 つの予測分布。
- 達成できること: 縦軸から閾値に対応する確率を直読させる。Fernandes ら（2018）のバス乗車判断実験で quantile dotplot とともに検討された形式。
- メリット: 任意の閾値で確率を正確に読める。分解能の制約がない。
- デメリット・限界: 分布の形（最もありそうな値）が直感的に分からない。一般読者には読み方の説明が要る。
- 注意点: 問いの向きに合わせて CDF（以下）か CCDF（超過）かを選ぶ。主要な閾値に補助線を引く。
- バリエーション: CCDF バー（ggdist）、quantile dotplot との併記。
- 代わりに使うもの: 形と確率を両方 → quantile dotplot。

### 値抑制型の不確実性パレット（VSUP: Value-suppressing uncertainty palette）
- 答える問い: 地図・ヒートマップで、各セルの値と、その値がどのくらい信頼できるかを同時に見たい。
- 向くデータ: 地理・格子データの値 ＋ 不確実性（SE など）。
- 達成できること: 不確実性が大きいほど色を灰色に寄せ、値の区別を減らす（不確実なセルでは細かな値の違いを読ませない）2 変量カラースケール（Correll, Moritz & Heer, CHI 2018）。
- メリット: 従来の 2 変量カラーマップより、判断課題で不確実性がより重視された（クラウドソーシング実験、主に塗り分け地図）。
- デメリット・限界: 2 変量の色は読み方の学習が要る。単純な値の読み取り・探索課題でしか検証されておらず、探索的分析には向かないという批判がある（"The Noisy Work of Uncertainty Visualisation", 2024）。
- 注意点: 凡例（扇形・三角形のパレット）を必ず添える。色覚多様性に配慮する。
- バリエーション: 透明度・彩度で不確実性を表す、ハッチング・テクスチャで不確実な領域を示す。
- 代わりに使うもの: 不確実性が二値（信頼できる／できない）で十分 → 低信頼のセルにハッチ・注記。

---

## 出典

### 書籍・総説・実務ガイド
- Claus O. Wilke, *Fundamentals of Data Visualization*（O'Reilly, 2019）— 7 章（ヒストグラム・密度）、8 章（ECDF・QQ）、9 章（多数の分布：箱ひげ・バイオリン・ストリップ・リッジライン）。https://clauswilke.com/dataviz/ ／ https://github.com/clauswilke/dataviz/blob/master/docs/directory_of_visualizations.md
- Lace Padilla, Matthew Kay, Jessica Hullman, "Uncertainty Visualization," *Wiley StatsRef*（2021）. https://onlinelibrary.wiley.com/doi/abs/10.1002/9781118445112.stat08296
- Lace Padilla, Spencer C. Castro, Helia Hosseinpour, "A review of uncertainty visualization errors: Working memory as an explanatory theory," *Psychology of Learning and Motivation* 74（2021）. http://space.ucmerced.edu/uncertainty
- Financial Times, *Visual Vocabulary*（分布カテゴリ: histogram, dot plot, dot strip, barcode, boxplot, violin, population pyramid, cumulative curve, frequency polygons, beeswarm）. https://github.com/Financial-Times/chart-doctor/tree/main/visual-vocabulary
- Datawrapper Academy, "How to create a population pyramid." https://academy.datawrapper.de/article/153-how-to-create-a-population-pyramid
- John W. Tukey, *Exploratory Data Analysis*（Addison-Wesley, 1977）— 箱ひげ図・幹葉図。
- Matthew Kay, ggdist（slabinterval / dots / gradientinterval の文書）. https://mjskay.github.io/ggdist/articles/slabinterval.html
- seaborn swarmplot / ggbeeswarm / R beeswarm の文書（大規模データでの重なりの注意）. https://cran.r-project.org/web/packages/ggbeeswarm/ggbeeswarm.pdf

### 分布に関する論文
- Justin Matejka, George Fitzmaurice, "Same Stats, Different Graphs," CHI 2017. https://www.research.autodesk.com/publications/same-stats-different-graphs/
- Robert McGill, John W. Tukey, Wayne A. Larsen, "Variations of Box Plots," *The American Statistician* 32(1)（1978）.
- Heike Hofmann, Hadley Wickham, Karen Kafadar, "Letter-Value Plots: Boxplots for Large Data," *JCGS* 26(3)（2017）. https://vita.had.co.nz/papers/letter-value-plot.pdf
- Leland Wilkinson, "Dot Plots," *The American Statistician* 53(3)（1999）. https://doi.org/10.1080/00031305.1999.10474474
- Micah Allen ほか, "Raincloud plots: a multi-platform tool for robust data visualization," *Wellcome Open Research* 4:63（2019）. https://doi.org/10.12688/wellcomeopenres.15191.1
- Michael Correll, "Teru Teru Bōzu: Defensive Raincloud Plots," *Computer Graphics Forum* 42(3)（EuroVis 2023）. https://arxiv.org/abs/2303.17709
- Michael Correll, Mingwei Li, Gordon Kindlmann, Carlos Scheidegger, "Looks Good To Me: Visualizations As Sanity Checks," *IEEE TVCG* 25(1)（2019）. https://doi.org/10.1109/TVCG.2018.2864907

### 不確実性に関する論文・資料
- Michael Correll, Michael Gleicher, "Error Bars Considered Harmful: Exploring Alternate Encodings for Mean and Error," *IEEE TVCG* 20(12)（2014）. https://graphics.cs.wisc.edu/Papers/2014/CG14/Preprint.pdf
- George E. Newman, Brian J. Scholl, "Bar graphs depicting averages are perceptually misinterpreted: The within-the-bar bias," *Psychonomic Bulletin & Review* 19(4)（2012）. https://link.springer.com/article/10.3758/s13423-012-0247-5
- Sarah H. Kerns, Jeremy B. Wilmer, "Two graphs walk into a bar: Readout-based measurement reveals the Bar-Tip Limit error," *Journal of Vision*（2021）. https://jov.arvojournals.org/article.aspx?articleid=2778118
- Sarah Belia, Fiona Fidler, Jennifer Williams, Geoff Cumming, "Researchers Misunderstand Confidence Intervals and Standard Error Bars," *Psychological Methods* 10(4)（2005）. https://doi.org/10.1037/1082-989X.10.4.389
- Geoff Cumming, Sue Finch, "Inference by Eye: Confidence Intervals and How to Read Pictures of Data," *American Psychologist* 60(2)（2005）. https://www.researchgate.net/publication/7994369
- Jessica Hullman, Paul Resnick, Eytan Adar, "Hypothetical Outcome Plots Outperform Error Bars and Violin Plots for Inferences about Reliability of Variable Ordering," *PLOS ONE*（2015）. https://journals.plos.org/plosone/article?id=10.1371/journal.pone.0142444
- Alex Kale, Francis Nguyen, Matthew Kay, Jessica Hullman, "Hypothetical Outcome Plots Help Untrained Observers Judge Trends in Ambiguous Data," *IEEE TVCG* 25(1)（2019）. https://idl.cs.washington.edu/files/2019-HOPsTrends-InfoVis.pdf
- Matthew Kay, Tara Kola, Jessica Hullman, Sean Munson, "When (ish) is My Bus? User-centered Visualizations of Uncertainty in Everyday, Mobile Predictive Systems," CHI 2016. https://www.mjskay.com/papers/chi_2016_uncertain_bus.pdf
- Michael Fernandes, Logan Walls, Sean Munson, Jessica Hullman, Matthew Kay, "Uncertainty Displays Using Quantile Dotplots or CDFs Improve Transit Decision-Making," CHI 2018. https://www.mjskay.com/papers/chi2018-uncertain-bus-decisions.pdf
- Alex Kale, Matthew Kay, Jessica Hullman, "Visual Reasoning Strategies for Effect Size Judgments and Decisions," *IEEE TVCG* 27(2)（2021）. https://arxiv.org/abs/2007.14516
- Jake M. Hofman, Daniel G. Goldstein, Jessica Hullman, "How Visualizing Inferential Uncertainty Can Mislead Readers About Treatment Effects in Scientific Results," CHI 2020. https://www.dangoldstein.com/papers/Hofman_Goldstein_Hullman_Visualizing_Uncertainty_Mislead_Scientific.pdf
- "An illusion of predictability in scientific results: Even experts confuse inferential uncertainty and outcome variability," *PNAS*（2023）. https://www.pnas.org/doi/10.1073/pnas.2302491120
- Jessica Hullman, "Why Authors Don't Visualize Uncertainty," *IEEE TVCG* 26(1)（2020, VIS 2019）. https://vis.csail.mit.edu/classes/6.859/readings/pdfs/Hullman-WhyAuthorsDontVisualizeUncertainty.pdf
- Susan Joslyn, Sonia Savelli, "Visualizing Uncertainty for Non-Expert End Users: The Challenge of the Deterministic Construal Error," *Frontiers in Computer Science*（2021）. https://www.frontiersin.org/articles/10.3389/fcomp.2020.590232
- Michael Correll, Dominik Moritz, Jeffrey Heer, "Value-Suppressing Uncertainty Palettes," CHI 2018. https://uwdata.github.io/vsup/
- "The Noisy Work of Uncertainty Visualisation"（arXiv, 2024）. https://arxiv.org/abs/2411.10482
- Mirta Galesic, Rocio Garcia-Retamero, Gerd Gigerenzer, "Using icon arrays to communicate medical risks: Overcoming low numeracy," *Health Psychology* 28(2)（2009）.
- Rocio Garcia-Retamero, Mirta Galesic, Gerd Gigerenzer, "Do icon arrays help reduce denominator neglect?" *Medical Decision Making*（2010）.
- Jessica S. Ancker, Yalini Senathirajah, Rita Kukafka, Justin B. Starren, "Design Features of Graphs in Health Risk Communication: A Systematic Review," *JAMIA* 13(6)（2006）. https://pubmed.ncbi.nlm.nih.gov/16929039/
- Ian T. Ruginski ほか, "Non-expert interpretations of hurricane forecast uncertainty visualizations," *Spatial Cognition & Computation* 16(2)（2016）. http://space.ucmerced.edu/Downloads/publications/Ruginskietal_2016.pdf
- Lace Padilla, Ian T. Ruginski, Sarah H. Creem-Regehr, "Effects of ensemble and summary displays on interpretations of geospatial uncertainty data," *Cognitive Research: Principles and Implications*（2017）. https://www.researchgate.net/publication/320212212
- Le Liu, Lace Padilla, Sarah H. Creem-Regehr, Donald H. House, "Visualizing Uncertain Tropical Cyclone Predictions using Representative Samples from Ensembles of Forecast Tracks," *IEEE TVCG* 25(1)（2019）. https://pubmed.ncbi.nlm.nih.gov/30136996/
- National Hurricane Center, Cone of uncertainty の定義（GIS メタデータ）. https://www.nhc.noaa.gov/gis/metadata_ex_cone_at.xml
- Erik Britton, Paul Fisher, John Whitley, "The Inflation Report projections: understanding the fan chart," *Bank of England Quarterly Bulletin*（1998年2月）. https://www.bankofengland.co.uk/-/media/boe/files/quarterly-bulletin/1998/the-inflation-report-projections-understanding-the-fan-chart
- David Spiegelhalter, Mike Pearson, Ian Short, "Visualizing Uncertainty About the Future," *Science* 333(6048)（2011）. https://doi.org/10.1126/science.1191181
