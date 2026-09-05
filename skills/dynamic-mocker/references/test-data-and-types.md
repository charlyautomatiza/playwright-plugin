# Test Data and Shared Types

Use this reference when generating Playwright tests that include mocked payloads, fixtures, or domain contracts.

## Why

Inline mock payloads and ad-hoc types inside spec files are acceptable only for tiny examples.
For maintainable suites, extract both data and types into reusable files.

## Rules

- Keep spec files focused on behavior and assertions.
- Store non-trivial datasets outside spec files.
- Define reusable TypeScript types in dedicated files.
- Reuse the same types across mocks, fixtures, and assertions.
- Use Page Objects for repeated flows and selectors.

## Recommended Structure

```text
tests/
  data/
    derivaciones.mock.ts
    notifications.mock.ts
  types/
    derivacion.types.ts
    notification.types.ts
  fixtures/
    api-mocks.ts
  pages/
    login.page.ts
    auditoria.page.ts
  specs/
    dashboard-medico.a11y.spec.ts
```

## Data Placement

Use typed TypeScript fixture modules for stable data. JSON is prohibited for generated test data because it weakens runtime validation and erases type-rich semantics.

```ts
export const pendingReviewDerivation = {
  id: 'DRV-2025-001',
  patientName: 'Roberto Sanchez',
  state: 'PENDING_REVIEW',
} as const;

export const seed = {
  pendingReviewDerivation,
} as const;
```

Load in tests or fixtures:

```ts
import { seed } from '../data/derivaciones.mock';
const derivationId = seed.pendingReviewDerivation.id;
```

## Type Placement

Define shared types in dedicated files:

```ts
// tests/types/derivacion.types.ts
export type Attachment = {
  id: string;
  name: string;
  type: string;
  url: string;
  checksum: string;
};

export type ApiDerivacion = {
  id: string;
  patientName: string;
  attachments: Attachment[];
  state: string;
};
```

Consume them from fixtures and specs:

```ts
import type { ApiDerivacion } from '../types/derivacion.types';
```

## Mock Handler Pattern

Move route handlers to fixture modules and consume typed data. Unknown endpoints fail loudly instead of falling through to real traffic.

```ts
import type { Page, Route } from '@playwright/test';
import type { ApiDerivacion } from '../types/derivacion.types';
import { seed } from '../data/derivaciones.mock';

export async function installApiMocks(page: Page) {
  await page.route('**/api/v1/**', async (route: Route) => {
    const url = new URL(route.request().url());
    if (url.pathname.endsWith('/derivaciones')) {
      await route.fulfill({
        status: 200,
        contentType: 'application/json',
        body: JSON.stringify([seed.pendingReviewDerivation as ApiDerivacion]),
      });
      return;
    }
    await route.fulfill({
      status: 501,
      contentType: 'text/plain',
      body: `Unmocked endpoint: ${url.pathname}`,
    });
  });
}
```

## When Inline Is Still Acceptable

Inline literals and local types are acceptable only when all are true:

- Single test case.
- Tiny payload (for example 1-2 fields).
- No reuse expected.
- No domain contract validation.

If any of these conditions is false, extract data and types.
