# Test Generation (Plan → Generate → Heal)

> Source: `skills/playwright-cli/references/test-generation.md` (microsoft/playwright-cli)
> Complemented by: `skills/playwright-generate-test/SKILL.md` (github/awesome-copilot)

End-to-end workflow for authoring and maintaining Playwright tests with `playwright-cli`.

---

## 0. Cómo Funciona la Generación

Cada acción con `playwright-cli` emite el código TypeScript equivalente:

```bash
playwright-cli open https://example.com/login
playwright-cli snapshot
# Output: e1 [textbox "Email"], e2 [textbox "Password"], e3 [button "Sign In"]

playwright-cli fill e1 "user@example.com"
# Ran Playwright code:
# await page.getByRole('textbox', { name: 'Email' }).fill('user@example.com');

playwright-cli click e3
# Ran Playwright code:
# await page.getByRole('button', { name: 'Sign In' }).click();
```

### Reglas de código generado

- El código captura **acciones**, no aserciones — añadir aserciones manualmente.
- Usa localizadores semánticos (role-based) cuando es posible.
- Aserciones recomendadas: `toBeVisible()`, `toHaveText()`, `toHaveValue()`, `toBeChecked()`, `toMatchAriaSnapshot()`.

```bash
# Obtener localizador estable desde ref
playwright-cli --raw generate-locator e5
# getByRole('button', { name: 'Submit' })

# Capturar texto esperado para toHaveText
playwright-cli --raw eval "el => el.textContent" e5

# Capturar valor de input para toHaveValue
playwright-cli --raw eval "el => el.value" e5
```

---

## 1. Planning

### 1.1 Prerequisito: workspace

```bash
test -f playwright.config.ts || test -f playwright.config.js
npx --no-install playwright --version

# Si no existe Playwright:
npm init playwright@latest
```

### 1.2 Prerequisito: seed test

```ts
// tests/seed.spec.ts
import { test } from '@playwright/test';
test('seed', async ({ page }) => {
  await page.goto('https://example.com/');
});
```

Preferida — navegar en fixture para que todos los escenarios la reutilicen:

```ts
// tests/fixtures.ts
import { test as baseTest } from '@playwright/test';
export { expect } from '@playwright/test';

export const test = baseTest.extend({
  page: async ({ page }, use) => {
    await page.goto('https://example.com/');
    await use(page);
  },
});
```

### 1.3 Explorar la app

```bash
PLAYWRIGHT_HTML_OPEN=never npx playwright test tests/seed.spec.ts --debug=cli
# esperar "Debugging Instructions" y sesión tw-XXXX
playwright-cli attach tw-XXXX
playwright-cli resume
playwright-cli snapshot
playwright-cli click e5
playwright-cli eval "location.href"
playwright-cli show --annotate   # pedir feedback al usuario
```

**Importante**: No abrir la URL directamente con `playwright-cli`; siempre ir a través del test.

### 1.4 Escribir el spec file

Guardar en `specs/<feature>.plan.md`:

```markdown
# <Feature> Test Plan

## Application Overview
<Un párrafo describiendo qué hace la feature.>

## Test Scenarios

### 1. <Group Name>

**Seed:** `tests/seed.spec.ts`

#### 1.1. <kebab-case-scenario-name>

**File:** `tests/<group>/<kebab-case-scenario-name>.spec.ts`

**Steps:**
  1. <Paso concreto del usuario>
    - expect: <outcome observable>
  2. <Siguiente paso>
    - expect: <outcome>
```

**Guías del spec:**
- Cada escenario independiente, parte desde el seed — nunca encadenar escenarios.
- Nombres en kebab-case, coinciden con el nombre del archivo de test.
- Pasos a nivel de usuario ("Escribir 'Buy milk' en el input"), no API level ("llamar `fill`").
- Outcomes en bullets `- expect:` — cada uno se convierte en aserción.

---

## 2. Generate

### 2.1 Generar un escenario

```bash
PLAYWRIGHT_HTML_OPEN=never npx playwright test <seed-file> --debug=cli  # background
playwright-cli attach tw-XXXX
playwright-cli resume
```

Ejecutar los `Steps:` del spec con `playwright-cli`, paso a paso. Si un paso es vago o el elemento no existe, actualizar el spec y continuar.

```bash
playwright-cli snapshot
playwright-cli fill e3 "John Doe"   # → genera TypeScript
playwright-cli press Enter
playwright-cli click e7
```

Recolectar el código generado y escribir el test:

```ts
// spec: specs/basic-operations.plan.md
import { test, expect } from './fixtures'; // o '@playwright/test'

test.describe('Signing in and out', () => {
  test('should sign in', async ({ page }) => {
    // 1. Type username
    await page.getByRole('textbox', { name: 'username' }).fill('John Doe');
    // 2. Type password
    await page.getByRole('textbox', { name: 'password' }).fill('TestPassword');
    // 3. Press Enter
    await page.getByRole('textbox', { name: 'password' }).press('Enter');

    await expect(page.getByRole('heading')).toContainText('Welcome, John Doe!');
  });
});
```

**Reglas:**
- **Un test por archivo.** Ruta, describe y nombre del test vienen del spec.
- Numerar pasos: `// 1. <step text>`.
- Usar `describe` sin ordinal.
- Importar de `./fixtures` si el proyecto lo tiene.
- Detener el background test antes de pasar al siguiente escenario.

### 2.2 Ejecutar tests generados

```bash
PLAYWRIGHT_HTML_OPEN=never npx playwright test tests/<group>/<scenario>.spec.ts
```

Cualquier fallo va a la sección 3.

---

## 3. Heal

### 3.1 Identificar tests en fallo

```bash
PLAYWRIGHT_HTML_OPEN=never npx playwright test
```

Procesar fallos uno a uno.

### 3.2 Depurar un fallo

```bash
PLAYWRIGHT_HTML_OPEN=never npx playwright test tests/<group>/<scenario>.spec.ts:<line> --debug=cli
playwright-cli attach tw-XXXX
playwright-cli snapshot     # ¿cambió el selector?
playwright-cli console      # ¿errores de la app?
playwright-cli requests     # ¿fallo de red?
playwright-cli show --annotate  # preguntar al usuario
```

Causas comunes: selector drift, nuevo elemento wrapper, rename de label/ARIA, timing, texto de aserción actualizado, data de test filtrada entre runs.

### 3.3 Aplicar el fix

- Editar el test: actualizar localizador, aserción, paso u input.
- Detener el debug run. Reejecutar el test para confirmar que pasa.
- **NUNCA** usar hooks skip ni agregar sleeps como fix.
- **NUNCA** usar `networkidle` como espera.

### 3.4 Reconciliar con el spec

- Fix técnico (drift de localizador, forma de aserción) y el comportamiento del spec sigue siendo correcto → **dejar el spec sin cambios**.
- Fix cambió pasos/inputs/outcomes visibles al usuario → **actualizar el spec**.
- No está claro si es regresión o cambio intencional → **preguntar al usuario** antes de modificar el spec.

### 3.5 Iteración

- Fijar fallos uno a uno; reejecutar tras cada fix.
- Si el test es correcto pero la app está rota y el usuario lo confirma: `test.fixme(...)` con comentario. **Nunca `.skip()` silencioso.**

---

## Cross-references

| Para… | Ver |
|---|---|
| `--debug=cli` / attach | [playwright-tests.md](playwright-tests.md) |
| Mocking de requests | [request-mocking.md](request-mocking.md) |
| Gestión de sesiones CLI | [session-management.md](session-management.md) |
