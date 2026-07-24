---
name: playwright-master
description: >
  Skill consolidada para Playwright. Úsala para: explorar sitios web e
  identificar flujos clave y localizadores robustos, generar tests TypeScript
  con @playwright/test ejecutando paso a paso en el browser, ejecutar y depurar
  suites con playwright-cli (open, goto, click, snapshot, tracing, video,
  network mocking, storage), aplicar buenas prácticas de localizadores (getByRole,
  getByLabel, getByTestId), Page Object Model, aislamiento de tests, aserciones
  web-first, configuración de CI/CD, y auditar la calidad de la suite
  (accesibilidad, rendimiento, seguridad, visual regression).
allowed-tools: Bash(playwright-cli:*) Bash(npx:*) Bash(npm:*)
---

# playwright-master — Skill Consolidada de Playwright

> Unifica: `playwright-cli` (microsoft), `playwright-best-practices` (currents-dev),
> `playwright-generate-test` y `playwright-explore-website` (github/awesome-copilot).

---

## Inicio rápido

```bash
# Abrir browser y navegar
playwright-cli open https://example.com
playwright-cli snapshot

# Interactuar con un elemento por ref del snapshot
playwright-cli click e15
playwright-cli fill e3 "user@example.com" --submit

# Generar localizador estable
playwright-cli --raw generate-locator e3

# Cerrar
playwright-cli close
```

---

## Pilar 1 — Exploración de Sitio Web

### Cuándo usarlo

Cuando el usuario provee una URL y solicita explorar el sitio para identificar flujos, elementos y proponer tests. Si no provee URL, solicitarla antes de continuar.

### Flujo de exploración

1. Navegar a la URL con `playwright-cli open <url>` o Playwright MCP.
2. Identificar y explorar **3–5 flujos o features centrales**.
3. Para cada flujo, documentar:
   - Interacciones del usuario (click, fill, submit…).
   - Elementos UI con sus localizadores robustos (preferir `getByRole`).
   - Outcomes esperados observables.
4. Cerrar el contexto del browser al terminar (`playwright-cli close`).
5. Entregar resumen conciso + propuesta de casos de test.

### Comandos de exploración

```bash
# Navegar y explorar
playwright-cli open https://mi-app.com
playwright-cli snapshot                        # ver estructura completa
playwright-cli snapshot --depth=4              # snapshot parcial (páginas grandes)
playwright-cli find "Sign in"                  # buscar texto en snapshot
playwright-cli find --regex "/sign (in|up)/i" # buscar con regexp

# Inspeccionar elementos
playwright-cli generate-locator e5 --raw      # obtener localizador estable
playwright-cli eval "el => el.id" e5          # obtener atributo
playwright-cli eval "el => el.getAttribute('data-testid')" e5
playwright-cli highlight e5                   # resaltar elemento visualmente

# Revisión interactiva con el usuario
playwright-cli show --annotate  # usuario dibuja y comenta sobre la página

# Emulación móvil
playwright-cli open --mobile
playwright-cli open --device="iPhone 15"

# Cerrar
playwright-cli close
```

**Referencia:** [references/exploration.md](references/exploration.md)

---

## Pilar 2 — Generación de Tests

### Cuándo usarlo

Cuando el usuario provee un escenario y quiere un test Playwright, o cuando solicita crear/reparar una suite completa (plan → generate → heal).

### Reglas obligatorias de generación

- **NO generar código prematuramente** sin ejecutar primero todos los pasos reales en el browser.
- Ejecutar cada paso **uno a uno** con las herramientas del MCP/CLI.
- Tras completar todos los pasos, emitir test TypeScript usando `@playwright/test`.
- Guardar el test en el directorio `tests/`.
- Ejecutar el test e **iterar hasta que pase** antes de entregarlo.

### Workflow Plan → Generate → Heal

**Referencia completa:** [references/test-generation.md](references/test-generation.md)

#### Planning

```bash
# Verificar instalación de Playwright
test -f playwright.config.ts || npx --no-install playwright --version

# Si no existe, inicializar
npm init playwright@latest

# Explorar la app vía seed test
PLAYWRIGHT_HTML_OPEN=never npx playwright test tests/seed.spec.ts --debug=cli
# esperar sesión tw-XXXX
playwright-cli attach tw-XXXX
playwright-cli resume
playwright-cli snapshot
```

Escribir spec: `specs/<feature>.plan.md`

#### Generation

```bash
PLAYWRIGHT_HTML_OPEN=never npx playwright test tests/seed.spec.ts --debug=cli
playwright-cli attach tw-XXXX
playwright-cli snapshot        # refs de elementos
playwright-cli fill e3 "valor"  # → genera TypeScript
playwright-cli click e7         # → genera TypeScript
# recolectar código generado → escribir test file
PLAYWRIGHT_HTML_OPEN=never npx playwright test tests/<group>/<scenario>.spec.ts
```

**Reglas de código generado:**

- Un test por archivo; nombre kebab-case igual al escenario.
- Importar de `./fixtures` si existe el proyecto; si no, de `@playwright/test`.
- Añadir aserciones manuales (el CLI captura acciones, no aserciones):
  - `toBeVisible()`, `toHaveText()`, `toHaveValue()`, `toBeChecked()`, `toMatchAriaSnapshot()`.
- Numerar pasos con comentarios: `// 1. Navegar al formulario`.

#### Healing

```bash
PLAYWRIGHT_HTML_OPEN=never npx playwright test  # identificar fallos
PLAYWRIGHT_HTML_OPEN=never npx playwright test tests/<group>/<scenario>.spec.ts:<line> --debug=cli
playwright-cli attach tw-XXXX
playwright-cli snapshot   # ¿cambió el selector?
playwright-cli console    # ¿errores de la app?
playwright-cli requests   # ¿fallo de red?
```

- **Nunca** usar `waitForTimeout()`, `networkidle` o sleeps como fix.
- Si el cambio es intencional vs regresión: **preguntar al usuario** antes de modificar el spec.
- Si es bug confirmado: `test.fixme(...)` con comentario; nunca `.skip()` silencioso.

---

## Pilar 3 — Ejecución y Debugging con CLI

### Comandos Core

```bash
playwright-cli open
playwright-cli open https://example.com/
playwright-cli goto https://playwright.dev
playwright-cli type "search query"
playwright-cli click e3
playwright-cli dblclick e7
playwright-cli fill e5 "user@example.com" --submit
playwright-cli drag e2 e8
playwright-cli drop e4 --path=./image.png
playwright-cli hover e4
playwright-cli select e9 "option-value"
playwright-cli upload ./document.pdf
playwright-cli check e12
playwright-cli uncheck e12
playwright-cli snapshot
playwright-cli find "Sign in"
playwright-cli find --regex "Sign (in|up)"
playwright-cli eval "document.title"
playwright-cli eval "el => el.textContent" e5
playwright-cli dialog-accept
playwright-cli dialog-dismiss
playwright-cli resize 1920 1080
playwright-cli close
```

### Navegación

```bash
playwright-cli go-back
playwright-cli go-forward
playwright-cli reload
```

### Teclado

```bash
playwright-cli press Enter
playwright-cli press ArrowDown
playwright-cli keydown Shift
playwright-cli keyup Shift
```

### Mouse

```bash
playwright-cli mousemove 150 300
playwright-cli mousedown
playwright-cli mousedown right
playwright-cli mouseup
playwright-cli mousewheel 0 100
```

### Screenshots y PDF

```bash
playwright-cli screenshot
playwright-cli screenshot e5
playwright-cli screenshot --filename=page.png
playwright-cli screenshot --hires
playwright-cli pdf --filename=page.pdf
```

### Tabs

```bash
playwright-cli tab-list
playwright-cli tab-new https://example.com
playwright-cli tab-close
playwright-cli tab-select 0
```

### Storage

```bash
playwright-cli state-save auth.json
playwright-cli state-load auth.json
playwright-cli cookie-list
playwright-cli cookie-get session_id
playwright-cli cookie-set session_id abc123 --domain=example.com --httpOnly --secure
playwright-cli cookie-delete session_id
playwright-cli cookie-clear
playwright-cli localstorage-list
playwright-cli localstorage-get theme
playwright-cli localstorage-set theme dark
playwright-cli sessionstorage-set step 3
```

**Referencia:** [references/storage-state.md](references/storage-state.md)

### Network Mocking

```bash
playwright-cli route "**/*.jpg" --status=404
playwright-cli route "https://api.example.com/**" --body='{"mock": true}'
playwright-cli route-list
playwright-cli unroute "**/*.jpg"
playwright-cli unroute
```

**Referencia:** [references/request-mocking.md](references/request-mocking.md)

### DevTools

```bash
playwright-cli console
playwright-cli console warning
playwright-cli requests
playwright-cli request 5
playwright-cli run-code "async page => await page.context().grantPermissions(['geolocation'])"
playwright-cli run-code --filename=script.js
playwright-cli tracing-start
playwright-cli tracing-stop
playwright-cli video-start video.webm
playwright-cli video-chapter "Chapter Title" --duration=2000
playwright-cli video-stop
playwright-cli video-show-actions --duration=600 --position=top-right
playwright-cli show --annotate
playwright-cli generate-locator e5 --raw
playwright-cli highlight e5
playwright-cli highlight e5 --style="outline: 3px dashed red"
playwright-cli highlight --hide
```

**Referencias:** [references/tracing.md](references/tracing.md) | [references/video-recording.md](references/video-recording.md) | [references/running-code.md](references/running-code.md)

### Sesiones de Browser

```bash
playwright-cli -s=mysession open example.com --persistent
playwright-cli -s=mysession click e6
playwright-cli -s=mysession close
playwright-cli list
playwright-cli close-all
playwright-cli kill-all

# Conectar a browser externo vía CDP
playwright-cli attach --cdp=chrome
playwright-cli attach --cdp=http://localhost:9222

# Opciones de apertura
playwright-cli open --browser=firefox
playwright-cli open --browser=webkit
playwright-cli open --mobile
playwright-cli open --profile=/path/to/profile
playwright-cli open --config=my-config.json
```

**Referencia:** [references/session-management.md](references/session-management.md)

### Output Raw y JSON

```bash
# --raw: elimina metadata, retorna solo el valor
playwright-cli --raw eval "JSON.stringify([...document.querySelectorAll('a')].map(a => a.href))" > links.json
playwright-cli --raw snapshot > before.yml
playwright-cli --raw generate-locator e5

# --json: output estructurado como JSON
playwright-cli list --json
```

---

## Pilar 4 — Buenas Prácticas y Auditoría

### Localizadores — Orden de preferencia

1. **`getByRole`** — más robusto; refleja cómo usuarios y asistive tech perciben la página.
2. **`getByLabel`**, **`getByPlaceholder`** — para formularios con labels.
3. **`getByText`**, **`getByTitle`** — para texto visible.
4. **`getByTestId`** — cuando los semánticos no son posibles; configurar `testIdAttribute`.
5. **`locator('css=...')`**, **`locator('xpath=...')`** — último recurso.

**Anti-patrones prohibidos:**

| Anti-patrón | Problema | Solución |
|---|---|---|
| `page.locator('.btn-primary')` | Frágil, acoplado a implementación | `page.getByRole('button', { name: 'Submit' })` |
| `page.locator('#dynamic-id-123')` | Se rompe si los IDs cambian | Usar role, text o test-id estables |
| Testear detalles de implementación | Se rompe al refactorizar | Testear comportamiento visible |

**Referencia:** [references/locators.md](references/locators.md)

### Aserciones y Esperas

- **Siempre usar web-first assertions** (auto-retry):
  ```typescript
  await expect(page.getByRole('button')).toBeVisible();
  await expect(page.getByRole('heading')).toHaveText('Welcome');
  await expect(page.getByLabel('Email')).toHaveValue('user@example.com');
  await expect(page.getByRole('checkbox')).toBeChecked();
  await expect(page.getByRole('listitem')).toHaveCount(5);
  ```

- **NUNCA** usar `page.waitForTimeout()` — usar auto-waiting o `waitForResponse`.
- **NUNCA** usar `networkidle` como espera en fix de tests.

- **Polling legítimo:**
  ```typescript
  await expect(async () => {
    const res = await page.request.get('/api/status');
    expect(res.status()).toBe(200);
  }).toPass({ timeout: 30000 });
  ```

**Referencia:** [references/assertions-waiting.md](references/assertions-waiting.md)

### Page Object Model

```typescript
// pages/login.page.ts
import { Page, Locator, expect } from '@playwright/test';
export class LoginPage {
  readonly emailInput: Locator;
  readonly passwordInput: Locator;
  readonly submitButton: Locator;
  constructor(page: Page) {
    this.emailInput = page.getByLabel('Email');
    this.passwordInput = page.getByLabel('Password');
    this.submitButton = page.getByRole('button', { name: 'Sign in' });
  }
  async login(email: string, password: string) {
    await this.emailInput.fill(email);
    await this.passwordInput.fill(password);
    await this.submitButton.click();
  }
}
```

**Reglas de POM:**
- Localizadores en el Page Object, aserciones en el test.
- Métodos descriptivos: `submitOrder()` no `clickButton()`.
- Retornar nuevo Page Object al navegar.
- Usar fixtures para inyectar POM en tests.
- No hacer el Page Object demasiado grande — dividir en componentes.

**Referencia:** [references/page-object-model.md](references/page-object-model.md)

### Estructura de Suite y Configuración

```typescript
// playwright.config.ts
export default defineConfig({
  testDir: './tests',
  fullyParallel: true,
  forbidOnly: !!process.env.CI,
  retries: process.env.CI ? 2 : 0,
  workers: process.env.CI ? 1 : undefined,
  reporter: [['html'], ['list']],
  use: {
    baseURL: 'http://localhost:3000',
    trace: 'on-first-retry',
    screenshot: 'only-on-failure',
  },
});
```

**Tags y filtrado:**
```typescript
test('login @smoke @auth', async ({ page }) => { ... });
```
```bash
npx playwright test --grep @smoke
npx playwright test --grep-invert @slow
```

**Estructura de directorios:**
```
tests/
├── pages/       # Page Objects
├── components/  # Componentes UI reutilizables
├── fixtures/    # Custom fixtures
└── specs/       # Spec files con plan.md
```

**Referencia:** [references/test-suite-structure.md](references/test-suite-structure.md)

---

## Tareas Específicas

| Tarea | Referencia |
|-------|------------|
| Explorar sitio y documentar flujos | [references/exploration.md](references/exploration.md) |
| Plan → Generate → Heal de tests | [references/test-generation.md](references/test-generation.md) |
| Localizadores robustos y anti-patrones | [references/locators.md](references/locators.md) |
| Aserciones web-first y estrategias de espera | [references/assertions-waiting.md](references/assertions-waiting.md) |
| Page Object Model y componentes | [references/page-object-model.md](references/page-object-model.md) |
| Estructura de suite, tags, configuración | [references/test-suite-structure.md](references/test-suite-structure.md) |
| Mocking de red y APIs | [references/request-mocking.md](references/request-mocking.md) |
| Gestión de sesiones de browser | [references/session-management.md](references/session-management.md) |
| Storage: cookies, localStorage, sessionStorage | [references/storage-state.md](references/storage-state.md) |
| Tracing de Playwright | [references/tracing.md](references/tracing.md) |
| Grabación de video | [references/video-recording.md](references/video-recording.md) |
| Atributos de elementos y localizadores desde ref | [references/element-attributes.md](references/element-attributes.md) |
| Ejecución de código arbitrario en browser | [references/running-code.md](references/running-code.md) |
