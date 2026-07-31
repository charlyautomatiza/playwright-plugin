---
name: a11y-sentinel
description: Use this skill whenever the user asks for accessibility testing, a11y audits in pull requests, semantic locator hardening, or prevention of usability regressions in frontend flows. This skill implements Playwright-based accessibility checks and integrates automated axe-core audits into repeatable tests. Trigger it for any request mentioning WCAG concerns, keyboard navigation, aria issues, or CI accessibility gates.
allowed-tools: Bash(npx:*) Bash(playwright-cli:*)
---

# A11ySentinel

Purpose: enforce accessibility quality as a first-class testing layer in Playwright workflows.

## Code Modification Guardrail

- Never modify application code under test (frontend or backend source code).
- In on-the-fly mode, do not edit project code files; only generate runtime evidence artifacts.
- In test-code mode, only create or modify Playwright testing code and related testing artifacts.
- Allowed edits in test-code mode are limited to Playwright test files, test fixtures/page objects, Playwright config, and testing evidence docs.
- Do not modify product implementation files (for example: app source, backend source, infrastructure, database scripts, or business logic modules).

Evidence basis:
- [references/a11y-evidence.md](references/a11y-evidence.md)

## Inputs to Confirm

- Critical journeys to audit.
- Required conformance level expectation (for project policy).
- Pages requiring keyboard and focus behavior checks.
- Target frontend URL to validate before browser execution.
- Optional frontend start command to use only if preflight fails.

## Prerequisites

Install dependencies before using the import examples in this file:

```bash
npm install -D @playwright/test@latest @axe-core/playwright@latest
```

## Workflow

1. Identify critical user journeys and pages.
2. Add automated axe-core checks per journey.
3. Validate semantic structure and interaction accessibility.
4. Report violations with actionable context.
5. Keep checks stable in CI with deterministic preconditions.

## Browser Execution Policy

- Before opening the browser, validate whether the target frontend is already reachable.
- If reachable, do not run any start command and proceed directly.
- If unreachable, use the frontend start command only as fallback when it is user-approved.
- Re-check readiness after startup attempt; if still unreachable, stop and report blocker evidence.
- For exploratory checks, manual a11y validation, or interactive debugging, use Playwright CLI with an external browser window.
- Default browser: Chrome (`playwright-cli open <url> --browser=chrome`).
- Fallback only when Chrome is unavailable: Chromium (`--browser=chromium`).
- Do not use embedded editor/browser tooling unless the user explicitly asks for it.

## Automated A11y Test Pattern

```ts
import { test, expect } from '@playwright/test';
import AxeBuilder from '@axe-core/playwright';

test('checkout page has no serious accessibility violations @a11y', async ({ page }) => {
  await page.goto('/checkout');
  await expect(page.getByRole('heading', { name: 'Checkout' })).toBeVisible();

  const results = await new AxeBuilder({ page }).analyze();
  const seriousOrCritical = results.violations.filter(v =>
    v.impact === 'serious' || v.impact === 'critical'
  );

  expect(seriousOrCritical).toEqual([]);
});
```

## Functional A11y Checks to Include

- Keyboard navigation through primary flow.
- Focus visibility and logical order.
- Proper labels on form controls.
- Role and name availability on interactive controls.
- Error message visibility and association for invalid inputs.

## Quality Rules

- Prefer getByRole and getByLabel in setup and assertions.
- Avoid brittle selectors and waitForTimeout.
- Keep tests isolated and deterministic.
- Fail with clear violation evidence, not generic messages.

## Test Implementation Standards

- If a flow is reused across tests (for example login, role switch, navigation), extract it to Page Objects or fixtures instead of repeating inline steps.
- Do not keep non-trivial mocked payloads inline in spec files. Store reusable datasets under test data files (for example `tests/data/*.json` or typed fixture modules).
- Define reusable domain types in dedicated files (for example `tests/types/*.ts`) and import them from specs/fixtures.
- Inline local types and inline payloads are allowed only for tiny one-off examples with no reuse expectation.
- Keep API mocking handlers in reusable helpers when more than one endpoint or intent is mocked.

## Execution

```bash
npx playwright test --grep @a11y
```

## Deliverable

Provide:
- Added accessibility test files or snippets.
- Violation summary grouped by route and severity.
- Suggested remediation priorities (critical, high, medium).

## Task References

| Task | Reference |
|---|---|
| Role-first locator strategy and anti-patterns | [references/locators.md](references/locators.md) |
| Web-first assertions and waits | [references/assertions-waiting.md](references/assertions-waiting.md) |
| CI config, tags, and suite structure | [references/test-suite-structure.md](references/test-suite-structure.md) |
| Page Object Model for reusable setup | [references/page-object-model.md](references/page-object-model.md) |
| Trace captures for failure debugging | [references/tracing.md](references/tracing.md) |
| Deterministic request mocking patterns | [references/request-mocking.md](references/request-mocking.md) |
| Plan -> generate -> heal workflow for robust tests | [references/test-generation.md](references/test-generation.md) |
| Reusable test data and shared type organization | [references/test-data-and-types.md](references/test-data-and-types.md) |
