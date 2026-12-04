---
name: playwright-cli
description: Automates browser interactions for web testing, form filling, screenshots, and data extraction. By default it attaches to a dedicated "Agent" Chrome profile over CDP instead of launching a fresh Playwright browser. Use when the user needs to navigate websites, interact with web pages, fill forms, take screenshots, test web applications, or extract information from web pages, including when Claude in Chrome is unavailable (e.g. Code Mode).
allowed-tools: Bash(playwright-cli:*), Bash(bash */yutaura-toolkit/*/skills/playwright-cli/scripts/agent-chrome.sh)
---

# Browser Automation with playwright-cli

## 既定の接続先: Agent 専用 Chrome（attach）

ブラウザ操作は **Agent 専用プロファイルの Chrome に CDP で attach する**のを既定にする。`playwright-cli open` で使い捨てのブラウザを起動するのは、下の「open を使う場面」に当てはまるときだけ。

```bash
# 1. Agent 用 Chrome を起動（起動済みなら再利用）し、CDP の URL を受け取る
#    Linux では PATH の google-chrome-stable / chromium を使い、画面が無ければ（SSH の中など）headless で起動する
endpoint=$(bash ${CLAUDE_PLUGIN_ROOT}/skills/playwright-cli/scripts/agent-chrome.sh | tail -n1)
# 2. attach する（セッション名は agent-chrome に固定）
playwright-cli -s=agent-chrome attach --cdp="$endpoint"
# 3. 以降のコマンドはすべて -s=agent-chrome を付ける
playwright-cli -s=agent-chrome tab-new https://example.com
playwright-cli -s=agent-chrome snapshot
# 4. 終わったら detach（close ではない）
playwright-cli -s=agent-chrome detach
```

- プロファイルの実体は `~/Library/Application Support/Google/Chrome-Agent`（普段使いの Chrome とは別の user-data-dir）。初回起動時に自動で作られる。ログインが必要なサイトは、ユーザーがこの Chrome のウィンドウで一度ログインすれば以後は保持される。ログイン画面に当たったら自分で認証情報を入れず、ユーザーにログインを頼む。
- 普段使いの Chrome の既定 profile を使わない理由: Chrome 136 以降、既定の user-data-dir では `--remote-debugging-port` が無視される。加えて普段のログイン状態を丸ごと Agent に渡さないため。
- **`close` / `close-all` / `kill-all` を使わない**。attach したブラウザはユーザーが開いておくもので、終了させるとユーザーのタブも消える。切り離すのは `detach`。
- ユーザーが開いているタブを勝手に操作・遷移させない。作業は `tab-new` で開いたタブで行う。
- 環境変数で上書きできる: `AGENT_CHROME_PORT`（既定 9222）、`AGENT_CHROME_PROFILE_DIR`、`AGENT_CHROME_TIMEOUT_SEC`（既定 15）。
- スクリプトが非 0 で終わったら、出力された手がかり（同じ profile が debugging port なしで開いている / port が他で使われている）をユーザーに伝える。勝手に Chrome を終了させない。

### open を使う場面

次のどれかに当てはまるときだけ `playwright-cli open` で独立したブラウザを起動する（このときは `close` で閉じてよい）。

- ユーザーが「クリーンな状態で」「ログインしていない状態で」「headless で」と明示したとき
- テスト生成・動画録画・device emulation など、Agent 用 Chrome の状態を汚したくない作業
- Agent 用 Chrome を起動できない環境（Google Chrome が入っていない、macOS 以外など）

## Quick start（open で独立したブラウザを使う場合）

```bash
# open new browser
playwright-cli open
# navigate to a page
playwright-cli goto https://playwright.dev
# interact with the page using refs from the snapshot
playwright-cli click e15
playwright-cli type "page.click"
playwright-cli press Enter
# take a screenshot (rarely used, as snapshot is more common)
playwright-cli screenshot
# close the browser
playwright-cli close
```

## Commands

### Core

```bash
playwright-cli open
# open and navigate right away
playwright-cli open https://example.com/
playwright-cli goto https://playwright.dev
playwright-cli type "search query"
playwright-cli click e3
playwright-cli dblclick e7
playwright-cli fill e5 "user@example.com"
playwright-cli drag e2 e8
playwright-cli hover e4
playwright-cli select e9 "option-value"
playwright-cli upload ./document.pdf
playwright-cli check e12
playwright-cli uncheck e12
playwright-cli snapshot
playwright-cli snapshot --filename=after-click.yaml
playwright-cli eval "document.title"
playwright-cli eval "el => el.textContent" e5
playwright-cli dialog-accept
playwright-cli dialog-accept "confirmation text"
playwright-cli dialog-dismiss
playwright-cli resize 1920 1080
playwright-cli close
```

### Navigation

```bash
playwright-cli go-back
playwright-cli go-forward
playwright-cli reload
```

### Keyboard

```bash
playwright-cli press Enter
playwright-cli press ArrowDown
playwright-cli keydown Shift
playwright-cli keyup Shift
```

### Mouse

```bash
playwright-cli mousemove 150 300
playwright-cli mousedown
playwright-cli mousedown right
playwright-cli mouseup
playwright-cli mouseup right
playwright-cli mousewheel 0 100
```

### Save as

```bash
playwright-cli screenshot
playwright-cli screenshot e5
playwright-cli screenshot --filename=page.png
playwright-cli pdf --filename=page.pdf
```

### Tabs

```bash
playwright-cli tab-list
playwright-cli tab-new
playwright-cli tab-new https://example.com/page
playwright-cli tab-close
playwright-cli tab-close 2
playwright-cli tab-select 0
```

### Storage

```bash
playwright-cli state-save
playwright-cli state-save auth.json
playwright-cli state-load auth.json

# Cookies
playwright-cli cookie-list
playwright-cli cookie-list --domain=example.com
playwright-cli cookie-get session_id
playwright-cli cookie-set session_id abc123
playwright-cli cookie-set session_id abc123 --domain=example.com --httpOnly --secure
playwright-cli cookie-delete session_id
playwright-cli cookie-clear

# LocalStorage
playwright-cli localstorage-list
playwright-cli localstorage-get theme
playwright-cli localstorage-set theme dark
playwright-cli localstorage-delete theme
playwright-cli localstorage-clear

# SessionStorage
playwright-cli sessionstorage-list
playwright-cli sessionstorage-get step
playwright-cli sessionstorage-set step 3
playwright-cli sessionstorage-delete step
playwright-cli sessionstorage-clear
```

### Network

```bash
playwright-cli route "**/*.jpg" --status=404
playwright-cli route "https://api.example.com/**" --body='{"mock": true}'
playwright-cli route-list
playwright-cli unroute "**/*.jpg"
playwright-cli unroute
```

### DevTools

```bash
playwright-cli console
playwright-cli console warning
playwright-cli network
playwright-cli run-code "async page => await page.context().grantPermissions(['geolocation'])"
playwright-cli tracing-start
playwright-cli tracing-stop
playwright-cli video-start
playwright-cli video-stop video.webm
```

## Open parameters
```bash
# Use specific browser when creating session
playwright-cli open --browser=chrome
playwright-cli open --browser=firefox
playwright-cli open --browser=webkit
playwright-cli open --browser=msedge
# Connect to browser via extension
playwright-cli open --extension

# Use persistent profile (by default profile is in-memory)
playwright-cli open --persistent
# Use persistent profile with custom directory
playwright-cli open --profile=/path/to/profile

# Start with config file
playwright-cli open --config=my-config.json

# Close the browser
playwright-cli close
# Delete user data for the default session
playwright-cli delete-data
```

## Snapshots

After each command, playwright-cli provides a snapshot of the current browser state.

```bash
> playwright-cli goto https://example.com
### Page
- Page URL: https://example.com/
- Page Title: Example Domain
### Snapshot
[Snapshot](.playwright-cli/page-2026-02-14T19-22-42-679Z.yml)
```

You can also take a snapshot on demand using `playwright-cli snapshot` command.

If `--filename` is not provided, a new snapshot file is created with a timestamp. Default to automatic file naming, use `--filename=` when artifact is a part of the workflow result.

## Browser Sessions

```bash
# create new browser session named "mysession" with persistent profile
playwright-cli -s=mysession open example.com --persistent
# same with manually specified profile directory (use when requested explicitly)
playwright-cli -s=mysession open example.com --profile=/path/to/profile
playwright-cli -s=mysession click e6
playwright-cli -s=mysession close  # stop a named browser
playwright-cli -s=mysession delete-data  # delete user data for persistent session

playwright-cli list
# Close all browsers
playwright-cli close-all
# Forcefully kill all browser processes
playwright-cli kill-all
```

## Local installation

In some cases user might want to install playwright-cli locally. If running globally available `playwright-cli` binary fails, use `npx playwright-cli` to run the commands. For example:

```bash
npx playwright-cli open https://example.com
npx playwright-cli click e1
```

## Example: Form submission

```bash
playwright-cli open https://example.com/form
playwright-cli snapshot

playwright-cli fill e1 "user@example.com"
playwright-cli fill e2 "password123"
playwright-cli click e3
playwright-cli snapshot
playwright-cli close
```

## Example: Multi-tab workflow

```bash
playwright-cli open https://example.com
playwright-cli tab-new https://example.com/other
playwright-cli tab-list
playwright-cli tab-select 0
playwright-cli snapshot
playwright-cli close
```

## Example: Debugging with DevTools

```bash
playwright-cli open https://example.com
playwright-cli click e4
playwright-cli fill e7 "test"
playwright-cli console
playwright-cli network
playwright-cli close
```

```bash
playwright-cli open https://example.com
playwright-cli tracing-start
playwright-cli click e4
playwright-cli fill e7 "test"
playwright-cli tracing-stop
playwright-cli close
```

## Specific tasks

* **Request mocking** [references/request-mocking.md](references/request-mocking.md)
* **Running Playwright code** [references/running-code.md](references/running-code.md)
* **Browser session management** [references/session-management.md](references/session-management.md)
* **Storage state (cookies, localStorage)** [references/storage-state.md](references/storage-state.md)
* **Test generation** [references/test-generation.md](references/test-generation.md)
* **Tracing** [references/tracing.md](references/tracing.md)
* **Video recording** [references/video-recording.md](references/video-recording.md)
