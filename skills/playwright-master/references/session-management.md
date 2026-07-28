# Browser Session Management

Self-contained reference for browser session management.

Run multiple isolated browser sessions concurrently with state persistence.

## Named Browser Sessions

Use `-s` flag to isolate browser contexts:

```bash
# Browser 1: Authentication flow
playwright-cli -s=auth open app.example.com/login

# Browser 2: Public browsing (separate cookies, storage)
playwright-cli -s=public open example.com

# Commands are isolated by browser session
playwright-cli -s=auth fill e1 "user@example.com"
playwright-cli -s=public snapshot
```

Each browser session has independent cookies, LocalStorage, SessionStorage, IndexedDB, cache, browsing history, and open tabs.

## Browser Session Commands

```bash
playwright-cli list                       # list all sessions
playwright-cli close                      # stop default browser
playwright-cli -s=mysession close         # stop named browser
playwright-cli close-all                  # stop all browsers
playwright-cli kill-all                   # force kill all daemon processes
playwright-cli delete-data                # delete default browser data
playwright-cli -s=mysession delete-data   # delete named browser data
```

## Environment Variable

```bash
export PLAYWRIGHT_CLI_SESSION="mysession"
playwright-cli open example.com  # Uses "mysession" automatically
```

## Persistent Profile

```bash
playwright-cli open example.com --persistent
playwright-cli open example.com --profile=/path/to/profile
```

## Attaching to a Running Browser

```bash
# Attach to Chrome/Edge by channel
playwright-cli attach --cdp=chrome
playwright-cli attach --cdp=msedge

# Attach via CDP endpoint
playwright-cli attach --cdp=localhost:9222

# Attach via browser extension
playwright-cli attach --extension

# Detach (leaves external browser running)
playwright-cli detach
playwright-cli -s=msedge detach
```

Supported channels: `chrome`, `chrome-beta`, `chrome-dev`, `chrome-canary`, `msedge`, `msedge-beta`, `msedge-dev`, `msedge-canary`.

## Best Practices

1. Use semantic session names: `playwright-cli -s=auth-browser open example.com`.
2. Always clean up when done: `playwright-cli close-all` or `playwright-cli kill-all` for stale processes.
3. Remove old session data: `playwright-cli -s=oldsession delete-data`.
