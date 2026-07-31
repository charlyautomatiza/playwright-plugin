---
name: dynamic-mocker
description: Use this skill whenever the user needs frontend testing without a ready backend, intent-based API stubbing, dynamic test data generation, request interception, or reproducible network scenarios with Playwright. This skill designs and implements route-level mocking using page.route and route.fulfill patterns and validates mocked behavior with Playwright tests. Trigger this skill for any request to intercept APIs, fake responses, force error states, or make flaky network behavior deterministic.
allowed-tools: Bash(npx:*) Bash(playwright-cli:*)
---

# DynamicMocker

Purpose: enable realistic frontend test scenarios when APIs are unavailable, unstable, or intentionally simulated.

## Code Modification Guardrail

- Never modify application code under test (frontend or backend source code).
- In on-the-fly mode, do not edit project code files; only generate runtime evidence artifacts.
- In test-code mode, only create or modify Playwright testing code and related testing artifacts.
- Allowed edits in test-code mode are limited to Playwright test files, test fixtures/page objects, Playwright config, and testing evidence docs.
- Do not modify product implementation files (for example: app source, backend source, infrastructure, database scripts, or business logic modules).

Evidence basis:
- [references/mocking-evidence.md](references/mocking-evidence.md)

## Inputs to Confirm

- Target endpoints or URL patterns.
- Target frontend URL to validate before browser execution.
- Optional frontend start command to use only if preflight fails.
- Intents to simulate (success, empty state, latency, 4xx, 5xx, malformed payload).
- Data volume profile (single object, paginated list, burst list).
- Determinism requirement (fixed seed or static payloads).
- Output path for exploratory evidence (default: `docs/mocking`).

## Prerequisites

This skill supports two modes with different setup requirements:

- CLI-first mocking (on-the-fly): no project dependency installation is required.
- Test-code mocking (writing Playwright tests): install Playwright test dependencies in the target project.

For test-code mocking:

```bash
npm install -D @playwright/test@latest
```

## Workflow

1. Map the user scenario to concrete intercept rules.
2. Choose scope:
- Interactive debugging via CLI route/unroute, or
- Test file implementation with page.route.
3. Implement mocks by intent.
4. For exploratory mocking without code, execute the flow and capture evidence.
5. Add assertions that prove UI behavior under mocked responses when tests are implemented.
6. Provide cleanup guidance so mocks do not leak across tests.

## Browser Execution Policy

- Before opening the browser, validate whether the target frontend is already reachable.
- If reachable, do not run any start command and proceed directly.
- If unreachable, use the frontend start command only as fallback when it is user-approved.
- Re-check readiness after startup attempt; if still unreachable, stop and report blocker evidence.
- For exploratory mocking and interactive validation, launch browser contexts with Playwright CLI in an external window.
- Default browser: Chrome (`playwright-cli open <url> --browser=chrome`).
- Fallback only when Chrome is unavailable: Chromium (`--browser=chromium`).
- Do not use embedded editor/browser tooling unless the user explicitly asks for it.

## Exploratory Mocking (No Code)

Use this mode when the goal is to simulate backend behavior and validate UI reactions without writing Playwright test files.

Required sequence:
1. Confirm the functional flow to simulate and expected UI outcomes.
2. Validate target frontend readiness first; only if not reachable, run the approved start command as fallback and re-check readiness.
3. Open target URL with Playwright CLI in external Chrome (`playwright-cli open <url> --browser=chrome`), with Chromium fallback only if needed.
4. Apply CLI mocks (`route`, `run-code`, conditional fulfill, or abort by intent).
5. Execute the UI flow and validate expected and negative states.
6. Capture screenshot evidence for start, key transition, and final/error state.
7. Write a brief report in `docs/mocking` including simulated data and embedded screenshots.

### Evidence Artifact Rules (Exploratory Mode)

- Default output root: `docs/mocking`.
- Report naming: `exploratory-mocking-<flow-or-scope>-<timestamp>.md`.
- Screenshot path: `docs/mocking/screenshots/<flow-id>/<step-or-state>.png`.
- Every executed exploratory flow must include at least one embedded screenshot in the report body.
- The report must include a compact mock map: endpoint pattern, simulated intent, and payload/status used.
- Do not place screenshots outside the chosen output root.

## CLI-First Mocking (Interactive)

If `playwright-cli` is already available, use it directly for on-the-fly mocking:

```bash
playwright-cli route "api.example.com/**" --body='{"mock":true}'
playwright-cli route "**/*.jpg" --status=404
playwright-cli route-list
playwright-cli unroute "**/*.jpg"
playwright-cli unroute
```

If `playwright-cli` is not available, use `npx` (no local project installation needed):

```bash
npx -y playwright-cli route "api.example.com/**" --body='{"mock":true}'
npx -y playwright-cli route "**/*.jpg" --status=404
npx -y playwright-cli route-list
npx -y playwright-cli unroute "**/*.jpg"
npx -y playwright-cli unroute
```

Use this path for quick discovery and debugging without adding test dependencies to the project.
When used for exploratory mocking, always finish by generating the evidence artifact in `docs/mocking`.

## Test Implementation Pattern

```ts
import { test, expect } from '@playwright/test';

test('renders paginated list with mocked backend', async ({ page }) => {
  await page.route('**/api/patients*', async route => {
    const payload = {
      page: 1,
      pageSize: 20,
      total: 120,
      items: Array.from({ length: 20 }, (_, i) => ({
        id: `P-${i + 1}`,
        name: `Patient ${i + 1}`,
      })),
    };

    await route.fulfill({
      status: 200,
      contentType: 'application/json',
      body: JSON.stringify(payload),
    });
  });

  await page.goto('/patients');
  await expect(page.getByRole('heading', { name: 'Patients' })).toBeVisible();
  await expect(page.getByRole('row')).toHaveCount(21);
});
```

## Intent Catalog

Implement one or more of these intents per endpoint:
- Happy path with valid payload.
- Empty state with valid schema.
- Partial data with optional fields omitted.
- Validation failure (400/422).
- Unauthorized or forbidden (401/403).
- Not found (404).
- Server error (500/503).
- Latency simulation using fulfill delay pattern if available in project conventions.

## Quality Rules

- Keep mocks explicit and local to the test when possible.
- Prefer semantic assertions (role-based locators) over CSS internals.
- Avoid hard sleeps and waitForTimeout.
- Verify both positive and negative UI states.
- Avoid state leakage between tests.
- Extract repeated user flows to Page Objects or fixtures instead of duplicating interaction steps.
- Keep non-trivial mock datasets in reusable data files (for example `tests/data/*.json` or typed fixture modules), not inline inside spec bodies.
- Keep shared API/domain contracts in dedicated type files (for example `tests/types/*.ts`) and import them across fixtures and specs.
- Use fixture helpers for route handlers when mocking more than one endpoint or intent.

## Deliverable

Provide:
- Mock map (patterns, intents, payload strategy).
- For exploratory mocking without code: brief report in `docs/mocking` with simulated flow summary, simulated data table, and embedded screenshots.
- For test implementation mode: implemented test snippets or files.
- Execution command (test implementation mode):
```bash
npx playwright test
```
- Notes for extending mock scenarios safely.

## Task References

| Task | Reference |
|---|---|
| Advanced route interception patterns | [references/request-mocking.md](references/request-mocking.md) |
| Role-first locator strategy and anti-patterns | [references/locators.md](references/locators.md) |
| Web-first assertions and waits | [references/assertions-waiting.md](references/assertions-waiting.md) |
| Exploratory mocking evidence template | [references/mocking-evidence.md](references/mocking-evidence.md) |
| CI config, tags, and suite structure | [references/test-suite-structure.md](references/test-suite-structure.md) |
| Session-scoped mocking with named browsers | [references/session-management.md](references/session-management.md) |
| Page Object Model for reusable flows | [references/page-object-model.md](references/page-object-model.md) |
| Trace captures for flaky or failing mocks | [references/tracing.md](references/tracing.md) |
| Plan -> generate -> heal workflow for robust tests | [references/test-generation.md](references/test-generation.md) |
| Reusable test data and shared type organization | [references/test-data-and-types.md](references/test-data-and-types.md) |
