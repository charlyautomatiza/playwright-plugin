# Visual Regression Testing

This reference is self-contained. Its guidance is adapted from the official Playwright source documentation pinned to the v1.62.1 commit (`26a9e470a7b3c7822084b09fb7f13902c5f37b51`):

- [Visual comparisons — `docs/src/test-snapshots-js.md`, lines 5–21](https://github.com/microsoft/playwright/blob/26a9e470a7b3c7822084b09fb7f13902c5f37b51/docs/src/test-snapshots-js.md#L5-L21): screenshot assertions, baseline creation and consistent rendering environments.
- [Updating snapshots — same file, lines 61–69](https://github.com/microsoft/playwright/blob/26a9e470a7b3c7822084b09fb7f13902c5f37b51/docs/src/test-snapshots-js.md#L61-L69): intentional baseline updates with `--update-snapshots`.
- [Page assertions — `docs/src/api/class-pageassertions.md`, lines 234–279](https://github.com/microsoft/playwright/blob/26a9e470a7b3c7822084b09fb7f13902c5f37b51/docs/src/api/class-pageassertions.md#L234-L279): `toHaveScreenshot()`, stabilization, animations and capture options.
- [Best practices — `docs/src/best-practices-js.md`, lines 13–62](https://github.com/microsoft/playwright/blob/26a9e470a7b3c7822084b09fb7f13902c5f37b51/docs/src/best-practices-js.md#L13-L62): test isolation, controlled data and network, consistent browser environments.

The dashboard example and choice of a focused visual checkpoint below are local illustrative guidance, not verbatim upstream examples.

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
