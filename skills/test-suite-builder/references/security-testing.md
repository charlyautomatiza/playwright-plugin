# Security Testing

This reference is self-contained.

## Prerequisites

```bash
npm install -D @playwright/test@latest
```

## Purpose

Cover the most common frontend security checks that can be validated with Playwright-driven tests.

## Focus Areas

- Reflected and stored XSS resistance.
- CSRF token presence and validation paths.
- Authentication session expiry and protected routes.
- Authorization boundaries between roles.
- Input validation and safe rendering of user content.

## Example Pattern

```ts
import { test, expect } from '@playwright/test';

test('input is rendered as text and not executed', async ({ page }) => {
  const payload = '<script>alert("xss")</script>';
  await page.goto(`/search?q=${encodeURIComponent(payload)}`);

  await expect(page.getByText(payload, { exact: true })).toBeVisible();
  await expect(page.locator('script')).toHaveCount(0);
  await expect.poll(async () => page.evaluate(() => (window as any).__xssFired ?? 0)).toBe(0);
});
```

## Anti-patterns

- `await page.content()` and substring checks are not a real XSS control because escaped text can still satisfy the assertion.
- `route.continue()` as the default mock fallback can leak real traffic into the test.
- Hardcoded sensitive strings in fixtures or Page Objects are not allowed.

## Guidance

- Prefer visible behavior checks over implementation assertions.
- Verify both positive and negative paths.
- Keep the security checks narrow and deterministic.
