# Evidence Source for DynamicMocker

This reference is self-contained.

Verified patterns bundled in this skill:
- CLI interception: `playwright-cli route`, `playwright-cli route-list`, `playwright-cli unroute`.
- Test-level interception: `page.route()` and `route.fulfill()` with `status`, `json`, `body`, headers, and delay simulation.
- Deterministic mock intents: happy path, empty state, validation failure, unauthorized, not found, server error, latency.
- **Conditional response** — inspect `route.request().postDataJSON()` and branch `route.fulfill()` based on request body content.
- **Modify real response** — `route.fetch()` then merge JSON and re-fulfill with `route.fulfill({ response, json })`.
- **Network failure simulation** — `route.abort('internetdisconnected')` with abort options: `connectionrefused`, `timedout`, `connectionreset`, `internetdisconnected`.

## Conditional Response Pattern

```bash
playwright-cli run-code "async page => {
  await page.route('**/api/login', route => {
    const body = route.request().postDataJSON();
    if (body.username === 'admin') {
      route.fulfill({ body: JSON.stringify({ token: 'mock-token' }) });
    } else {
      route.fulfill({ status: 401, body: JSON.stringify({ error: 'Invalid' }) });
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

Operational quality anchors:
- Prefer stable semantic assertions.
- Keep tests isolated.
- Avoid `waitForTimeout()` and `networkidle` as fixes.
