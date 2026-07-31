# Assertions and Waiting

Self-contained reference for assertions and synchronization strategies.

## Prerequisites

```bash
npm install -D @playwright/test@latest
```

## Web-First Assertions (Preferred)

Use web-first assertions with auto-retry until timeout.

```typescript
import { expect } from '@playwright/test';

await expect(page.getByRole('button')).toBeVisible();
await expect(page.getByRole('button')).toBeHidden();
await expect(page.getByRole('button')).toBeEnabled();
await expect(page.getByRole('button')).toBeDisabled();
await expect(page.getByRole('heading')).toHaveText('Welcome');
await expect(page.getByRole('heading')).toHaveText(/welcome/i);
await expect(page.getByRole('heading')).toContainText('Welcome');
await expect(page.getByRole('listitem')).toHaveCount(5);
await expect(page.getByRole('link')).toHaveAttribute('href', '/home');
await expect(page.getByRole('button')).toHaveClass(/primary/);
await expect(page.getByLabel('Email')).toHaveValue('user@example.com');
await expect(page.getByLabel('Email')).toBeEmpty();
await expect(page.getByRole('checkbox')).toBeChecked();
await expect(page.getByRole('checkbox')).not.toBeChecked();
await expect(page).toHaveURL('/dashboard');
await expect(page).toHaveURL(/\/dashboard/);
await expect(page).toHaveTitle('Dashboard - MyApp');

const response = await page.request.get('/api/users');
await expect(response).toBeOK();
```

## Soft Assertions

```typescript
test('check multiple elements', async ({ page }) => {
  await page.goto('/dashboard');
  await expect.soft(page.getByRole('heading')).toHaveText('Dashboard');
  await expect.soft(page.getByRole('button', { name: 'Save' })).toBeEnabled();
});
```

## Waiting Strategies

### Auto-Waiting (Default)

Playwright actions auto-wait for attach/visible/stable/enabled/receives-events.

```typescript
await page.click('button');
await page.getByRole('button').click();
```

### Wait for Navigation

```typescript
await page.waitForURL('/dashboard');
await page.waitForURL(/\/dashboard/);

const urlPromise = page.waitForURL('**/dashboard');
await page.click('a');
await urlPromise;
```

### Wait for Network

```typescript
const responsePromise = page.waitForResponse('**/api/users');
await page.click('button');
const response = await responsePromise;
expect(response.status()).toBe(200);
```

### Wait for Element State

```typescript
await page.getByRole('dialog').waitFor({ state: 'visible' });
await page.getByText('Loading...').waitFor({ state: 'hidden' });
await page.getByTestId('result').waitFor({ state: 'attached' });
```

## Legitimate Polling

```typescript
await expect(async () => {
  const response = await page.request.get('/api/status');
  expect(response.status()).toBe(200);
  const data = await response.json();
  expect(data.ready).toBe(true);
}).toPass({ intervals: [1000, 2000, 5000], timeout: 30000 });

await expect
  .poll(async () => {
    const res = await page.request.get('/api/job/123');
    return (await res.json()).status;
  }, { intervals: [1000, 2000, 5000], timeout: 30000 })
  .toBe('completed');
```

## Timeouts

```typescript
export default defineConfig({
  timeout: 30000,
  expect: { timeout: 5000 },
});

test.setTimeout(60000);
await expect(page.getByRole('button')).toBeVisible({ timeout: 10000 });
```

## Forbidden Anti-Patterns

| Anti-pattern | Problem | Better approach |
|---|---|---|
| `await page.waitForTimeout(5000)` | Slow, brittle, arbitrary | Use auto-waiting or `waitForResponse` |
| `await new Promise(r => setTimeout(r, 1000))` | Same issue as above | Use state or network-based waiting |
| Generic Jest assertions on DOM state | No auto-retry, brittle | Use Playwright web-first `expect` |
| `networkidle` as default fix | Masks root cause | Use explicit URL/response/state waits |