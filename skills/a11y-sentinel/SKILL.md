---
name: a11y-sentinel
description: Use this skill whenever the user asks for accessibility testing, a11y audits in pull requests, semantic locator hardening, or prevention of usability regressions in frontend flows. This skill implements Playwright-based accessibility checks and integrates automated axe-core audits into repeatable tests. Trigger it for any request mentioning WCAG concerns, keyboard navigation, aria issues, or CI accessibility gates.
allowed-tools: Bash(npx:*) Bash(playwright-cli:*)
---

# A11ySentinel

Purpose: enforce accessibility quality as a first-class testing layer in Playwright workflows.

Evidence basis:
- [references/a11y-evidence.md](references/a11y-evidence.md)

## Inputs to Confirm

- Critical journeys to audit.
- Required conformance level expectation (for project policy).
- Pages requiring keyboard and focus behavior checks.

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
