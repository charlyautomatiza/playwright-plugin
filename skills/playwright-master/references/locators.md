# Locator Strategies

> Source: `playwright-best-practices/core/locators.md` (currents-dev/playwright-best-practices-skill)

## Orden de Preferencia (obligatorio)

1. **Role-based** (más robusto): `getByRole`
2. **Label-based**: `getByLabel`, `getByPlaceholder`
3. **Text-based**: `getByText`, `getByTitle`
4. **Test IDs** (cuando los semánticos no son posibles): `getByTestId`
5. **CSS/XPath** (último recurso): `locator('css=...')`, `locator('xpath=...')`

## Localizadores por tipo

### getByRole — el más robusto

```typescript
// Buttons
page.getByRole("button", { name: "Submit", exact: true });
page.getByRole("button", { name: /submit/i });

// Links
page.getByRole("link", { name: "Home" });

// Form elements
page.getByRole("textbox", { name: "Email" });
page.getByRole("checkbox", { name: "Remember me" });
page.getByRole("combobox", { name: "Country" });
page.getByRole("radio", { name: "Option A" });

// Headings
page.getByRole("heading", { name: "Welcome", level: 1 });

// Navigation & regions
page.getByRole("navigation");
page.getByRole("main");
page.getByRole("dialog");
page.getByRole("alert");
```

### getByLabel

```typescript
page.getByLabel("Email address");
page.getByLabel("Search");
page.getByLabel("Email", { exact: true });
```

### getByPlaceholder

```typescript
page.getByPlaceholder("Enter your email");
page.getByPlaceholder(/email/i);
```

### getByText

```typescript
page.getByText("Welcome");                              // partial match
page.getByText("Welcome to our site", { exact: true }); // exact match
page.getByText(/welcome/i);                             // regex
```

### getByTestId

Configurar en `playwright.config.ts`:

```typescript
use: { testIdAttribute: "data-testid" }
```

Uso:

```typescript
// HTML: <button data-testid="submit-btn">Submit</button>
page.getByTestId("submit-btn");
```

## Filtering y Chaining

```typescript
// Filter by text
page.getByRole("listitem").filter({ hasText: "Product" });
page.getByRole("listitem").filter({ hasNotText: "Out of stock" });

// Filter by child locator
page.getByRole("listitem").filter({ has: page.getByRole("button", { name: "Buy" }) });

// Chaining
page.getByRole("article").getByRole("heading");
page.getByText("Child").locator("xpath=ancestor::article");

// nth(), first(), last()
page.getByRole("listitem").first();
page.getByRole("listitem").last();
page.getByRole("listitem").nth(2); // 0-indexed
```

## Contenido dinámico

```typescript
// Auto-wait integrado
await page.getByRole("button").waitFor({ state: "visible" });
await page.getByText("Loading").waitFor({ state: "hidden" });

// Listas con conteo dinámico
await expect(page.getByRole("listitem")).toHaveCount(5);
const items = await page.getByRole("listitem").all();
```

## Shadow DOM

Playwright atraviesa Shadow DOM automáticamente — no se necesita código especial en la mayoría de casos.

## Iframes

```typescript
const frame = page.frameLocator('iframe[name="content"]');
await frame.getByRole("button").click();
const nested = page.frameLocator("#outer").frameLocator("#inner");
await nested.getByText("Content").click();
```

## Anti-patrones Prohibidos

| Anti-patrón | Problema | Solución |
|---|---|---|
| `page.locator('.btn-primary')` | Frágil, acoplado a CSS | `page.getByRole('button', { name: 'Submit' })` |
| `page.locator('#dynamic-id-123')` | Se rompe si el ID cambia | Usar role, text o test-id estables |
| Testear detalles de implementación | Se rompe al refactorizar | Testear comportamiento visible |
| `el.getAttribute('class').includes('active')` | Frágil | `expect(el).toHaveClass(/active/)` |

## Debugging de Localizadores

```typescript
// Highlight en modo headed
await page.getByRole("button").highlight();

// Contar matches
const count = await page.getByRole("listitem").count();
```

```bash
# Usar Playwright Inspector
PWDEBUG=1 npx playwright test
```
