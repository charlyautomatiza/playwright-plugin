---
name: dynamic-mocker
description: Use this skill whenever the user needs frontend testing without a ready backend, intent-based API stubbing, dynamic test data generation, request interception, or reproducible network scenarios with Playwright. This skill designs and implements route-level mocking using page.route and route.fulfill patterns and validates mocked behavior with Playwright tests. Trigger this skill for any request to intercept APIs, fake responses, force error states, or make flaky network behavior deterministic.
allowed-tools: Bash(npx:*) Bash(playwright-cli:*)
---

# DynamicMocker

Purpose: enable realistic frontend test scenarios when APIs are unavailable, unstable, or intentionally simulated.

Evidence basis:
- [references/mocking-evidence.md](references/mocking-evidence.md)

## Inputs to Confirm

- Target endpoints or URL patterns.
- Intents to simulate (success, empty state, latency, 4xx, 5xx, malformed payload).
- Data volume profile (single object, paginated list, burst list).
- Determinism requirement (fixed seed or static payloads).

## Prerequisites

The project must already have `@playwright/test` installed at versions compatible with its lockfile. If a dependency is missing, explain what is needed and ask the user to install it with the project's package manager before continuing. Do not install dependencies automatically, use `npx` to bypass this requirement, or expand this skill's tool allowlist.

## Workflow

1. Map the user scenario to concrete intercept rules.
2. Choose scope:
- Interactive debugging via CLI route/unroute, or
- Test file implementation with page.route.
3. Implement mocks by intent.
4. Add assertions that prove UI behavior under mocked responses.
5. Provide cleanup guidance so mocks do not leak across tests.

## CLI-First Mocking (Interactive)

```bash
playwright-cli route "api.example.com/**" --body='{"mock":true}'
playwright-cli route "**/*.jpg" --status=404
playwright-cli route-list
playwright-cli unroute "**/*.jpg"
playwright-cli unroute
```

Use this path for quick discovery and debugging.

## Test Implementation Pattern

```ts
import { test, expect } from '@playwright/test';

test('renders paginated list with mocked backend', async ({ page }) => {
  await page.route('**/api/patients*', async route => {
    const payload = {
      page: 1,
      pageSize: 20,
      total: 120,
      items: Array.from({ length: 20 }, (_, i) => ({
        id: `P-${i + 1}`,
        name: `Patient ${i + 1}`,
      })),
    };

    await route.fulfill({
      status: 200,
      contentType: 'application/json',
      body: JSON.stringify(payload),
    });
  });

  await page.goto('/patients');
  await expect(page.getByRole('heading', { name: 'Patients' })).toBeVisible();
  await expect(page.getByRole('row')).toHaveCount(21);
});
```

## Intent Catalog

Implement one or more of these intents per endpoint:
- Happy path with valid payload.
- Empty state with valid schema.
- Partial data with optional fields omitted.
- Validation failure (400/422).
- Unauthorized or forbidden (401/403).
- Not found (404).
- Server error (500/503).
- Latency simulation using fulfill delay pattern if available in project conventions.

## Quality Rules

- Keep mocks explicit and local to the test when possible.
- Prefer semantic assertions (role-based locators) over CSS internals.
- Avoid hard sleeps and waitForTimeout.
- Verify both positive and negative UI states.
- Avoid state leakage between tests.

## Deliverable

Provide:
- Mock map (patterns, intents, payload strategy).
- Implemented test snippets or files.
- Execution command:
```bash
npx playwright test
```
- Notes for extending mock scenarios safely.
