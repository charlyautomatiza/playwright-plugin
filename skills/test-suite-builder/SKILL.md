---
name: test-suite-builder
description: Use this skill whenever the user asks for comprehensive frontend test authoring that combines web UI, API, accessibility, and visual coverage in one coherent Playwright strategy. This skill plans, writes, and heals layered tests using proven Playwright practices for locators, assertions, mocking, POM, CI config, tagging, and test isolation. Trigger it for end-to-end test architecture decisions, layered suite design, and recovery of flaky suites.
allowed-tools: Bash(npx:*) Bash(npm:*) Bash(playwright-cli:*)
---

# TestSuiteBuilder

Purpose: produce scalable, maintainable frontend test suites that cover UI, API, accessibility, and visual behavior together.

## Suite Execution and Evidence

Resolve this skill's root and use the following checkpoints to make each suite change inspectable and repeatable. State and logs live only in `<target>/docs/testing/suite-builder/runs/<run-id>/`; `latest.json` detects an unreconciled scope and exits `3`.

1. Before finalizing coverage, call `scripts/inspect-suite-target.sh <target> <layers> [scope]`. It discovers package metadata, scripts, layout and Playwright config, creates a `running` run, and writes a capability manifest. Missing target/config exits `2` and blocks work.
2. After each generated layer, call `scripts/register-suite-change.sh <run-root> <layer> <files-json> <coverage-ids-json> <selection>`. It writes the coverage matrix and rejects out-of-scope files with exit `1`.
3. Before testing generated code, call `scripts/check-generated-suite.sh <run-root>`. It executes only discovered package scripts and records log/exit-code attempts; failure exits `1` and moves the run to `failed`.
4. In the execution loop and final gate, call `scripts/run-affected-suite.sh <run-root> <affected-selection>`. It runs the explicit narrow selection, rejects zero-test execution, and only transitions to `verified` on exit `0`.
5. On a quality or test failure, call `scripts/diagnose-suite-failure.sh <run-root> <command-name>` before editing. It preserves the command evidence and writes an exact retry action.

All scripts use `0` for completion, `1` verification failure, `2` missing readiness/input, `3` stale state, `4` cleanup failure, and `5` invalid usage/state. Non-zero gates block delivery; after verified handoff, set the record to `complete` rather than overwriting failed runs.

## Session continuity and execution discipline

Maintain a lightweight coverage ledger in the suite output area, for example `docs/testing/progress.md` or a project-local progress file next to the generated specs. Record which layers are planned, implemented, currently failing, and still pending review. This is not a generic status doc; it is the working memory for the suite as it evolves across sessions.

The orchestration order stays explicit in the workflow, but the intent is to keep the suite stable and inspectable: inspect the app, plan the layer coverage, generate the right tests, heal failures with real evidence, and then confirm the chosen layer with a real Playwright run before closing the task.

The completion gate is operational: before declaring success, run the relevant Playwright command for the affected layer or spec, capture the real result, and keep it in the deliverable. A filtered execution such as `npx playwright test --grep @smoke` is acceptable when it matches the task scope; an unrun or skipped verification step is not completion.

Keep the scope crisp: coverage must be explicit, test-only changes remain in the allowed edit set, product implementation files stay untouched, and every run ends with a clear summary of the next risk or follow-up item. No product source code is changed.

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

1. Plan coverage by risk and business criticality.
2. Generate tests flow-by-flow using real browser actions before finalizing code.
3. Compose six layers:
- Web UI behavior tests.
- API interaction and mocking tests.
- Accessibility tests with axe-core.
- Visual regression tests with toHaveScreenshot.
- Performance baseline checks (Core Web Vitals metrics).
- Security boundary checks (XSS resistance, auth session expiry).
4. Apply healing loop for failures using snapshot, console, request diagnostics, and tracing.
5. Deliver suite summary and execution commands.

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
- Keep Page Objects under tests/pages.
- Keep non-trivial fixture data outside spec files using typed TypeScript modules (`tests/data/*.ts` with `as const` or named exports), never JSON.
- Keep reusable domain/API types in dedicated files (for example `tests/types/*.ts`) and import them from fixtures/specs.
- Inline local types and large inline payloads are not acceptable when tests are expected to scale or be reused.
- Add the quality baseline to every generated suite: [references/test-quality-baseline.md](references/test-quality-baseline.md).
- Before finalizing or healing a suite, inspect existing target artifacts in `tests/pages/**`, `tests/fixtures/**`, `tests/types/**`, and `tests/data/**` to avoid duplicating auth, fixtures, or mocks.

Recommended layout:

```text
tests/
  pages/
  components/
  fixtures/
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
- screenshot: only-on-failure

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
1. Reproduce with debug CLI.
2. Inspect page state with snapshot.
3. Start tracing before reproducing the failure for full DOM and network capture.
4. Inspect browser logs and requests.
5. Fix locator, assertion, or test data.
6. If behavior changed intentionally, confirm with user before changing plan/spec.
7. If bug is confirmed and test is correct, use `test.fixme(...)` with a ticket reference, date, and follow-up owner and keep the issue explicit in project evidence. Do not leave duplicated coverage or silent suppression.

## Deliverable

Provide:
- Coverage matrix (UI, API, a11y, visual, performance, security).
- Implemented spec files and supporting fixtures/pages.
- Run commands and tags used.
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
