# Assertions and Waiting

Local reference for DynamicMocker.

Use web-first assertions and event-driven waiting.

## Web-First Assertions

```ts
import { expect } from '@playwright/test';

await expect(page.getByRole('heading', { name: 'Patients' })).toBeVisible();
await expect(page.getByRole('alert')).toContainText('Server error');
await expect(page.getByRole('row')).toHaveCount(21);
await expect(page).toHaveURL(/patients/);
```

## Network-Synced Waiting

```ts
const responsePromise = page.waitForResponse('**/api/patients*');
await page.goto('/patients');
await responsePromise;
```

## Element State Waiting

```ts
await page.getByText('Loading...').waitFor({ state: 'hidden' });
await page.getByRole('table').waitFor({ state: 'visible' });
```

## Avoid

- `waitForTimeout` for synchronization.
- Arbitrary sleeps.
- Assertions before the mocked request had a chance to resolve.
