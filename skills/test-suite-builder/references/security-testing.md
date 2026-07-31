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

test('input is properly escaped', async ({ page }) => {
  const payload = '<script>alert("xss")</script>';
  await page.goto(`/search?q=${encodeURIComponent(payload)}`);

  const content = await page.content();
  expect(content).not.toContain('<script>alert');
});
```

## Guidance

- Prefer visible behavior checks over implementation assertions.
- Verify both positive and negative paths.
- Keep the security checks narrow and deterministic.
