# Visual Regression Testing

This reference is self-contained.

## Prerequisites

```bash
npm install -D @playwright/test@latest
```

## Purpose

Detect unintended visual changes such as layout shifts, style regressions, and broken responsive behavior.

## Canonical Pattern

```ts
import { test, expect } from '@playwright/test';

test('dashboard visual baseline', async ({ page }) => {
  await page.goto('/dashboard');
  await expect(page.getByRole('heading', { name: 'Dashboard' })).toBeVisible();

  await expect(page).toHaveScreenshot('dashboard.png', {
    fullPage: true,
    animations: 'disabled',
  });
});
```

## Determinism Rules

- Use stable fixture data or mocking to prevent random content shifts.
- Use a consistent viewport and browser configuration.
- Wait on concrete UI readiness signals, not arbitrary timeouts.
- Prefer page sections when full-page captures are noisy.

## Review and Healing

- If the change is intentional, update the baseline through the normal Playwright snapshot flow.
- If the diff is a regression, fix the UI or the test preconditions.
- Keep one visual intent per test when possible.
