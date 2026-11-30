---
name: fresh-branch
description: >
  origin の default ブランチ（main / develop など、リポジトリごとに違う）の最新から新しいブランチを切って switch する。
  未コミットの変更があれば何もせず止まって確認する。ブランチ名は引数で渡せば
  それを使い、無ければ作業内容から `chore/xxx` のような名前を適当に付ける。
  ユーザーが /fresh-branch と打ったときだけ使う。
disable-model-invocation: true
argument-hint: "[branch-name]"
---

# fresh-branch

「origin の default ブランチから適当な新しいブランチを作って switch して」を 1 コマンドで済ませる。
ローカルの main / develop は古いことが多いので、**必ず fetch した直後の `origin/<default>` から**切る。

引数: `$ARGUMENTS`（空なら名前は自分で決める）

## 手順

### 1. 未コミットの変更を確認する

```bash
git status --porcelain
```

出力が空でなければ、**ブランチ操作を一切せずに止まる**。変更されているファイルを示し、次のどれにするかユーザーに聞く:

- stash してから切る
- commit してから切る
- 変更を新ブランチへそのまま持ち込む（`git switch` は衝突しない限り作業ツリーの変更を持ち運べる）

勝手に stash しないのは、stash したことを忘れて変更を失ったように見える事故が起きやすいため。
untracked ファイルだけの場合も同じく確認する（ビルド成果物なのか作業中のファイルなのかは見ただけでは判断できない）。

### 2. origin を fetch して default ブランチを調べる

```bash
git fetch origin --prune
git ls-remote --symref origin HEAD | awk '/^ref:/ { sub("refs/heads/", "", $2); print $2 }'
```

`git symbolic-ref refs/remotes/origin/HEAD` を第一候補にしないのは、ローカルの `origin/HEAD` が clone 時点のまま古かったり、そもそも設定されていなかったりするため。`ls-remote --symref` はリモートの現在の default を直接聞く。
これが取れない場合（ネットワーク不調など）だけ `git symbolic-ref --short refs/remotes/origin/HEAD` にフォールバックし、それも無ければ推測で main を選ばず、ユーザーに聞く。

### 3. ブランチ名を決める

1. 引数があればそれをそのまま使う
2. 無ければ `<type>/<kebab-case の短い説明>` を付ける。type は基本 `chore`、作業内容が会話から明らかなら `feat` / `fix` / `docs` / `refactor` など
   - 例: `chore/update-deps`、`fix/login-redirect-loop`
3. 作業内容が何も分からないときは `chore/<YYYYMMDD-HHMM>`（例: `chore/20261130-1430`）

名前は後から `git branch -m` でいくらでも変えられるので、**名前を決めるためにユーザーへ質問しない**。

自分で決めた名前が既にローカルかリモートにあれば、末尾に `-2`, `-3` … を付けて空いている名前にする。
引数で渡された名前が既にある場合は、黙って別名にせず止まって報告する（既存ブランチで作業を続けたいのか、別名で作り直したいのかはユーザーにしか分からない）。

```bash
git show-ref --verify --quiet "refs/heads/<name>"         # 0 ならローカルに存在
git show-ref --verify --quiet "refs/remotes/origin/<name>" # 0 ならリモートに存在（fetch 済みなので最新）
```

### 4. 作成して switch する

```bash
git switch --no-track -c <name> origin/<default>
```

`--no-track` を付けるのは、リモート追跡ブランチから切ると upstream が `origin/<default>` に設定され、`git status` が default との差分を「ahead」と表示したり、`push.default` の設定次第では `git push` が default ブランチに向かったりするため。
最初の push は `git push -u origin HEAD` で同名のリモートブランチを upstream にする（この skill では push しない）。

### 5. 報告する

次を短く伝える:

- 作ったブランチ名
- 起点（`origin/<default>` と `git log -1 --oneline` の結果）
- 名前を自分で決めた場合は「変えるなら `git branch -m <新しい名前>`」と一言添える
