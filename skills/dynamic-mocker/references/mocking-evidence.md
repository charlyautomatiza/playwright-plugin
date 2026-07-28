# Evidence Source for DynamicMocker

This reference is self-contained.

Verified patterns bundled in this skill:
- CLI interception: `playwright-cli route`, `playwright-cli route-list`, `playwright-cli unroute`.
- Test-level interception: `page.route()` and `route.fulfill()` with `status`, `json`, `body`, headers, and delay simulation.
- Deterministic mock intents: happy path, empty state, validation failure, unauthorized, not found, server error, latency.

Operational quality anchors:
- Prefer stable semantic assertions.
- Keep tests isolated.
- Avoid `waitForTimeout()` and `networkidle` as fixes.
