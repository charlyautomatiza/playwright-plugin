# Test Suite Structure, Tags, and Configuration

Self-contained reference for suite structure, tags, and Playwright configuration.

## Prerequisites

```bash
npm install -D @playwright/test@latest
```

## Essential Playwright Configuration

```typescript
// playwright.config.ts
import { defineConfig, devices } from '@playwright/test';

export default defineConfig({
  testDir: './tests',
  fullyParallel: true,
  forbidOnly: !!process.env.CI,
  retries: process.env.CI ? 2 : 0,
  workers: process.env.CI ? 1 : undefined,
  reporter: [['html'], ['list']],
  use: {
    baseURL: 'localhost:3000',
    trace: 'on-first-retry',
    screenshot: process.env.CI ? 'only-on-failure' : 'on',
  },
  projects: [
    { name: 'setup', testMatch: /.*\.setup\.ts/ },
    {
      name: 'chromium',
      use: { ...devices['Desktop Chrome'] },
      dependencies: ['setup'],
    },
  ],
  webServer: {
    command: 'npm run dev',
    url: 'localhost:3000',
    reuseExistingServer: !process.env.CI,
  },
});
```

## Naming And Reporting

- Use English for test files, describe blocks, page objects, fixtures, and helper names.
- Keep spec names in English kebab-case.
- Prefer `list` as the terminal summary reporter and keep `html` enabled for post-run inspection.
- When review is needed, open the generated Playwright HTML report after the run instead of changing the terminal reporter.
- Never pass a single `--reporter` value to `npx playwright test`; it replaces the configured reporters and may discard HTML evidence. Let the project config decide.
- Local runs capture every test (`on`) for embedded evidence; CI captures only failures to control artifact volume.

## E2E Test Example

```typescript
// tests/e2e/checkout.spec.ts
import { test, expect } from '@playwright/test';

test.describe('Checkout Flow', () => {
  test.beforeEach(async ({ page }) => {
    await page.goto('/products');
  });

  test('complete purchase as guest', async ({ page }) => {
    await page.getByRole('button', { name: 'Add to Cart' }).first().click();
    await expect(page.getByTestId('cart-count')).toHaveText('1');
    await page.getByRole('link', { name: 'Cart' }).click();
    await page.getByRole('button', { name: 'Checkout' }).click();
    await page.getByLabel('Email').fill('guest@example.com');
    await page.getByRole('button', { name: 'Pay Now' }).click();
    await expect(page.getByRole('heading')).toHaveText('Order Confirmed');
  });
});
```

## API Mocking in Tests

```typescript
test('displays mocked users', async ({ page }) => {
  await page.route('**/api/users', route =>
    route.fulfill({ status: 200, json: [{ id: 1, name: 'Test User' }] })
  );
  await page.goto('/users');
  await expect(page.getByText('Test User')).toBeVisible();
});
```

## Visual Tests

```typescript
test('homepage visual', async ({ page }) => {
  await page.goto('/');
  await expect(page).toHaveScreenshot('homepage.png');
});

test('dashboard visual', async ({ page }) => {
  await page.goto('/dashboard');
  await expect(page).toHaveScreenshot('dashboard.png', {
    fullPage: true,
    maxDiffPixels: 100,
    animations: 'disabled',
    mask: [page.getByTestId('date')],
  });
});
```

## Tags and Filtering

```typescript
test('user login @smoke', async ({ page }) => {});
test('checkout flow @e2e', async ({ page }) => {});

test.describe('API tests', () => {
  test('create user @api', async ({ request }) => {});
});
```

```bash
npx playwright test --grep @smoke
npx playwright test --grep-invert @slow
npx playwright test --grep "@smoke|@critical"
```

## Recommended Directory Structure

```text
tests/
├── e2e/
│   ├── auth.spec.ts
│   └── checkout.spec.ts
├── component/
│   └── Button.spec.tsx
├── api/
│   └── users.spec.ts
├── visual/
│   └── homepage.spec.ts
├── fixtures/
│   └── auth.fixture.ts
└── pages/
    ├── login.page.ts
    └── dashboard.page.ts
```

## Anti-Patterns

| Anti-pattern | Problem | Better approach |
|---|---|---|
| Very large spec files | Hard maintenance | Split by feature, use POM |
| Order-dependent tests | Flaky, hard to debug | Keep tests independent |
| Multiple features in one test | Hard to triage failures | One feature per test |

## Project Initialization

```bash
npm init playwright@latest
```