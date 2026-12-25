---
name: visual-guard
description: Use this skill whenever the user asks for visual regression, screenshot-based UI protection, layout drift detection, or PR-level visual quality checks with Playwright. This skill creates and maintains robust toHaveScreenshot-based tests with deterministic setup and review-friendly outputs. Trigger it for screenshot diff triage, baseline strategy, and deterministic visual test setup.
allowed-tools: Bash(npx:*) Bash(playwright-cli:*)
---

# VisualGuard

Purpose: add reliable visual regression coverage using modern Playwright patterns.

Evidence basis:
- [references/visual-evidence.md](references/visual-evidence.md)

## Inputs to Confirm

- Which pages or components are visually critical.
- Browsers and viewport matrix to cover.
- Tolerance policy (strict vs practical pixel tolerance).
- Whether baseline snapshots already exist.

## Prerequisites

The project must already have `@playwright/test` installed at versions compatible with its lockfile. If a dependency is missing, explain what is needed and ask the user to install it with the project's package manager before continuing. Do not install dependencies automatically, use `npx` to bypass this requirement, or expand this skill's tool allowlist.

## Workflow

1. Select high-value visual checkpoints.
2. Stabilize deterministic rendering conditions.
3. Add screenshot assertions.
4. Run tests, inspect diffs, and refine selectors or setup.
5. Document baseline update policy.

## Canonical Pattern

```ts
import { test, expect } from '@playwright/test';

test('dashboard visual baseline @visual', async ({ page }) => {
  await page.goto('/dashboard');
  await expect(page.getByRole('heading', { name: 'Dashboard' })).toBeVisible();

  await expect(page).toHaveScreenshot('dashboard.png', {
    fullPage: true,
  });
});
```

## Determinism Guidelines

- Use stable fixture data or mocking to prevent random content shifts.
- Use consistent viewport and browser configuration.
- Wait on concrete UI readiness signals, not arbitrary timeouts.
- Prefer page sections when full-page captures are noisy.

## Review and Healing

When a visual test fails:
- Confirm whether the diff is intentional UI change or regression.
- If intentional, update the baseline through normal Playwright snapshot workflow.
- If regression, keep baseline and fix the UI or test preconditions.

## Quality Rules

- Keep one visual intent per test when possible.
- Tag visual tests (for example @visual) for selective runs.
- Avoid CSS-fragile locators in setup steps.
- Keep tests independent and reproducible.

## Execution

```bash
npx playwright test --grep @visual
```

## Deliverable

Provide:
- Added or updated visual tests.
- Scope covered (pages/components).
- Notes on baseline decisions and expected maintenance points.
