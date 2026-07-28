# Locator Strategies

Self-contained reference for locator strategy and anti-pattern avoidance.

## Required Preference Order

1. Role-based: `getByRole`
2. Label-based: `getByLabel`, `getByPlaceholder`
3. Text-based: `getByText`, `getByTitle`
4. Test IDs: `getByTestId`
5. CSS/XPath as last resort: `locator('css=...')`, `locator('xpath=...')`

## Locator Patterns by Type

### getByRole

```typescript
page.getByRole('button', { name: 'Submit', exact: true });
page.getByRole('button', { name: /submit/i });
page.getByRole('link', { name: 'Home' });
page.getByRole('textbox', { name: 'Email' });
page.getByRole('checkbox', { name: 'Remember me' });
page.getByRole('combobox', { name: 'Country' });
page.getByRole('radio', { name: 'Option A' });
page.getByRole('heading', { name: 'Welcome', level: 1 });
page.getByRole('navigation');
page.getByRole('main');
page.getByRole('dialog');
page.getByRole('alert');
```

### getByLabel

```typescript
page.getByLabel('Email address');
page.getByLabel('Search');
page.getByLabel('Email', { exact: true });
```

### getByPlaceholder

```typescript
page.getByPlaceholder('Enter your email');
page.getByPlaceholder(/email/i);
```

### getByText

```typescript
page.getByText('Welcome');
page.getByText('Welcome to our site', { exact: true });
page.getByText(/welcome/i);
```

### getByTestId

Configure in `playwright.config.ts`:

```typescript
use: { testIdAttribute: 'data-testid' }
```

Usage:

```typescript
page.getByTestId('submit-btn');
```

## Filtering and Chaining

```typescript
page.getByRole('listitem').filter({ hasText: 'Product' });
page.getByRole('listitem').filter({ hasNotText: 'Out of stock' });
page.getByRole('listitem').filter({ has: page.getByRole('button', { name: 'Buy' }) });
page.getByRole('article').getByRole('heading');
page.getByText('Child').locator('xpath=ancestor::article');
page.getByRole('listitem').first();
page.getByRole('listitem').last();
page.getByRole('listitem').nth(2);
```

## Dynamic Content

```typescript
await page.getByRole('button').waitFor({ state: 'visible' });
await page.getByText('Loading').waitFor({ state: 'hidden' });
await expect(page.getByRole('listitem')).toHaveCount(5);
const items = await page.getByRole('listitem').all();
```

## Shadow DOM

Playwright traverses shadow DOM automatically in most scenarios.

## Iframes

```typescript
const frame = page.frameLocator('iframe[name="content"]');
await frame.getByRole('button').click();
const nested = page.frameLocator('#outer').frameLocator('#inner');
await nested.getByText('Content').click();
```

## Forbidden Anti-Patterns

| Anti-pattern | Problem | Better approach |
|---|---|---|
| `page.locator('.btn-primary')` | Fragile CSS coupling | `page.getByRole('button', { name: 'Submit' })` |
| `page.locator('#dynamic-id-123')` | Breaks when IDs change | Use stable role/text/test-id locators |
| Testing implementation details | Breaks during refactors | Test visible behavior |
| `el.getAttribute('class').includes('active')` | Fragile class introspection | `expect(el).toHaveClass(/active/)` |

## Locator Debugging

```typescript
await page.getByRole('button').highlight();
const count = await page.getByRole('listitem').count();
```

```bash
PWDEBUG=1 npx playwright test
```