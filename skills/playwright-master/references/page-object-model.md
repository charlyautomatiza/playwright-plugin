# Page Object Model (POM)

> Source: `playwright-best-practices/core/page-object-model.md` (currents-dev/playwright-best-practices-skill)

## Visión General

El Page Object Model encapsula la estructura e interacciones de la página:
- **Mantenibilidad**: cambiar selectores en un solo lugar.
- **Reutilización**: compartir interacciones entre tests.
- **Legibilidad**: los tests expresan intención, no implementación.

## Estructura Básica

```typescript
// pages/login.page.ts
import { Page, Locator, expect } from "@playwright/test";

export class LoginPage {
  readonly page: Page;
  readonly emailInput: Locator;
  readonly passwordInput: Locator;
  readonly submitButton: Locator;
  readonly errorMessage: Locator;

  constructor(page: Page) {
    this.page = page;
    this.emailInput = page.getByLabel("Email");
    this.passwordInput = page.getByLabel("Password");
    this.submitButton = page.getByRole("button", { name: "Sign in" });
    this.errorMessage = page.getByRole("alert");
  }

  async goto() { await this.page.goto("/login"); }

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
import { test, expect } from "@playwright/test";
import { LoginPage } from "../pages/login.page";

test.describe("Login", () => {
  test("successful login redirects to dashboard", async ({ page }) => {
    const loginPage = new LoginPage(page);
    await loginPage.goto();
    await loginPage.login("user@example.com", "password123");
    await expect(page).toHaveURL("/dashboard");
  });
});
```

## Componentes UI Reutilizables

```typescript
// components/navbar.component.ts
import { Page, Locator } from "@playwright/test";

export class NavbarComponent {
  readonly container: Locator;
  readonly searchInput: Locator;

  constructor(page: Page) {
    this.container = page.getByRole("navigation");
    this.searchInput = this.container.getByRole("searchbox");
  }

  async search(query: string) {
    await this.searchInput.fill(query);
    await this.searchInput.press("Enter");
  }
}
```

## Navegación que retorna nuevo Page Object

```typescript
export class LoginPage extends BasePage {
  async login(email: string, password: string): Promise<DashboardPage> {
    await this.emailInput.fill(email);
    await this.passwordInput.fill(password);
    await this.submitButton.click();
    return new DashboardPage(this.page);
  }
}

// Uso
const loginPage = new LoginPage(page);
await loginPage.goto();
const dashboardPage = await loginPage.login("user@example.com", "pass");
await dashboardPage.expectWelcomeMessage();
```

## Factory Functions (alternativa a clases)

```typescript
export function createLoginPage(page: Page) {
  const emailInput = page.getByLabel("Email");
  const passwordInput = page.getByLabel("Password");
  const submitButton = page.getByRole("button", { name: "Sign in" });

  return {
    goto: () => page.goto("/login"),
    login: async (email: string, password: string) => {
      await emailInput.fill(email);
      await passwordInput.fill(password);
      await submitButton.click();
    },
  };
}
```

## Usando POM con Fixtures

```typescript
// fixtures/pages.fixture.ts
import { test as base } from "@playwright/test";
import { LoginPage } from "../pages/login.page";

export const test = base.extend<{ loginPage: LoginPage }>({
  loginPage: async ({ page }, use) => { await use(new LoginPage(page)); },
});

// Uso en tests
test("can login", async ({ loginPage }) => {
  await loginPage.goto();
  await loginPage.login("user@example.com", "password");
});
```

## Estructura de Directorios

```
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

## Reglas

| Do | Don't |
|---|---|
| Mantener localizadores en Page Objects | Duplicar localizadores en tests |
| Retornar nuevo Page Object al navegar | Ignorar el cambio de contexto |
| Exponer elementos para aserciones personalizadas | Ocultar todo el estado |
| Usar nombres descriptivos: `submitOrder()` | Nombres genéricos: `clickButton()` |
| Dividir en componentes si crece mucho | Hacer el POM gigante |
| NO incluir aserciones en métodos POM (salvo casos específicos) | Poner aserciones en todos los métodos |
