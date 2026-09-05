# Performance Testing

This reference is self-contained.

## Prerequisites

```bash
npm install -D @playwright/test@latest
```

## Purpose

Capture lightweight frontend performance checks that can be enforced in Playwright-based workflows.

## Focus Areas

- Core Web Vitals style metrics.
- Navigation timing and resource timing.
- Memory usage when relevant.
- Regression detection for slow or heavy pages.

## Example Pattern

```ts
import { test, expect } from '@playwright/test';
import { performanceBudgets } from '../config/performance-budgets';

test('page load performance', async ({ page }) => {
  await page.goto('/');

  const timing = await page.evaluate(() => {
    const nav = performance.getEntriesByType('navigation')[0] as PerformanceNavigationTiming;
    return {
      ttfb: nav.responseStart - nav.requestStart,
      domContentLoaded: nav.domContentLoadedEventEnd - nav.startTime,
      loadComplete: nav.loadEventEnd - nav.startTime,
    };
  });

  expect(timing.ttfb).toBeLessThan(performanceBudgets.ttfbMs);
});
```

## Guidance

- Avoid hard waits as performance controls.
- Stabilize the page before capture or measurement.
- Compare like-for-like environments whenever possible.
- Never measure performance with a fully mocked backend if the goal is product performance; the mock changes the real bottleneck and turns the test into a harness measurement.
