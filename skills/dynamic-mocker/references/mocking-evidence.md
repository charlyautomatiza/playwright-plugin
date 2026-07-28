# Evidence Source for DynamicMocker

This reference is self-contained.

Verified patterns bundled in this skill:
- CLI interception: `playwright-cli route`, `playwright-cli route-list`, `playwright-cli unroute`.
- Test-level interception: `page.route()` and `route.fulfill()` with `status`, `json`, `body`, headers, and delay simulation.
- Deterministic mock intents: happy path, empty state, validation failure, unauthorized, not found, server error, latency.
- **Conditional response** — inspect `route.request().postDataJSON()` and branch `route.fulfill()` based on request body content.
- **Modify real response** — `route.fetch()` then merge JSON and re-fulfill with `route.fulfill({ response, json })`.
- **Network failure simulation** — `route.abort('internetdisconnected')` with abort options: `connectionrefused`, `timedout`, `connectionreset`, `internetdisconnected`.

For on-the-fly usage, prefer direct CLI when available.
If `playwright-cli` is not available, use `npx -y playwright-cli` without local project installation.

## Conditional Response Pattern

```bash
playwright-cli run-code "async page => {
  await page.route('**/api/login', async route => {
    const body = route.request().postDataJSON();
    if (body.username === 'admin') {
      await route.fulfill({ body: JSON.stringify({ token: 'mock-token' }) });
    } else {
      await route.fulfill({ status: 401, body: JSON.stringify({ error: 'Invalid' }) });
    }
  });
}"
```

## Modify Real Response Pattern

```bash
playwright-cli run-code "async page => {
  await page.route('**/api/user', async route => {
    const response = await route.fetch();
    const json = await response.json();
    json.isPremium = true;
    await route.fulfill({ response, json });
  });
}"
```

## Network Failure Simulation Pattern

```bash
playwright-cli run-code "async page => {
  await page.route('**/api/offline', route => route.abort('internetdisconnected'));
}"
```

`npx` fallback equivalents:

```bash
npx -y playwright-cli run-code "async page => { /* same snippets */ }"
```

Operational quality anchors:
- Prefer stable semantic assertions.
- Keep tests isolated.
- Avoid `waitForTimeout()` and `networkidle` as fixes.

## Exploratory Mocking Evidence (No Code)

When mocking is performed interactively (CLI-first) without creating test files, keep evidence in `docs/mocking`.

Browser policy for this mode:
- Launch browser in an external window using Playwright CLI.
- Default: Chrome (`playwright-cli open <url> --browser=chrome`).
- Fallback only if Chrome is unavailable: Chromium (`--browser=chromium`).
- Do not use embedded editor/browser tooling unless the user explicitly requests it.

### Required Output Structure

- Report file: `docs/mocking/exploratory-mocking-<flow-or-scope>-<timestamp>.md`
- Screenshots: `docs/mocking/screenshots/<flow-id>/<step-or-state>.png`

### Minimum Report Content

1. Flow simulated (brief).
2. Expected behavior under mock.
3. Observed behavior.
4. Simulated data used.
5. Embedded screenshots (Markdown images) showing at least start and final state.

### Simulated Data Table Pattern

Use a compact table so intent and payload are auditable:

| Endpoint pattern | Intent | Status | Simulated data |
|---|---|---|---|
| `**/api/login` | Unauthorized | 401 | `{ "error": "Invalid" }` |
| `**/api/patients*` | Happy path paginated | 200 | `{ "page": 1, "items": [...] }` |

### Brief Report Template

```md
# Exploratory Mocking Report - <flow> - <timestamp>

## 1. Simulated Flow
- Flow: <name>
- Target URL: <url>
- Goal: <what behavior was validated>

## 2. Mock Map
| Endpoint pattern | Intent | Status | Simulated data |
|---|---|---|---|
| <pattern> | <intent> | <status> | <payload-summary> |

## 3. Execution Summary
- Expected: <expected state>
- Observed: <observed state>
- Result: OK | Partial | Blocked

## 4. Evidence
![Start state](./screenshots/<flow-id>/start.png)
![Transition or error state](./screenshots/<flow-id>/transition-or-error.png)
![Final state](./screenshots/<flow-id>/final.png)

## 5. Notes
- Cleanup executed: <yes/no and commands>
- Risks or follow-up: <short list>
```
