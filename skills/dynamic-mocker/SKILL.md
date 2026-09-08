---
name: dynamic-mocker
description: Use this skill whenever the user needs frontend testing without a ready backend, intent-based API stubbing, dynamic test data generation, request interception, or reproducible network scenarios with Playwright. This skill designs and implements route-level mocking using page.route and route.fulfill patterns and validates mocked behavior with Playwright tests. Trigger this skill for any request to intercept APIs, fake responses, force error states, or make flaky network behavior deterministic.
allowed-tools: Bash(npx:*) Bash(playwright-cli:*)
---

# DynamicMocker

Purpose: enable realistic frontend test scenarios when APIs are unavailable, unstable, or intentionally simulated.

## Plan Gate (mandatory)

Before preparing a new scope, call `scripts/resolve-plan-continuity.sh <target> <scope>`. Exit `3` reports an open plan and requires an explicit resume, discard, or supersede decision. Plans live under `docs/mocking/plans/<YYYYMMDD-HHMMSS>-<scope>/` as `plan.json` and `plan.md`; runs link them with `plan_ref`.

Before creating or modifying any mock scenario file, the skill must present the plan to the user and wait for explicit approval:

```md
## Mocking Plan
- Target Scope: <name of flow or component, e.g. Notification Center multi-role>
- Endpoints to Intercept:
  * `POST /api/v1/auth/login` -> 200 (Success by role), 401 (Invalid creds)
  * `GET /api/v1/notifications` -> 200 (12 typed items), 400/401/403/500/503 (Resilience), Network Abort
  * `PATCH /api/v1/notifications/read-all` -> 200 (Success), 500 (UI fallback)
- Data Strategy:
  * Static typed mocks (`as const`) under `tests/data/notifications.mock.ts`
  * Error scenarios under `tests/data/backend-error-scenarios.mock.ts`
- Fixture & Architecture:
  * `NotificationApi` fixture with synchronous rule registration in memory (`mockLogin`, `mockNotifications`)
  * Fail-loud fallback with 501 status for unmocked endpoints
- Proposed Files (English kebab-case only):
  * `tests/specs/notification-center-mock-scenarios.spec.ts`
  * `tests/fixtures/notification-api.fixture.ts`
  * `tests/types/notification.types.ts`
- Route Isolation & Cleanup Strategy:
  * Per-test Playwright context (routes released automatically)
- Visual Verification Target:
  * Screenshot of notification panel in Med_Capital state after badge stabilization and complete rendering
- Open Questions / Assumptions: <list or none>
```

Rules:
- Call `scripts/prepare-mock-plan.sh <target> <plan-id> <scope> <endpoints-json> <data-strategy>` to prepare.
- Wait for explicit user approval before proceeding; the run stays `planned` until approved.
- Call `scripts/approve-mock-plan.sh <run-root>` to record approval.
- If the user rejects the plan, return to inspection; do not retry with a cosmetic re-plan.
- The run remains `planned` until approval; approval and completion update both the machine plan and its Markdown document.
- All mock filenames must use English words in kebab-case. Non-English names block file creation.

## Scenario Control and Proof

Run these local scripts from the resolved skill root so a simulated response remains attributable to one scenario, one observed request, and one cleanup outcome. State persists only under `<target>/docs/mocking/runs/<run-id>`. After inputs are confirmed, call `validate-mock-scenario.sh <target> <scope> <pattern> <intent> <cli|code> <cleanup-strategy>`; missing/safe-invalid inputs block with `2`/`5`, and stale state exits `3`. During exercise call `capture-mock-exercise.sh <run-root> <request-evidence> <ui-evidence>`; both evidence files must be current-run artifacts. In code mode call `check-mock-code.sh <run-root>` after edits. For test-code verification call `run-affected-suite.sh <run-root> <affected-selection>`; it must run without a reporter override and reject a missing or stale `<target>/playwright-report/index.html`. Before reporting call `verify-mock-outcome.sh <run-root>`; no route hit or UI evidence exits `1`. Always call `cleanup-mock-session.sh <run-root> <route-unroute-or-isolation-proof>`; cleanup failure exits `4`, otherwise it transitions to `verified`. Before `complete`, call `complete-mock-session.sh <run-root> <files-json> confirmed`; it runs the git persistence checkpoint and requires report-review confirmation. On failure call `diagnose-mock-failure.sh <run-root>` to preserve the scenario and write the exact retry action. Exit codes are `0` continue, `1` domain failure, `2` missing readiness/input, `3` stale state, `4` cleanup failure, `5` invalid usage/state; every non-zero gate blocks completion.

## Visual Settling Policy (UI Stabilization Before Capture)

Before any screenshot or visual validation in a mocked flow:
1. Wait for the mocked component (e.g. error toast, notification badge) to become visible: `await expect(notificationCenter.panel).toBeVisible()`
2. Wait for data stabilization: `await expect(notificationCenter.items()).toHaveCount(expectedCount)`
3. Wait for CSS transitions to complete: `await page.evaluate(() => document.fonts.ready)`
4. Only then capture the screenshot or perform visual assertions.

Fail-loud on timeout; do not suppress wait errors. Unstable visual state is evidence of a deeper issue and must be diagnosed, not hidden.

## HTML Report Freshness Gate

Before completing a mock scenario:
1. Validate that `playwright-report/index.html` exists and is fresh (mtime after run start).
2. Ask the user: *"I've verified that the HTML report with all visual evidence and traces is fresh and ready. Would you like me to open it interactively now?"*
3. If the user confirms, **open the report directly** in the environment (or browser) without requiring the user to run a command manually.
4. Clean up the background report server when done.

## Tooling Policy: playwright-cli first

- Use `playwright-cli` for browser interaction and route setup during exploration.
- Reserve `npx` for package-managed runner commands such as `npx playwright test` or project-local diagnostics.
- Never treat `npx -y playwright-cli ...` as the default path when a browser session already exists and `playwright-cli` is available.

## Conceptual Visual Review

Every mocked flow must be reviewed for sense, not only for the network contract. Check whether the page still renders the intended state, whether labels or banners are duplicated, whether destructive states are visually clear, and whether the final screen matches the mocked business intent rather than a stale or hidden state.

This is an agent-executed guardrail, not a request to create visual tests or code-level assertions. Do not add screenshot assertions, visual specs, or `expect` calls for this review unless the user explicitly requests visual test implementation. It complements request/response verification by closing the loop on the rendered UX. A visual mismatch is not a reason to remove the scenario; record it as a `product-defect` with evidence.

The final check should confirm that the mocked data produced the expected visible outcome and that the user would recognize that state as valid in the actual product.

## Mock Effectiveness Verification

- A mock only counts as valid when both the request evidence and the visible UI state match the simulated intent.
- Check the request path and response payload, then confirm that the product renders the mocked behavior rather than seed or cached data.
- If the route is not hit, document the issue as a mock-effectiveness failure and do not hide it behind a broader assertion.
- `WON'T: Delete, rename, or empty a test to make the suite pass.`

## Session state and cleanup discipline

Keep the persisted mock plan and run state as the ledger for endpoint pattern, simulated intent, current status, and cleanup. Do not create a second `progress.md` source of truth.

The implementation order remains goal-driven: confirm the intent, choose the path (CLI-first or test-code), apply the route interception, verify the resulting UI behavior, and document the outcome. The conversation should capture not only the mock payload but also the exact user-visible state the mock is meant to validate.

If a verified exploratory handoff exists, it may be used as secondary context before designing fixtures or mocks, but only after the current target app and network behavior are inspected again. The handoff cannot substitute for live route analysis, current Playwright config, or the mock validation itself. A discarded or stale handoff is ignored without blocking the mock workflow.

### Optional exploratory handoff

`inspect-exploration-handoff.sh <target-project> [scope]` is a read-only check for a terminal exploratory run with a valid, same-project handoff and existing in-run artifacts. It returns `used`, `not_found`, `ignored`, or `partially_used` and never mutates the producer evidence. Use it only to prime the mock plan; the actual network patterns still come from the current app under test.

The success gate is execution-based: the mock only counts as valid once the relevant Playwright run or CLI validation proves the UI behavior under that response. Record the actual command result and keep it in the report. An unchecked mock is just a hypothesis, not a delivered scenario.

Stay within the intended scope: mocked routes, simulated intents, and UI validation only; no product code changes, explicit cleanup guidance for each scenario, and a final report that tells the next session what is already validated and what remains open. No product source code is changed.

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

1. Confirm whether the user explicitly requested mocking; if not, default to real data and do not intercept the network.
2. Map the user scenario to concrete intercept rules only after approval.
3. Choose scope:
- Interactive debugging via CLI route/unroute, or
- Test file implementation with page.route.
4. Implement mocks by intent.
  - Keep new test filenames in English kebab-case; correct the proposed name before creating the file.
5. For exploratory mocking without code, execute the flow and capture evidence.
6. Add assertions that prove UI behavior under mocked responses when tests are implemented.
7. Provide cleanup guidance so mocks do not leak across tests.

## Data Strategy

- Default is real application data. Do not intercept network requests unless the user explicitly requested mocking for that scenario.
- If a mock is required, document why the real path is not feasible and why the mocked path is the minimum necessary contract under test.
- Never mock authentication or primary domain endpoints just to make a scenario deterministic.
- A scenario whose subject under test is fully mocked provides no product signal — do not ship it.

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

Never invoke `npx playwright test` with `--reporter=<single-value>` because it replaces the project's reporter configuration and can discard HTML output. Omit the flag and let the target config produce the list and HTML reporters. Any ad-hoc evidence script must receive `run-root` as a positional argument (`process.argv[2]`), never from a shell variable that was not exported. Before writing, reject any resolved path containing the literal `undefined` with exit `5`.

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
- Keep non-trivial mock datasets in reusable data files (for example `tests/data/*.ts` with `as const` exports), not inline inside spec bodies.
- Keep shared API/domain contracts in dedicated type files (for example `tests/types/*.ts`) and import them across fixtures and specs.
- Use fixture helpers for route handlers when mocking more than one endpoint or intent.
- Add the quality baseline to every generated suite: [references/test-quality-baseline.md](references/test-quality-baseline.md).
- Before finalizing or healing a suite, inspect existing target artifacts in `tests/pages/**`, `tests/fixtures/**`, `tests/types/**`, and `tests/data/**` to avoid duplicated auth, fixtures, or mocks.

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
| Test quality baseline for generated suites | [references/test-quality-baseline.md](references/test-quality-baseline.md) |
