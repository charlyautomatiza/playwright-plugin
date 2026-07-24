# Test Suite Structure, Tags & Configuration

> Source: `playwright-best-practices/core/test-suite-structure.md` + `playwright-best-practices/core/test-tags.md` + `playwright-best-practices/core/configuration.md`
> (currents-dev/playwright-best-practices-skill)

## Configuración Esencial de Playwright

```typescript
// playwright.config.ts
import { defineConfig, devices } from "@playwright/test";

export default defineConfig({
  testDir: "./tests",
  fullyParallel: true,
  forbidOnly: !!process.env.CI,   // evita test.only() accidental en CI
  retries: process.env.CI ? 2 : 0,
  workers: process.env.CI ? 1 : undefined,
  reporter: [["html"], ["list"]],
  use: {
    baseURL: "http://localhost:3000",
    trace: "on-first-retry",
    screenshot: "only-on-failure",
  },
  projects: [
    { name: "setup", testMatch: /.*\.setup\.ts/ },
    {
      name: "chromium",
      use: { ...devices["Desktop Chrome"] },
      dependencies: ["setup"],
    },
  ],
  webServer: {
    command: "npm run dev",
    url: "http://localhost:3000",
    reuseExistingServer: !process.env.CI,
  },
});
```

## Tests E2E

```typescript
// tests/e2e/checkout.spec.ts
import { test, expect } from "@playwright/test";

test.describe("Checkout Flow", () => {
  test.beforeEach(async ({ page }) => {
    await page.goto("/products");
  });

  test("complete purchase as guest", async ({ page }) => {
    await page.getByRole("button", { name: "Add to Cart" }).first().click();
    await expect(page.getByTestId("cart-count")).toHaveText("1");
    await page.getByRole("link", { name: "Cart" }).click();
    await page.getByRole("button", { name: "Checkout" }).click();
    await page.getByLabel("Email").fill("guest@example.com");
    await page.getByRole("button", { name: "Pay Now" }).click();
    await expect(page.getByRole("heading")).toHaveText("Order Confirmed");
  });
});
```

## API Mocking en Tests

```typescript
test("displays mocked users", async ({ page }) => {
  await page.route("**/api/users", (route) =>
    route.fulfill({ status: 200, json: [{ id: 1, name: "Test User" }] })
  );
  await page.goto("/users");
  await expect(page.getByText("Test User")).toBeVisible();
});
```

## Tests Visuales

```typescript
test("homepage visual", async ({ page }) => {
  await page.goto("/");
  await expect(page).toHaveScreenshot("homepage.png");
});

test("dashboard visual", async ({ page }) => {
  await page.goto("/dashboard");
  await expect(page).toHaveScreenshot("dashboard.png", {
    fullPage: true,
    maxDiffPixels: 100,
    animations: "disabled",
    mask: [page.getByTestId("date")],
  });
});
```

## Tags y Filtrado

```typescript
// Agregar tags
test("user login @smoke @auth", async ({ page }) => { ... });
test("checkout flow @e2e @critical", async ({ page }) => { ... });

test.describe("API tests @api", () => {
  test("create user", async ({ request }) => { ... });
});
```

```bash
npx playwright test --grep @smoke
npx playwright test --grep-invert @slow
npx playwright test --grep "@smoke|@critical"
```

## Estructura de Directorios

```
tests/
├── e2e/                    # End-to-end tests
│   ├── auth.spec.ts
│   └── checkout.spec.ts
├── component/              # Component tests
│   └── Button.spec.tsx
├── api/                    # API tests
│   └── users.spec.ts
├── visual/                 # Visual regression tests
│   └── homepage.spec.ts
├── fixtures/               # Custom fixtures
│   └── auth.fixture.ts
└── pages/                  # Page Objects
    ├── login.page.ts
    └── dashboard.page.ts
```

## Anti-patrones

| Anti-patrón | Problema | Solución |
|---|---|---|
| Tests en archivos grandes | Difícil mantenimiento | Dividir por feature, usar POM |
| Tests que dependen del orden | Frágiles, difíciles de depurar | Tests independientes |
| Múltiples features en un test | Difícil diagnosticar fallos | Un feature por test |

## Inicialización del Proyecto

```bash
npm init playwright@latest
```
