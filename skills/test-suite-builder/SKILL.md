---
name: test-suite-builder
description: Use this skill whenever the user asks for comprehensive frontend test authoring that combines web UI, API, accessibility, and visual coverage in one coherent Playwright strategy. This skill plans, writes, and heals layered tests using proven Playwright practices for locators, assertions, mocking, POM, CI config, tagging, and test isolation. Trigger it for end-to-end test architecture decisions, layered suite design, and recovery of flaky suites.
allowed-tools: Bash(npx:*) Bash(npm:*) Bash(playwright-cli:*)
---

# TestSuiteBuilder

Purpose: produce scalable, maintainable frontend test suites that cover UI, API, accessibility, and visual behavior together.

## Suite Execution and Evidence

Before a new plan, call `scripts/resolve-plan-continuity.sh <target> <scope>`. Exit `3` reports an open plan and requires an explicit resume, discard, or supersede decision. Plans live under `docs/testing/suite-builder/plans/<YYYYMMDD-HHMMSS>-<scope>/` as `plan.json` and `plan.md`; run `state.json` stores only `plan_ref`.

Resolve this skill's root and use the following checkpoints to make each suite change inspectable and repeatable. State and logs live only in `<target>/docs/testing/suite-builder/runs/<run-id>/`; `latest.json` detects an unreconciled scope and exits `3`.

1. Before any file creation or modification, call `scripts/prepare-suite-plan.sh <target> <plan-id> <scope> <layers-json> <data-strategy>` and wait for explicit human approval. The run remains `planned` until the external plan is approved; an unapproved plan is blocked with exit `2`.
2. After approval, call `scripts/inspect-suite-target.sh <target> <layers> [scope]`. It discovers package metadata, scripts, layout and Playwright config, creates a `planned`/`approved` run, and writes a capability manifest. Missing target/config exits `2` and blocks work.
3. After each generated layer, call `scripts/register-suite-change.sh <run-root> <layer> <files-json> <coverage-ids-json> <selection>`. It writes the coverage matrix and rejects out-of-scope files with exit `1`.
3-bis. Before testing generated code, call `scripts/audit-generated-suite.sh <run-root>`. It fails with exit `1` when a layer is duplicated, a mock leaks into `tests/pages`, credentials are inlined, accessibility filters drop `serious`, snapshot updates are unapproved, or the code contains layers not in the approved plan.
4. Then call `scripts/check-generated-suite.sh <run-root>`. It executes only discovered package scripts and records log/exit-code attempts; failure exits `1` and moves the run to `failed`.
5. In the execution loop and final gate, call `scripts/run-affected-suite.sh <run-root> <affected-selection>`. It runs the explicit narrow selection without a `--reporter` override, generates the standard Playwright HTML report under `<target>/playwright-report/index.html`, rejects stale or zero-test execution, and only transitions to `verified` on exit `0`.
6. On a quality or test failure, call `scripts/diagnose-suite-failure.sh <run-root> <command-name>` before editing. It preserves the command evidence, includes the HTML report path when present, and writes an exact retry action.
7. Before marking a verified run complete, call `scripts/complete-suite-run.sh <run-root> confirmed`. Without `confirmed`, the script prints the report-opening question and exits `2`; with it, the script runs the git persistence checkpoint and transitions the run to `complete`.

All scripts use `0` for completion, `1` verification failure, `2` missing readiness/input, `3` stale state, `4` cleanup failure, and `5` invalid usage/state. Non-zero gates block delivery; after verified handoff, set the record to `complete` rather than overwriting failed runs.

## Plan Gate (mandatory)

The first output of this skill is always a proposal, never code. The skill must wait for explicit acceptance before creating or editing any file under `tests/**`, `pages/**`, `fixtures/**`, `mocks/**`, or `data/**`.

```md
## Suite Plan
- Flow(s): <flows and criticality>
- Layers proposed: <ui | api | a11y | visual | performance | security> (+ reason for each)
- Layers excluded: <list + reason>
- Data strategy: real-data (default) | mocked (only if user requested it) + endpoints affected
- Files to create/modify: <exact file paths>
- Open questions: <list or "none">
```

Rules:
- If the user does not approve the plan, the run stays `planned` and no files are written.
- Rejection returns the skill to inspection; it does not turn into a cosmetic re-plan.
- `visual` and `a11y` are optional layers, not forced bundles.
- Before creating a file under `tests/**`, verify that its proposed name uses English words in kebab-case. A non-English name blocks creation and must be corrected in this plan before any file is written.

## Tooling Policy: playwright-cli first

- Use `playwright-cli` for live browser inspection, flow discovery, and routing decisions before writing code.
- Use `npx` only for package-managed runner steps like `npx playwright test`, never as a browser automation replacement.
- If a selector collides, do not soften the assertion with `.first()`. Scope the locator to the correct landmark, section, or accessible container.

## Conceptual Visual Review

Every run must be reviewed for sense, not only logic or assertions. Check for duplicated labels, truncation, accidental overlap, missing error banners, unstable state transitions, and layout drift that a snapshot or test result alone may not contextualize.

This is an agent-executed guardrail, not a request to add a visual layer to the suite. Do not generate visual test files, screenshot assertions, or code-level `expect` calls for this review unless the user explicitly requests visual test implementation. It complements the main validation flow as a final sanity pass before closing the task. A visual issue is not a reason to remove the scenario; record it as a `product-defect` with evidence.

Use the live rendered page and the final evidence artifacts to confirm that the UI still matches the intended business behavior and user-facing contract.

## Visual Settling Policy (UI Stabilization Before Assertions)

When executing test layers that interact with UI:
1. Wait for the page to reach stable state: `await page.waitForLoadState('domcontentloaded')`
2. Wait for critical content to become visible: `await expect(page.locator('[role="main"]')).toBeVisible()`
3. For dynamic content, wait for data to load: `await expect(page.locator('.item-list')).toHaveCount(expectedCount)`
4. Allow CSS transitions to complete: `await page.evaluate(() => document.fonts.ready)`
5. Only then run assertions and visual snapshots.

This ensures that tests capture the final, stable rendering and do not race against incomplete DOM updates or pending animations.

## HTML Report Freshness Gate

Before completing a suite run:
1. Validate that `playwright-report/index.html` exists and is fresh (mtime after run start).
2. Ask the user: *"I've completed the test suite execution and verified the HTML report with all traces and artifacts. Would you like me to open the interactive report now?"*
3. If confirmed, open the report directly in the environment without requiring a manual command.
4. Clean up background processes when done.

## Forbidden Anti-Patterns

- `page.getByText('X').first()` or any `.first()` patch to hide style or strict-mode issues.
- `WON'T: Delete, rename, or empty a test to make the suite pass.`
- Ambiguous text-only selectors when a role or label is available.
- Passing a suite by deleting a red case instead of recording a `test-defect`, `product-defect`, or `environment-defect` outcome.

## Session continuity and execution discipline

Maintain the persisted suite plan and run state as the coverage ledger. Record which layers are planned, implemented, currently failing, and pending review in `plan.json`/`plan.md`; do not create a contradictory `progress.md` source of truth.

Before planning or writing tests, optionally inspect a verified exploratory handoff generated by `exploratory-testgen`. This handoff is secondary context only: it can accelerate discovery but never replaces the current project state, live app inspection, or the skill's own verification. The rule is simple: use it as a hint, then confirm the actual target code and behavior before relying on any observation from it.

The orchestration order stays explicit in the workflow, but the intent is to keep the suite stable and inspectable: inspect the app, optionally reconcile with a verified handoff, plan the layer coverage, generate the right tests, heal failures with real evidence, and then confirm the chosen layer with a real Playwright run before closing the task.

The completion gate is operational: before declaring success, run the relevant Playwright command for the affected layer or spec, capture the real result, and keep it in the deliverable. A filtered execution such as `npx playwright test --grep @smoke` is acceptable when it matches the task scope; an unrun or skipped verification step is not completion.

Keep the scope crisp: coverage must be explicit, test-only changes remain in the allowed edit set, product implementation files stay untouched, and every run ends with a clear summary of the next risk or follow-up item. No product source code is changed.

### Optional exploratory handoff contract

`inspect-exploration-handoff.sh <target-project> [scope]` is a local read-only check for `docs/testing/latest.json` and the matching `runs/<run-id>/handoff.json`. It accepts only a `verified` or `complete` exploratory run whose state and handoff target the same project, validates the complete flow shape and declared artifacts, filters by requested scope when present, and stops with exit `0` even when the evidence is absent or discarded. The script never edits the producer artifacts; it only reports `used`, `not_found`, `ignored`, or `partially_used` and the accepted flow IDs.

Use the result as follows:
- `used`: the handoff is valid and relevant; keep it as secondary context.
- `not_found`: continue normally without handoff reuse.
- `ignored`: the evidence was present but invalid, stale, mismatched, or irrelevant; continue with fresh project inspection.
- `partially_used`: some flows were valid but the requested scope did not match; keep only the compatible subset and re-check the target app before planning tests.

The source-of-truth hierarchy stays: current project code and runtime behavior > this skill's own verification > optional exploratory handoff as secondary evidence.

## Code Modification Guardrail

- Never modify application code under test (frontend or backend source code).
- In on-the-fly mode, do not edit project code files; only generate runtime evidence artifacts.
- In test-code mode, only create or modify Playwright testing code and related testing artifacts.
- Allowed edits in test-code mode are limited to Playwright test files, test fixtures/page objects, Playwright config, and testing evidence docs.
- Do not modify product implementation files (for example: app source, backend source, infrastructure, database scripts, or business logic modules).

Evidence basis:
- [references/orchestration-evidence.md](references/orchestration-evidence.md)

## Required Inputs

- Base URL and environment matrix.
- Priority workflows and business criticality.
- Existing fixtures/pages/components structure, if any.
- CI expectations for retries, tracing, and parallelism.
- Target frontend URL to validate before browser execution.
- Optional frontend start command to use only if preflight fails.

## Orchestration Workflow

1. Produce the plan gate and wait for explicit approval.
2. Plan coverage by risk and business criticality.
3. Generate tests flow-by-flow using real browser actions before finalizing code.
4. Compose layers as a negotiated menu, not a mandatory bundle:
- Web UI behavior tests (default when the user does not specify other layers).
- API interaction and mocking tests only when a scenario explicitly requires it.
- Accessibility tests with axe-core only when requested or approved.
- Visual regression tests with toHaveScreenshot only when the user accepts the baseline policy.
- Performance baseline checks only when requested.
- Security boundary checks only when requested.
5. Apply healing loop for failures using snapshot, console, request diagnostics, and tracing.
6. Deliver suite summary, exact commands, and the HTML evidence path.

## Browser Execution Policy

- Before opening the browser, validate whether the target frontend is already reachable.
- If reachable, do not run any start command and proceed directly.
- If unreachable, use the frontend start command only as fallback when it is user-approved.
- Re-check readiness after startup attempt; if still unreachable, stop and report blocker evidence.
- For discovery, interactive triage, and flow validation, launch browser contexts through Playwright CLI in an external window.
- Default browser: Chrome (`playwright-cli open <url> --browser=chrome`).
- Fallback only when Chrome is unavailable: Chromium (`--browser=chromium`).
- Do not use embedded editor/browser tooling unless the user explicitly asks for it.

## Architecture Rules

- Use English for spec, page object, component, fixture, and helper names.
- Prefer one scenario per spec file in English kebab-case names.
- Keep tests independent.
- Use test.describe for logical grouping.
- Use shared fixtures where available.
- Always generate Page Object Model abstractions for repeated flows and selectors.
- Keep Page Objects under `tests/pages`.
- Keep non-trivial fixture data outside spec files using typed TypeScript modules (`tests/data/*.ts` with `as const` or named exports), never JSON.
- Keep reusable domain/API types in dedicated files (for example `tests/types/*.ts`) and import them from fixtures/specs.
- Inline local types and large inline payloads are not acceptable when tests are expected to scale or be reused.
- Add the quality baseline to every generated suite: [references/test-quality-baseline.md](references/test-quality-baseline.md).
- Before finalizing or healing a suite, inspect existing target artifacts in `tests/pages/**`, `tests/fixtures/**`, `tests/types/**`, `tests/mocks/**`, and `tests/data/**` to avoid duplicating auth, fixtures, or mocks.
- Never inline credentials, base URLs, or tenant identifiers; use environment variables or storage-state fixtures instead.

## Data Strategy

- Default is real application data. Do not intercept network requests unless the user explicitly requested mocking for that scenario.
- Mocking is allowed only for impossible-to-produce states (for example 5xx, timeouts, feature flags) and must be listed in the approved plan.
- Never mock authentication or primary domain endpoints just to make a scenario deterministic.
- A scenario whose subject under test is fully mocked provides no product signal — do not ship it.

## Layer Responsibilities

| Artifact | Can contain | Forbidden |
|---|---|---|
| `tests/pages/**` | locators, UI actions, navigation | `page.route`, `expect`, credentials, domain data |
| `tests/fixtures/**` | Playwright fixtures, auth/storage-state setup, mock activation | locators, business assertions |
| `tests/mocks/**` | network handlers grouped by endpoint/scenario | locators, credentials |
| `tests/data/**` | typed datasets as `as const` | logic |
| `tests/types/**` | shared domain types | values |
| `tests/specs/**` | scenarios and assertions | inline payloads, direct `page.route` |

Recommended layout:

```text
tests/
  pages/
  components/
  fixtures/
  mocks/
  data/
  types/
  specs/
```

Reference: [references/page-object-model.md](references/page-object-model.md)

## Locator and Assertion Rules

Locator preference order:
1. getByRole
2. getByLabel / getByPlaceholder
3. getByText / getByTitle
4. getByTestId
5. css/xpath as last resort

Assertion rules:
- Use web-first assertions.
- Avoid waitForTimeout and networkidle as fixes.
- Use expect.poll or toPass for valid polling scenarios.

## Layer Patterns

### Web UI

```ts
await page.goto('/transfers');
await page.getByRole('button', { name: 'New Transfer' }).click();
await expect(page.getByRole('heading', { name: 'Create Transfer' })).toBeVisible();
```

### API / Mocking

```ts
await page.route('**/api/transfers*', async route => {
  await route.fulfill({
    status: 200,
    contentType: 'application/json',
    body: JSON.stringify({ items: [], total: 0 }),
  });
});
```

### Accessibility

```ts
const axe = await new AxeBuilder({ page }).analyze();
expect(axe.violations.filter(v => v.impact === 'serious' || v.impact === 'critical')).toEqual([]);
```

### Visual

```ts
await expect(page).toHaveScreenshot('transfers-dashboard.png', { fullPage: true });
```

### Performance

```ts
import { performanceBudgets } from '../config/performance-budgets';

const timing = await page.evaluate(() => {
  const nav = performance.getEntriesByType('navigation')[0] as PerformanceNavigationTiming;
  return {
    ttfb: nav.responseStart - nav.requestStart,
    domContentLoaded: nav.domContentLoadedEventEnd - nav.startTime,
    loadComplete: nav.loadEventEnd - nav.startTime,
  };
});

expect(timing.ttfb).toBeLessThan(performanceBudgets.ttfbMs);
```

### Security

```ts
const payload = '<script>alert("xss")</script>';
await page.goto(`/search?q=${encodeURIComponent(payload)}`);
await expect(page.getByText(payload, { exact: true })).toBeVisible();
await expect(page.locator('script')).toHaveCount(0);
```

## CI-Focused Defaults

Use config guidance aligned with bundled evidence references:
- fullyParallel: true
- forbidOnly: !!process.env.CI
- retries: process.env.CI ? 2 : 0
- trace: on-first-retry
- screenshot: process.env.CI ? 'only-on-failure' : 'on'

Reference: [references/test-suite-structure.md](references/test-suite-structure.md)

## Tagging Model

Use exactly one layer tag and at most one priority tag:
- @smoke | @critical
- @e2e | @api | @a11y | @visual | @performance | @security

Run by tag:

```bash
npx playwright test --grep @smoke
npx playwright test --grep @a11y
npx playwright test --grep @visual
```

## Healing Protocol

When a test fails:
1. Reproduce with debug CLI and record the failing command.
2. Classify the failure: test defect vs product defect.
3. Inspect page state with snapshot and current DOM.
4. Start tracing before reproducing the failure for full DOM and network capture.
5. Inspect browser logs and requests.
6. Only a test defect allows editing the test or fixture; a product defect is not converted into a green assertion.
7. If a product bug is confirmed and the test is correct, use `test.fixme(...)` with a ticket reference, date, and follow-up owner and keep the issue explicit in project evidence.
8. Never relax a11y, visual, or performance thresholds to make a run green; changes to thresholds require explicit user approval.

## Execution Evidence

Every execution of this skill must generate the standard Playwright HTML report, including intermediate runs in the healing loop and failed runs. The report is generated under `<target>/playwright-report/index.html` and is never opened automatically. The reporter runs with `open: 'never'`. Never invoke `npx playwright test` with a single `--reporter` value because that replaces the config and can discard HTML reporting; omit the flag and use the configured reporters. The runner compares the report mtime with the execution start before accepting evidence, then prints the absolute report path, result summary, and: "Do you want to open the HTML report?"

The task is not complete until the summary includes:
- the HTML report path,
- the exact test command,
- the result summary,
- and an explicit offer to open the report only after user confirmation.

Before declaring `complete`, run `scripts/complete-suite-run.sh <run-root> confirmed`. It verifies `git status --porcelain -- <declared files>` and blocks completion when the generated files are not persisted in the target working tree.

If the project does not already include HTML reporting, propose and, only after approval, apply:

```ts
reporter: [['list'], ['html', { open: 'never' }]],
use: {
  screenshot: process.env.CI ? 'only-on-failure' : 'on',
  trace: 'on-first-retry',
  video: 'retain-on-failure',
},
```

## Deliverable

Provide:
- Coverage matrix (UI, API, a11y, visual, performance, security).
- Implemented spec files and supporting fixtures/pages.
- Run commands and tags used.
- HTML report path under `playwright-report/index.html`.
- Explicit offer to open the report only after user confirmation.
- Open risks and recommended next improvements.

## Task References

| Task | Reference |
|---|---|
| Page Object Model and fixtures | [references/page-object-model.md](references/page-object-model.md) |
| Locator strategy and anti-patterns | [references/locators.md](references/locators.md) |
| Web-first assertions and waits | [references/assertions-waiting.md](references/assertions-waiting.md) |
| Deterministic route mocking patterns | [references/request-mocking.md](references/request-mocking.md) |
| Plan -> generate -> heal workflow for robust tests | [references/test-generation.md](references/test-generation.md) |
| Suite config, tags, and directory structure | [references/test-suite-structure.md](references/test-suite-structure.md) |
| Performance baseline checks | [references/performance-testing.md](references/performance-testing.md) |
| Security boundary checks | [references/security-testing.md](references/security-testing.md) |
| Trace captures for failure debugging | [references/tracing.md](references/tracing.md) |
| Video recording for demos and documentation | [references/video-recording.md](references/video-recording.md) |
| Reusable test data and shared type organization | [references/test-data-and-types.md](references/test-data-and-types.md) |
| Test quality baseline for generated suites | [references/test-quality-baseline.md](references/test-quality-baseline.md) |
