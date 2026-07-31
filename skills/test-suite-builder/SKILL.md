---
name: test-suite-builder
description: Use this skill whenever the user asks for comprehensive frontend test authoring that combines web UI, API, accessibility, and visual coverage in one coherent Playwright strategy. This skill plans, writes, and heals layered tests using proven Playwright practices for locators, assertions, mocking, POM, CI config, tagging, and test isolation. Trigger it for end-to-end test architecture decisions, layered suite design, and recovery of flaky suites.
allowed-tools: Bash(npx:*) Bash(npm:*) Bash(playwright-cli:*)
---

# TestSuiteBuilder

Purpose: produce scalable, maintainable frontend test suites that cover UI, API, accessibility, and visual behavior together.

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
- Keep non-trivial fixture data outside spec files (for example `tests/data/*.json` or typed fixture modules).
- Keep reusable domain/API types in dedicated files (for example `tests/types/*.ts`) and import them from fixtures/specs.
- Inline local types and large inline payloads are not acceptable when tests are expected to scale or be reused.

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
const timing = await page.evaluate(() => {
  const nav = performance.getEntriesByType('navigation')[0] as PerformanceNavigationTiming;
  return {
    ttfb: nav.responseStart - nav.requestStart,
    domContentLoaded: nav.domContentLoadedEventEnd - nav.startTime,
    loadComplete: nav.loadEventEnd - nav.startTime,
  };
});
expect(timing.ttfb).toBeLessThan(600);
```

### Security

```ts
const payload = '<script>alert("xss")</script>';
await page.goto(`/search?q=${encodeURIComponent(payload)}`);
const content = await page.content();
expect(content).not.toContain('<script>alert');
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

Add meaningful tags such as:
- @smoke
- @critical
- @e2e
- @api
- @a11y
- @visual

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
7. If bug is confirmed and test is correct, use test.fixme with rationale.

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
