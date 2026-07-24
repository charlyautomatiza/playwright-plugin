# Browser Session Management

> Source: `skills/playwright-cli/references/session-management.md` (microsoft/playwright-cli)

Run multiple isolated browser sessions concurrently with state persistence.

## Named Browser Sessions

Use `-s` flag to isolate browser contexts:

```bash
# Browser 1: Authentication flow
playwright-cli -s=auth open https://app.example.com/login

# Browser 2: Public browsing (separate cookies, storage)
playwright-cli -s=public open https://example.com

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
playwright-cli open https://example.com --persistent
playwright-cli open https://example.com --profile=/path/to/profile
```

## Attaching to a Running Browser

```bash
# Attach to Chrome/Edge by channel
playwright-cli attach --cdp=chrome
playwright-cli attach --cdp=msedge

# Attach via CDP endpoint
playwright-cli attach --cdp=http://localhost:9222

# Attach via browser extension
playwright-cli attach --extension

# Detach (leaves external browser running)
playwright-cli detach
playwright-cli -s=msedge detach
```

Supported channels: `chrome`, `chrome-beta`, `chrome-dev`, `chrome-canary`, `msedge`, `msedge-beta`, `msedge-dev`, `msedge-canary`.

## Best Practices

1. Nombrar las sesiones semánticamente: `playwright-cli -s=github-auth open https://github.com`.
2. Siempre limpiar al terminar: `playwright-cli close-all` o `playwright-cli kill-all` si hay procesos zombie.
3. Eliminar datos de sesiones antiguas: `playwright-cli -s=oldsession delete-data`.
