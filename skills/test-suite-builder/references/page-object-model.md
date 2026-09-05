# Page Object Model (POM)

Self-contained reference for building Page Objects with Playwright.

## Prerequisites

```bash
npm install -D @playwright/test@latest
```

## Overview

Page Object Model encapsulates page structure and interactions.

- Maintainability: change selectors in one place.
- Reusability: share behavior across tests.
- Readability: tests express intent instead of low-level implementation details.

## Basic Structure

```typescript
// tests/pages/login.page.ts
import { Page, Locator, expect } from '@playwright/test';

export class LoginPage {
  readonly page: Page;
  readonly emailInput: Locator;
  readonly passwordInput: Locator;
  readonly submitButton: Locator;
  readonly errorMessage: Locator;

  constructor(page: Page) {
    this.page = page;
    this.emailInput = page.getByLabel('Email');
    this.passwordInput = page.getByLabel('Password');
    this.submitButton = page.getByRole('button', { name: 'Sign in' });
    this.errorMessage = page.getByRole('alert');
  }

  async goto() {
    await this.page.goto('/login');
  }

  async login(email: string, password: string) {
    await this.emailInput.fill(email);
    await this.passwordInput.fill(password);
    await this.submitButton.click();
  }

  async expectError(message: string) {
    await expect(this.errorMessage).toContainText(message);
  }
}
```

```typescript
// tests/login.spec.ts
import { test, expect } from '@playwright/test';
import { LoginPage } from '../pages/login.page';

test.describe('Login', () => {
  test('successful login redirects to dashboard', async ({ page }) => {
    const loginPage = new LoginPage(page);
    const credentials = {
      email: process.env.TEST_USER_EMAIL ?? 'user@example.com',
      password: process.env.TEST_USER_PASSWORD ?? 'password123',
    };

    await loginPage.goto();
    await loginPage.login(credentials.email, credentials.password);
    await expect(page).toHaveURL('/dashboard');
  });
});
```

## Reusable UI Components

```typescript
// components/navbar.component.ts
import { Page, Locator } from '@playwright/test';

export class NavbarComponent {
  readonly container: Locator;
  readonly searchInput: Locator;

  constructor(page: Page) {
    this.container = page.getByRole('navigation');
    this.searchInput = this.container.getByRole('searchbox');
  }

  async search(query: string) {
    await this.searchInput.fill(query);
    await this.searchInput.press('Enter');
  }
}
```

## Navigation That Returns a New Page Object

```typescript
export class LoginPage extends BasePage {
  async login(email: string, password: string): Promise<DashboardPage> {
    await this.emailInput.fill(email);
    await this.passwordInput.fill(password);
    await this.submitButton.click();
    return new DashboardPage(this.page);
  }
}

const credentials = {
  email: process.env.TEST_USER_EMAIL ?? 'user@example.com',
  password: process.env.TEST_USER_PASSWORD ?? 'password123',
};

const loginPage = new LoginPage(page);
await loginPage.goto();
const dashboardPage = await loginPage.login(credentials.email, credentials.password);
await dashboardPage.expectWelcomeMessage();
```

## Factory Function Alternative

```typescript
export function createLoginPage(page: Page) {
  const emailInput = page.getByLabel('Email');
  const passwordInput = page.getByLabel('Password');
  const submitButton = page.getByRole('button', { name: 'Sign in' });

  return {
    goto: () => page.goto('/login'),
    login: async (email: string, password: string) => {
      await emailInput.fill(email);
      await passwordInput.fill(password);
      await submitButton.click();
    },
  };
}
```

## POM with Fixtures

```typescript
// fixtures/pages.fixture.ts
import { test as base } from '@playwright/test';
import { LoginPage } from '../pages/login.page';

export const test = base.extend<{ loginPage: LoginPage }>({
  loginPage: async ({ page }, use) => {
    await use(new LoginPage(page));
  },
});

test('can login', async ({ loginPage }) => {
  const credentials = {
    email: process.env.TEST_USER_EMAIL ?? 'user@example.com',
    password: process.env.TEST_USER_PASSWORD ?? 'password123',
  };

  await loginPage.goto();
  await loginPage.login(credentials.email, credentials.password);
});
```

## Recommended Directory Structure

```text
tests/
├── pages/
│   ├── base.page.ts
│   ├── login.page.ts
│   └── dashboard.page.ts
├── components/
│   ├── navbar.component.ts
│   └── modal.component.ts
├── fixtures/
│   └── pages.fixture.ts
└── specs/
    ├── login.spec.ts
    └── dashboard.spec.ts
```

Rules:

- Keep all Page Object Models under tests/pages.
- Use English names for page objects, helpers, and selectors.

## Rules

| Do | Don't |
|---|---|
| Keep locators in Page Objects | Duplicate locators in tests |
| Return a new Page Object when navigating | Ignore context transitions |
| Expose useful state for assertions | Hide everything behind opaque APIs |
| Use descriptive methods like `submitOrder()` | Use generic names like `clickButton()` |
| Split into components when class grows | Create giant Page Objects |
| Put user-visible assertions in the POM and keep specs focused on scenario behavior | Re-assert the same locator in the spec after the POM already exposes the check |