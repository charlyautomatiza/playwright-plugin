# Accessibility Testing

This reference is self-contained.

## Prerequisites

```bash
npm install -D @playwright/test@latest @axe-core/playwright@latest
```

## Purpose

Cover critical journeys with keyboard navigation, semantic locators, focus behavior, and axe-core checks.

## Core Pattern

```ts
import { test, expect } from '@playwright/test';
import AxeBuilder from '@axe-core/playwright';

test('checkout page has no serious accessibility violations', async ({ page }) => {
  await page.goto('/checkout');
  await expect(page.getByRole('heading', { name: 'Checkout' })).toBeVisible();

  const results = await new AxeBuilder({ page }).analyze();
  const seriousOrCritical = results.violations.filter(v =>
    v.impact === 'serious' || v.impact === 'critical'
  );

  expect(seriousOrCritical).toEqual([]);
});
```

## Checks to Include

- Keyboard navigation through primary flow.
- Focus visibility and logical order.
- Proper labels on form controls.
- Role and name availability on interactive controls.
- Error message visibility and association for invalid inputs.

## Guidance

- Prefer `getByRole` and `getByLabel`.
- Keep tests isolated and deterministic.
- Avoid brittle selectors and hard sleeps.
- Report violations with clear route and severity context.
