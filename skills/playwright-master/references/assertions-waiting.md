# Assertions & Waiting

> Source: `playwright-best-practices/core/assertions-waiting.md` (currents-dev/playwright-best-practices-skill)

## Web-First Assertions (siempre preferir estas)

Auto-retry hasta que la condición se cumpla o se agote el timeout.

```typescript
import { expect } from "@playwright/test";

// Visibilidad
await expect(page.getByRole("button")).toBeVisible();
await expect(page.getByRole("button")).toBeHidden();

// Habilitado/Deshabilitado
await expect(page.getByRole("button")).toBeEnabled();
await expect(page.getByRole("button")).toBeDisabled();

// Texto
await expect(page.getByRole("heading")).toHaveText("Welcome");
await expect(page.getByRole("heading")).toHaveText(/welcome/i);
await expect(page.getByRole("heading")).toContainText("Welcome");

// Conteo
await expect(page.getByRole("listitem")).toHaveCount(5);

// Atributos
await expect(page.getByRole("link")).toHaveAttribute("href", "/home");

// CSS
await expect(page.getByRole("button")).toHaveClass(/primary/);

// Valores de input
await expect(page.getByLabel("Email")).toHaveValue("user@example.com");
await expect(page.getByLabel("Email")).toBeEmpty();

// Estado de checkbox
await expect(page.getByRole("checkbox")).toBeChecked();
await expect(page.getByRole("checkbox")).not.toBeChecked();

// URL y título (página)
await expect(page).toHaveURL("/dashboard");
await expect(page).toHaveURL(/\/dashboard/);
await expect(page).toHaveTitle("Dashboard - MyApp");

// Respuesta HTTP
const response = await page.request.get("/api/users");
await expect(response).toBeOK();
```

## Aserciones Soft

```typescript
test("check multiple elements", async ({ page }) => {
  await page.goto("/dashboard");
  await expect.soft(page.getByRole("heading")).toHaveText("Dashboard");
  await expect.soft(page.getByRole("button", { name: "Save" })).toBeEnabled();
  // todas las fallas se reportan al final
});
```

## Estrategias de Espera

### Auto-Waiting (default)

Las acciones de Playwright esperan automáticamente: attached, visible, stable, enabled, receive events.

```typescript
// Estas ya esperan automáticamente
await page.click("button");
await page.getByRole("button").click();
```

### Wait for Navigation

```typescript
await page.waitForURL("/dashboard");
await page.waitForURL(/\/dashboard/);

const urlPromise = page.waitForURL("**/dashboard");
await page.click('a');
await urlPromise;
```

### Wait for Network

```typescript
const responsePromise = page.waitForResponse("**/api/users");
await page.click("button");
const response = await responsePromise;
expect(response.status()).toBe(200);
```

### Wait for Element State

```typescript
await page.getByRole("dialog").waitFor({ state: "visible" });
await page.getByText("Loading...").waitFor({ state: "hidden" });
await page.getByTestId("result").waitFor({ state: "attached" });
```

## Polling Legítimo

```typescript
// toPass() para polling
await expect(async () => {
  const response = await page.request.get("/api/status");
  expect(response.status()).toBe(200);
  const data = await response.json();
  expect(data.ready).toBe(true);
}).toPass({ intervals: [1000, 2000, 5000], timeout: 30000 });

// expect.poll()
await expect.poll(
  async () => {
    const res = await page.request.get("/api/job/123");
    return (await res.json()).status;
  },
  { intervals: [1000, 2000, 5000], timeout: 30000 }
).toBe("completed");
```

## Timeouts

```typescript
// playwright.config.ts
export default defineConfig({
  timeout: 30000,        // timeout del test
  expect: { timeout: 5000 }, // timeout de aserciones
});

// Por test
test.setTimeout(60000);

// Por aserción
await expect(page.getByRole("button")).toBeVisible({ timeout: 10000 });
```

## Anti-patrones Prohibidos

| Anti-patrón | Problema | Solución |
|---|---|---|
| `await page.waitForTimeout(5000)` | Lento, frágil, arbitrario | Auto-waiting o `waitForResponse` |
| `await new Promise(r => setTimeout(r, 1000))` | Igual que arriba | `waitForResponse` o esperas de estado |
| Aserciones genéricas de Jest en elementos DOM | Sin auto-retry, frágil | Web-first assertions con `expect()` |
| `networkidle` como fix de tests | Enmasca el problema real | `waitForURL` o `waitForResponse` |
