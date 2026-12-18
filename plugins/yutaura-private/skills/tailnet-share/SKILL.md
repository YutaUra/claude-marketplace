---
name: tailnet-share
description: >
  Claude が作った HTML（レポート・図・比較表・モック・3D ビューアなど）を ~/public_html に置き、
  tailscale serve 経由で tailnet の中だけに公開して、ユーザーが手元の iPhone / Mac のブラウザで開ける URL を返す。
  ~/public_html が tailscale serve で配信されている環境（linux-pc）専用で、最初にそれを確かめ、
  無い環境（Mac・コンテナなど）では使えないと伝える。
  Use when: (1)「スマホで見たい」「iPhone / Mac のブラウザで開きたい」「URL で見せて」「リンクちょうだい」と言われたとき、
  (2) 作った HTML が Moshi のインライン表示に収まらない（512 KB 超・複数ファイル・後で開き直したい）とき、
  (3) ブラウザで操作して確かめるもの（3D ビューア・インタラクティブなモック）を見せるとき。
  Moshi の会話の中にそのまま図を出せば足りるとき（moshi-visuals の担当）、PR や issue などの文書に図を添えるとき
  （visual-explanation の担当）、インターネットに公開したいとき（Funnel は使わない）、
  秘密情報（トークン・.env の中身・個人情報）を含むページには使わない。
---

# tailnet-share

`~/public_html` に置いたファイルは、そのまま配信される。置けばすぐ見え、再起動は要らない。
トップページ（`/`）には、置いた HTML の検索・最近見た・最近更新の一覧が出る。一覧への登録は要らない。
届くのは tailnet の中（ユーザーの iPhone・Mac など）だけで、インターネットには出ない。

## 1. 使える環境か確かめ、URL の土台を作る

```bash
eval "$(python3 -I - <<'PY'
import json, os, shlex, subprocess, sys
root = os.path.expanduser("~/public_html")
local_proxy = "http://127.0.0.1:9340"  # 一覧を出すサーバー（public-html-index）
try:
    status = json.loads(subprocess.run(["tailscale", "serve", "status", "--json"], capture_output=True, text=True, check=True).stdout or "{}")
except (OSError, subprocess.CalledProcessError) as error:
    sys.exit(f"tailscale の状態を読めない: {error}")
# Tailscale Service（svc:）として公開している分と、ノード自身のホスト名で公開している分の両方を探す
webs = [status.get("Web", {})] + [svc.get("Web", {}) for svc in status.get("Services", {}).values()]
for web in webs:
    for hostport, conf in web.items():
        handler = conf.get("Handlers", {}).get("/", {})
        if os.path.isdir(root) and (handler.get("Proxy") == local_proxy or handler.get("Path") == root):
            host, _, port = hostport.rpartition(":")
            base = f"https://{host}" if port == "443" else f"https://{hostport}"
            print(f"base_url={shlex.quote(base)} serve_host={shlex.quote(host)}")
            sys.exit(0)
sys.exit("この環境では ~/public_html が tailscale serve で配信されていない")
PY
)" || echo "使えない"
```

- 失敗したら、この方法では見せられないとユーザーに伝える。勝手に `tailscale serve` の設定を足したり変えたりしない（他のポートを使っている設定を壊しうる）
- ホスト名は書き込まない。tailnet の名前やどの名前で公開しているかは環境ごとに違い、このリポジトリは public でもあるため、必ず実行時に `tailscale serve status --json` から取る

## 2. 一意なディレクトリに置く

ほかのセッションと同じ名前にならないよう、日付と内容の名前に乱数を付けたディレクトリを作る。名前は英小文字・数字・`-` だけにする（URL のエスケープを不要にするため）。

```bash
test -z "$(fd -H -t l . ./out)" || echo "シンボリックリンクがある。止まって確かめる"
dir=$(mktemp -d ~/public_html/"$(date +%Y%m%d)-room-viewer-XXXX")
chmod 755 "$dir"
cp -r ./out/. "$dir"/           # 入口は index.html にする
```

- HTML には、後で探すときに中身が分かる `<title>` を必ず付ける。トップページの一覧の見出しになり、検索でも本文より優先される
- CSS・画像・`.glb` などは同じディレクトリに置き、HTML からは相対パスで参照する
- **シンボリックリンクを持ち込まない**。ディレクトリの外を指すリンクは、一覧を出すサーバー経由では開けず、tailscaled の直接配信では root の権限で辿られてホームの中の任意のファイルまで配信されてしまう。
  `cp -L` で実体にしてコピーするのも不可（リンク先の中身がそのまま公開される）。元のディレクトリにリンクがあれば止まり、何を指しているか確かめて、必要なファイルだけを実体として作り直す
- 置いた後にもリンクが無いことを確かめる: `fd -H -t l . "$dir"` が何も出さないこと

## 3. 200 を確かめてから URL を渡す

```bash
url="$base_url/$(basename "$dir")/"
curl -sS -o /dev/null -w '%{http_code}\n' -H "Host: $serve_host" "http://127.0.0.1:9340/$(basename "$dir")/"
```

`$url` を直接 curl しない。Tailscale Service（svc:）として公開している場合、公開しているマシン自身からは自分の Service に届かず timeout になるため。
代わりに、serve の転送先（一覧を出すサーバー）へ、serve と同じ `Host` を付けて問い合わせる（サーバーは想定外の Host を拒否する）。

200 でなければ URL を渡さず、原因（置き場所・パーミッション・serve の設定）を調べる。
200 なら `url` をユーザーに渡す。中身が想定どおりかは、ヘッドレスブラウザでスクリーンショットを撮って確かめられる。

## 置いてはいけないもの

- **秘密情報**: トークン・API キー・`.env` の中身・個人情報・社内の機密。tailnet の中でも認証なしで見える（共有しているデバイスや、tailnet に招いた人からも見える）
- **ディレクトリの外を指すシンボリックリンク**（上記）
- 外部に公開したいもの。Funnel では出さない

## 片付け

`~/public_html` のファイルは自動では消えない。

- 自分が置いたディレクトリは、ユーザーが不要と言ったら消す
- 溜まってきたら `ls -lt ~/public_html` で一覧を見せ、消してよいかユーザーに聞いてから消す。ほかのセッションが置いたものもあるので、まとめて消さない
