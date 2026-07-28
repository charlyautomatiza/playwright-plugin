# Request Mocking

Local reference for DynamicMocker.

Use request interception to simulate backend behavior deterministically.

## CLI On-the-Fly Mocking

No project installation is required when using `npx`:

```bash
npx -y playwright-cli route "**/api/users" --body='[{"id":1,"name":"Alice"}]' --content-type=application/json
npx -y playwright-cli route "**/*.jpg" --status=404
npx -y playwright-cli route-list
npx -y playwright-cli unroute "**/*.jpg"
npx -y playwright-cli unroute
```

If `playwright-cli` is installed globally, remove `npx -y`.

## URL Pattern Tips

```text
**/api/users           Exact path match
**/api/*/details       Wildcard segment
**/*.{png,jpg,jpeg}    File extensions
**/search?q=*          Query-based pattern
```

## In-Test Mocking Pattern

```ts
import { test, expect } from '@playwright/test';

test('mocks users endpoint', async ({ page }) => {
  await page.route('**/api/users', route =>
    route.fulfill({
      status: 200,
      contentType: 'application/json',
      body: JSON.stringify([{ id: 1, name: 'Test User' }]),
    })
  );

  await page.goto('/users');
  await expect(page.getByText('Test User')).toBeVisible();
});
```

## Advanced Intent Examples

- Validation error: return `400` or `422` with field errors.
- Unauthorized: return `401`.
- Forbidden: return `403`.
- Not found: return `404`.
- Server error: return `500` or `503`.
- Slow backend: delay in route handler before `fulfill`.
