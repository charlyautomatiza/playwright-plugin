# PRD — Plugin Consolidado de Playwright para Claude Code

**Nombre propuesto:** `playwright-master`
**Autor:** Arquitecto de Software Principal / Especialista en Test Automation
**Fecha:** 2026-07-23
**Repositorios fuente analizados:**

| # | Skill | Repositorio |
|---|-------|-------------|
| 1 | `playwright-cli` | [microsoft/playwright-cli](https://github.com/microsoft/playwright-cli) |
| 2 | `playwright-best-practices` | [currents-dev/playwright-best-practices-skill](https://github.com/currents-dev/playwright-best-practices-skill) |
| 3 | `playwright-generate-test` | [github/awesome-copilot](https://github.com/github/awesome-copilot) → `skills/playwright-generate-test/` |
| 4 | `playwright-explore-website` | [github/awesome-copilot](https://github.com/github/awesome-copilot) → `skills/playwright-explore-website/` |

---

## 1. Visión General del Plugin

### Nombre propuesto

**`playwright-master`**

### Descripción corta

Skill consolidada para Claude Code que unifica las capacidades de cuatro skills de Playwright en un único punto de entrada. Permite explorar sitios web, generar tests automatizados, ejecutar suites con debugging avanzado y aplicar buenas prácticas y auditoría de calidad, todo desde una interfaz coherente.

### Alcance

- **Pilar 1 — Exploración/Inspección de UI:** navegar un sitio, identificar flujos clave, documentar localizadores robustos y proponer casos de test. Unifica `playwright-explore-website` (github/awesome-copilot) con las capacidades de snapshot/find/highlight del `playwright-cli` (microsoft/playwright-cli).
- **Pilar 2 — Generación de Tests:** a partir de un escenario o de la exploración previa, ejecutar paso a paso las acciones del usuario con Playwright CLI/MCP y emitir código TypeScript (`@playwright/test`) que se guarda, ejecuta e itera hasta pasar. Consolida `playwright-generate-test` (github/awesome-copilot) con el workflow `plan → generate → heal` del `playwright-cli`.
- **Pilar 3 — Ejecución, Debugging y CLI:** exponer todos los comandos del `playwright-cli` (open, goto, click, snapshot, tracing, video, network mocking, etc.) para depurar tests en fallo, reproducir bugs y ejecutar suites contra browsers reales.
- **Pilar 4 — Auditoría, Buenas Prácticas y Refactorización:** aplicar las reglas de `playwright-best-practices` (currents-dev) al código existente: localizadores correctos, manejo de esperas, Page Object Model, aislamiento de tests, CI/CD y cobertura de accesibilidad/rendimiento/seguridad.

---

## 2. Matriz de Evidencia Extraída

> Toda entrada cita la ruta exacta del archivo fuente en el repositorio correspondiente.

### 2.1 Pilar 1 — Exploración/Inspección de UI

| Funcionalidad | Fuente | Archivo |
|---|---|---|
| Navegar a una URL con Playwright MCP | awesome-copilot (playwright-explore-website) | `skills/playwright-explore-website/SKILL.md` |
| Identificar 3–5 flujos o features del sitio | awesome-copilot (playwright-explore-website) | `skills/playwright-explore-website/SKILL.md` |
| Documentar interacciones UI, localizadores y outcomes esperados | awesome-copilot (playwright-explore-website) | `skills/playwright-explore-website/SKILL.md` |
| Cerrar el contexto del browser al terminar | awesome-copilot (playwright-explore-website) | `skills/playwright-explore-website/SKILL.md` |
| Proponer y generar test cases a partir de exploración | awesome-copilot (playwright-explore-website) | `skills/playwright-explore-website/SKILL.md` |
| Capturar snapshot completo de la página (accesibilidad) | microsoft/playwright-cli | `skills/playwright-cli/SKILL.md` (sección "Snapshots") |
| Buscar texto/elementos en el snapshot (`find`, `find --regex`) | microsoft/playwright-cli | `skills/playwright-cli/SKILL.md` (sección "Snapshots") |
| Resaltar elementos con overlay visual (`highlight`) | microsoft/playwright-cli | `skills/playwright-cli/SKILL.md` (sección "DevTools") |
| Obtener atributos de un elemento (`eval "el => el.id"`, `generate-locator`) | microsoft/playwright-cli | `skills/playwright-cli/SKILL.md` (sección "DevTools") + `references/element-attributes.md` |
| Revisión interactiva de UI con anotaciones del usuario (`show --annotate`) | microsoft/playwright-cli | `skills/playwright-cli/SKILL.md` (sección "Example: Interactive session") |
| Emular dispositivos móviles (`--mobile`, `--device`) | microsoft/playwright-cli | `skills/playwright-cli/SKILL.md` (sección "Open parameters") |

### 2.2 Pilar 2 — Generación de Tests

| Funcionalidad | Fuente | Archivo |
|---|---|---|
| No generar código sin completar todos los pasos primero | awesome-copilot (playwright-generate-test) | `skills/playwright-generate-test/SKILL.md` |
| Ejecutar pasos uno a uno con las herramientas del MCP | awesome-copilot (playwright-generate-test) | `skills/playwright-generate-test/SKILL.md` |
| Emitir test TypeScript usando `@playwright/test` tras completar los pasos | awesome-copilot (playwright-generate-test) | `skills/playwright-generate-test/SKILL.md` |
| Guardar el test generado en el directorio `tests/` | awesome-copilot (playwright-generate-test) | `skills/playwright-generate-test/SKILL.md` |
| Ejecutar el test e iterar hasta que pase | awesome-copilot (playwright-generate-test) | `skills/playwright-generate-test/SKILL.md` |
| Workflow plan → generate → heal (plan en `specs/<feature>.plan.md`) | microsoft/playwright-cli | `skills/playwright-cli/references/test-generation.md` (secciones 1, 2, 3) |
| Explorar la app con el seed test (`--debug=cli`, `attach tw-XXXX`) | microsoft/playwright-cli | `skills/playwright-cli/references/test-generation.md` (sección 1.3) |
| Seed test mínimo: navegar a la URL base | microsoft/playwright-cli | `skills/playwright-cli/references/test-generation.md` (sección 1.2) |
| Preferir fixtures compartidas para reutilizar el seed | microsoft/playwright-cli | `skills/playwright-cli/references/test-generation.md` (sección 1.2) |
| Un test por archivo; nombre kebab-case igual al nombre del escenario | microsoft/playwright-cli | `skills/playwright-cli/references/test-generation.md` (sección 2.2) |
| Generar localizadores semánticos (role-based) desde snapshot | microsoft/playwright-cli | `skills/playwright-cli/references/test-generation.md` (sección 0) |
| Añadir aserciones manualmente tras acciones (`toBeVisible`, `toHaveText`, etc.) | microsoft/playwright-cli | `skills/playwright-cli/references/test-generation.md` (sección 0) |
| Diagnóstico de tests en fallo: snapshot, console, requests, show --annotate | microsoft/playwright-cli | `skills/playwright-cli/references/test-generation.md` (sección 3.2) |
| Nunca usar `page.waitForTimeout()`, `networkidle` ni sleeps como fix | microsoft/playwright-cli | `skills/playwright-cli/references/test-generation.md` (sección 3.3) |
| Marcar test como `test.fixme()` si el bug es confirmado por el usuario | microsoft/playwright-cli | `skills/playwright-cli/references/test-generation.md` (sección 3.5) |

### 2.3 Pilar 3 — Ejecución, Debugging y CLI

| Funcionalidad | Fuente | Archivo |
|---|---|---|
| Apertura/cierre de sesión de browser (`open`, `close`, `close-all`, `kill-all`) | microsoft/playwright-cli | `skills/playwright-cli/SKILL.md` (sección "Core" y "Browser Sessions") |
| Navegación: `goto`, `go-back`, `go-forward`, `reload` | microsoft/playwright-cli | `skills/playwright-cli/SKILL.md` (secciones "Core" y "Navigation") |
| Interacciones: `click`, `dblclick`, `fill`, `drag`, `hover`, `select`, `upload`, `check`, `uncheck`, `press`, `type` | microsoft/playwright-cli | `skills/playwright-cli/SKILL.md` (sección "Core" y "Keyboard") |
| Mouse avanzado: `mousemove`, `mousedown`, `mouseup`, `mousewheel` | microsoft/playwright-cli | `skills/playwright-cli/SKILL.md` (sección "Mouse") |
| Capturas: `screenshot`, `screenshot --hires`, `pdf` | microsoft/playwright-cli | `skills/playwright-cli/SKILL.md` (sección "Save as") |
| Gestión de tabs: `tab-list`, `tab-new`, `tab-close`, `tab-select` | microsoft/playwright-cli | `skills/playwright-cli/SKILL.md` (sección "Tabs") |
| Storage: cookies, localStorage, sessionStorage, state-save/load | microsoft/playwright-cli | `skills/playwright-cli/SKILL.md` (sección "Storage") + `references/storage-state.md` |
| Network mocking: `route`, `route-list`, `unroute` | microsoft/playwright-cli | `skills/playwright-cli/SKILL.md` (sección "Network") + `references/request-mocking.md` |
| DevTools: `console`, `requests`, `request`, `run-code`, `run-code --filename` | microsoft/playwright-cli | `skills/playwright-cli/SKILL.md` (sección "DevTools") + `references/running-code.md` |
| Tracing: `tracing-start`, `tracing-stop` | microsoft/playwright-cli | `skills/playwright-cli/SKILL.md` (sección "DevTools") + `references/tracing.md` |
| Video recording: `video-start`, `video-chapter`, `video-stop`, `video-show-actions` | microsoft/playwright-cli | `skills/playwright-cli/SKILL.md` (sección "DevTools") + `references/video-recording.md` |
| Gestión de sesiones nombradas (`-s=name`) | microsoft/playwright-cli | `skills/playwright-cli/SKILL.md` (sección "Browser Sessions") + `references/session-management.md` |
| Conectar a Chrome/Edge vía CDP (`attach --cdp`) | microsoft/playwright-cli | `skills/playwright-cli/SKILL.md` (sección "Open parameters") |
| Opción `--raw` para pipear output | microsoft/playwright-cli | `skills/playwright-cli/SKILL.md` (sección "Raw output") |
| Opción `--json` para output estructurado | microsoft/playwright-cli | `skills/playwright-cli/SKILL.md` (sección "Raw output") |

### 2.4 Pilar 4 — Auditoría, Buenas Prácticas y Refactorización

| Funcionalidad/Regla | Fuente | Archivo |
|---|---|---|
| Orden de preferencia de localizadores (role → label → text → testId → CSS/XPath) | currents-dev/playwright-best-practices-skill | `playwright-best-practices/core/locators.md` |
| Uso de `getByRole` como localizador más robusto | currents-dev/playwright-best-practices-skill | `playwright-best-practices/core/locators.md` |
| Anti-patrones de localizadores (IDs dinámicos, CSS frágil) | currents-dev/playwright-best-practices-skill | `playwright-best-practices/core/locators.md` |
| Auto-waiting de Playwright (no usar `waitForTimeout`) | currents-dev/playwright-best-practices-skill | `playwright-best-practices/core/assertions-waiting.md` |
| Web-first assertions (`expect(locator).toBeVisible()`, etc.) vs genéricas | currents-dev/playwright-best-practices-skill | `playwright-best-practices/core/assertions-waiting.md` |
| Uso de `toPass()` y `expect.poll()` para polling | currents-dev/playwright-best-practices-skill | `playwright-best-practices/core/assertions-waiting.md` |
| Page Object Model: estructura, clases, componentes, factory functions | currents-dev/playwright-best-practices-skill | `playwright-best-practices/core/page-object-model.md` |
| Estructura de directorios recomendada (`pages/`, `components/`, `fixtures/`, `specs/`) | currents-dev/playwright-best-practices-skill | `playwright-best-practices/core/page-object-model.md` |
| Estructura del test suite (E2E, Component, API, Visual) | currents-dev/playwright-best-practices-skill | `playwright-best-practices/core/test-suite-structure.md` |
| Tags de test (`@smoke`, `@critical`, `@e2e`) y filtrado con `--grep` | currents-dev/playwright-best-practices-skill | `playwright-best-practices/core/test-suite-structure.md` + `playwright-best-practices/core/test-tags.md` |
| `playwright.config.ts` esencial: `fullyParallel`, `retries`, `trace`, `baseURL` | currents-dev/playwright-best-practices-skill | `playwright-best-practices/core/test-suite-structure.md` + `playwright-best-practices/core/configuration.md` |
| `forbidOnly: !!process.env.CI` en CI | currents-dev/playwright-best-practices-skill | `playwright-best-practices/core/test-suite-structure.md` |
| API mocking con `page.route()` y `route.fulfill()` | currents-dev/playwright-best-practices-skill | `playwright-best-practices/core/test-suite-structure.md` |
| Tests de accesibilidad (axe-core) | currents-dev/playwright-best-practices-skill | `playwright-best-practices/testing-patterns/accessibility.md` |
| Tests de rendimiento (Web Vitals, Lighthouse) | currents-dev/playwright-best-practices-skill | `playwright-best-practices/testing-patterns/performance-testing.md` |
| Tests de seguridad (XSS, CSRF, auth) | currents-dev/playwright-best-practices-skill | `playwright-best-practices/testing-patterns/security-testing.md` |
| Tests visuales con `toHaveScreenshot()` | currents-dev/playwright-best-practices-skill | `playwright-best-practices/testing-patterns/visual-regression.md` |
| Fixtures y hooks (`beforeEach`, `afterEach`, custom fixtures) | currents-dev/playwright-best-practices-skill | `playwright-best-practices/core/fixtures-hooks.md` |
| Test isolation: cada test independiente, sin dependencias entre tests | currents-dev/playwright-best-practices-skill | `playwright-best-practices/core/test-suite-structure.md` |
| Configurar `testIdAttribute` en `playwright.config.ts` | currents-dev/playwright-best-practices-skill | `playwright-best-practices/core/locators.md` |
| Soft assertions (`expect.soft()`) para verificar múltiples elementos | currents-dev/playwright-best-practices-skill | `playwright-best-practices/core/assertions-waiting.md` |

---

## 3. Requerimientos Funcionales

### RF-01: Exploración de Sitio Web con Documentación

**Activador:** Usuario provee una URL y solicita exploración del sitio.

**Flujo:**
1. Navegar a la URL con Playwright MCP o `playwright-cli open <url>`.
2. Identificar y explorar 3–5 flujos o features centrales del sitio.
3. Documentar para cada flujo:
   - Interacciones de usuario (click, fill, submit…).
   - Elementos UI relevantes con sus localizadores robustos.
   - Outcomes esperados observables.
4. Cerrar el contexto del browser al terminar.
5. Entregar resumen conciso de hallazgos.
6. Proponer y generar casos de test a partir de la exploración.

**Fuente:** `skills/playwright-explore-website/SKILL.md` (awesome-copilot); `skills/playwright-cli/SKILL.md` (microsoft/playwright-cli).

---

### RF-02: Generación de Test desde Escenario

**Activador:** Usuario provee un escenario de test (o no, y se le solicita).

**Flujo:**
1. Si no se provee escenario, solicitar al usuario.
2. Ejecutar cada paso del escenario uno a uno con Playwright MCP/CLI.
3. NO generar código antes de completar todos los pasos.
4. Tras completar todos los pasos, emitir test TypeScript usando `@playwright/test`.
5. Guardar el archivo en el directorio `tests/`.
6. Ejecutar el test e iterar hasta que pase.

**Fuente:** `skills/playwright-generate-test/SKILL.md` (awesome-copilot); `skills/playwright-cli/references/test-generation.md` (microsoft/playwright-cli).

---

### RF-03: Workflow Plan → Generate → Heal

**Activador:** Usuario solicita generar o reparar tests de una feature completa.

**Sub-flujos:**

#### RF-03a: Planning
- Verificar que el workspace tiene Playwright instalado (`test -f playwright.config.ts` o `npx --no-install playwright --version`).
- Si no existe, inicializar: `npm init playwright@latest`.
- Crear o localizar un seed test mínimo (`tests/seed.spec.ts`).
- Explorar la app vía `PLAYWRIGHT_HTML_OPEN=never npx playwright test tests/seed.spec.ts --debug=cli` + `playwright-cli attach tw-XXXX`.
- Escribir spec file en `specs/<feature>.plan.md` con escenarios en formato estructurado.

#### RF-03b: Generation
- Para cada escenario del spec, arrancar el seed, ejecutar pasos con `playwright-cli`, recolectar el código TypeScript generado.
- Escribir test file (un test por archivo, nombre kebab-case, importar desde `./fixtures` si existe).
- Ejecutar `PLAYWRIGHT_HTML_OPEN=never npx playwright test tests/<group>/<scenario>.spec.ts`.

#### RF-03c: Healing
- Identificar tests en fallo con `PLAYWRIGHT_HTML_OPEN=never npx playwright test`.
- Depurar uno a uno: `--debug=cli` + attach, luego `snapshot`, `console`, `requests`.
- Corregir el test (localizador, aserción, paso, dato).
- Reconciliar con el spec si el cambio es de comportamiento de usuario.
- Si no está claro si es regresión o cambio intencional, **preguntar al usuario** antes de modificar el spec.

**Fuente:** `skills/playwright-cli/references/test-generation.md` (microsoft/playwright-cli).

---

### RF-04: Ejecución y Debugging de Browser

**Activador:** Usuario solicita explorar una URL, reproducir un bug, o depurar una suite.

**Capacidades expuestas:**
- Abrir/cerrar browsers: `playwright-cli open`, `close`, `close-all`, `kill-all`.
- Navegar: `goto`, `go-back`, `go-forward`, `reload`.
- Interactuar: `click`, `dblclick`, `fill --submit`, `drag`, `hover`, `select`, `upload`, `check`, `uncheck`.
- Teclado: `press`, `keydown`, `keyup`.
- Mouse: `mousemove`, `mousedown`, `mouseup`, `mousewheel`.
- Snapshots: `snapshot`, `snapshot --depth`, `snapshot --boxes`, `find "texto"`, `find --regex`.
- Screenshots y PDFs: `screenshot`, `screenshot --hires`, `pdf`.
- Tabs múltiples: `tab-list`, `tab-new`, `tab-close`, `tab-select`.
- Storage: cookies, localStorage, sessionStorage (`state-save`, `state-load`).
- Network: `route`, `route-list`, `unroute`.
- DevTools: `console`, `requests`, `run-code`, `eval`.
- Tracing: `tracing-start`, `tracing-stop`.
- Video: `video-start`, `video-chapter`, `video-stop`.
- Sesiones nombradas: `-s=<name>`.
- Conexión a browser vía CDP: `attach --cdp`.
- UI review interactiva: `show --annotate`.

**Fuente:** `skills/playwright-cli/SKILL.md` (microsoft/playwright-cli) + referencias `references/`.

---

### RF-05: Auditoría y Aplicación de Buenas Prácticas

**Activador:** Usuario solicita revisar, refactorizar o auditar sus tests de Playwright.

**Capacidades:**
- Validar localizadores: detectar uso de CSS frágiles, IDs dinámicos y proponer alternativas con `getByRole`, `getByLabel`, `getByTestId`.
- Detectar anti-patrones de espera (`waitForTimeout`, `networkidle`) y proponer alternativas con auto-waiting y web-first assertions.
- Revisar estructura POM: proponer Page Objects con localizadores encapsulados, métodos descriptivos, componentes reutilizables.
- Auditar aislamiento de tests: detectar dependencias entre tests y proponer fixtures independientes.
- Revisar configuración de `playwright.config.ts`: `fullyParallel`, `retries`, `trace`, `forbidOnly`.
- Sugerir tags (`@smoke`, `@critical`) y `--grep` para filtrado.
- Proponer tests de accesibilidad (axe-core), rendimiento (Web Vitals) y seguridad (XSS, CSRF) según contexto.
- Sugerir tests de regresión visual con `toHaveScreenshot()`.

**Fuente:** toda la carpeta `playwright-best-practices/` (currents-dev/playwright-best-practices-skill).

---

### RF-06: Generación de Localizadores Robustos

**Activador:** Usuario solicita el localizador de un elemento visto en snapshot.

**Flujo:**
1. Tomar snapshot de la página (`playwright-cli snapshot`).
2. Identificar el elemento por ref (p.ej. `e15`).
3. Generar localizador: `playwright-cli generate-locator e15 --raw`.
4. Evaluar atributos adicionales: `playwright-cli eval "el => el.getAttribute('data-testid')" e15`.
5. Retornar el localizador en orden de preferencia: role → label → placeholder → text → testId → CSS.

**Fuente:** `skills/playwright-cli/SKILL.md` + `references/element-attributes.md` (microsoft/playwright-cli); `playwright-best-practices/core/locators.md` (currents-dev).

---

### RF-07: Mocking de Red y APIs

**Activador:** Usuario necesita interceptar/modificar requests para sus tests.

**Capacidades:**
- Interceptar rutas: `playwright-cli route "**/*.jpg" --status=404`.
- Mock con body JSON: `playwright-cli route "https://api.example.com/**" --body='{"mock": true}'`.
- Listar rutas activas: `playwright-cli route-list`.
- Eliminar rutas: `playwright-cli unroute`.
- En tests: `page.route()` + `route.fulfill()` con status, json, delay.

**Fuente:** `skills/playwright-cli/SKILL.md` + `references/request-mocking.md` (microsoft/playwright-cli); `playwright-best-practices/core/test-suite-structure.md` (currents-dev).

---

## 4. Arquitectura y Diseño Técnico para Claude Code

### 4.1 Estructura de Archivos del Plugin

```
playwright-master/
├── SKILL.md                         # Definición principal del skill para Claude Code
└── references/
    ├── exploration.md               # Guía de exploración de sitios web
    ├── test-generation.md           # Workflow plan → generate → heal (heredado de playwright-cli)
    ├── locators.md                  # Estrategias de localizadores (heredado de best-practices)
    ├── assertions-waiting.md        # Aserciones y esperas (heredado de best-practices)
    ├── page-object-model.md         # POM y componentes (heredado de best-practices)
    ├── test-suite-structure.md      # Estructura de suites, tags, configuración (heredado de best-practices)
    ├── request-mocking.md           # Mocking de red (heredado de playwright-cli)
    ├── session-management.md        # Gestión de sesiones de browser (heredado de playwright-cli)
    ├── storage-state.md             # Storage: cookies, localStorage (heredado de playwright-cli)
    ├── tracing.md                   # Tracing de Playwright (heredado de playwright-cli)
    ├── video-recording.md           # Video recording (heredado de playwright-cli)
    ├── element-attributes.md        # Obtención de atributos de elementos (heredado de playwright-cli)
    └── running-code.md              # Ejecución de código arbitrario (heredado de playwright-cli)
```

### 4.2 SKILL.md — Cabecera y Allowed-Tools

```yaml
---
name: playwright-master
description: >
  Skill consolidada para Playwright. Úsala para: explorar sitios web e
  identificar flujos, generar tests TypeScript con @playwright/test, ejecutar y
  depurar suites con playwright-cli, aplicar buenas prácticas de localizadores
  y POM, mockear APIs, gestionar storage/cookies, grabar trazas y videos,
  realizar revisión visual interactiva y auditar la calidad de la suite de tests.
allowed-tools: Bash(playwright-cli:*) Bash(npx:*) Bash(npm:*)
---
```

### 4.3 Comandos y Triggers Soportados

| Trigger de usuario | Pilar activado | Referencia |
|---|---|---|
| "Explora este sitio: \<url\>" | Pilar 1 — Exploración | `references/exploration.md` |
| "Genera un test para este escenario: …" | Pilar 2 — Generación | `references/test-generation.md` |
| "Crea un plan de tests para la feature X" | Pilar 2 — Planning | `references/test-generation.md` |
| "Repara los tests en fallo" / "Heal tests" | Pilar 2 — Healing | `references/test-generation.md` |
| "Abre el browser en \<url\>" / "Navega a…" | Pilar 3 — CLI | SKILL.md sección Core |
| "Toma un snapshot de la página" | Pilar 3 — CLI | SKILL.md sección Snapshots |
| "Graba un video de esta sesión" | Pilar 3 — CLI | `references/video-recording.md` |
| "Mockea la API \<endpoint\>" | Pilar 3 — Network | `references/request-mocking.md` |
| "Conecta al Chrome que está corriendo" | Pilar 3 — CLI | SKILL.md (attach --cdp) |
| "Revisa mis tests de Playwright" | Pilar 4 — Auditoría | `references/locators.md`, `references/page-object-model.md` |
| "¿Cuáles son los localizadores correctos?" | Pilar 4 — Buenas prácticas | `references/locators.md` |
| "Implementa Page Object Model en mis tests" | Pilar 4 — Refactorización | `references/page-object-model.md` |
| "Agrega tests de accesibilidad" | Pilar 4 — Auditoría | `references/test-suite-structure.md` |

### 4.4 Flujo de Trabajo Integrado (End-to-End)

```
Usuario: "Quiero tests E2E para mi app en https://mi-app.com"
    │
    ▼
[Pilar 1 — Exploración]
    playwright-cli open https://mi-app.com
    playwright-cli snapshot  →  identifica flujos
    playwright-cli show --annotate  →  usuario señala secciones clave
    │
    ▼
[Pilar 2 — Planning]
    → Escribe specs/<feature>.plan.md
    │
    ▼
[Pilar 2 — Generation]
    npx playwright test tests/seed.spec.ts --debug=cli
    playwright-cli attach tw-XXXX
    playwright-cli fill / click / snapshot ...
    → Emite test TypeScript
    → Guarda en tests/<group>/<scenario>.spec.ts
    │
    ▼
[Pilar 3 — Ejecución]
    npx playwright test
    playwright-cli tracing-start / stop
    → Si falla → Pilar 2 Heal
    │
    ▼
[Pilar 4 — Auditoría]
    → Revisa localizadores (getByRole sobre CSS)
    → Revisa esperas (auto-wait sobre waitForTimeout)
    → Propone POM si hay repetición de localizadores
    → Verifica aislamiento de tests
```

---

## 5. Reglas de Negocio y Buenas Prácticas Inyectadas

> Extraídas directamente del código fuente de los repositorios analizados. Se cita el archivo exacto de origen.

### 5.1 Localizadores

**Fuente:** `playwright-best-practices/core/locators.md` (currents-dev/playwright-best-practices-skill)

1. **Orden de preferencia obligatorio:**
   1. `getByRole` — más robusto; refleja cómo los usuarios y las tecnologías de asistencia perciben la página.
   2. `getByLabel`, `getByPlaceholder` — para inputs con labels asociados.
   3. `getByText`, `getByTitle` — para texto visible.
   4. `getByTestId` — cuando los localizadores semánticos no son posibles.
   5. `locator('css=...')`, `locator('xpath=...')` — último recurso.

2. **Anti-patrones prohibidos:**
   - `page.locator('.btn-primary')` → usar `page.getByRole('button', { name: 'Submit' })`.
   - `page.locator('#dynamic-id-123')` → usar atributos estables (role, text, test-id).
   - Testear detalles de implementación → testear comportamiento visible al usuario.

3. **Configurar `testIdAttribute`** en `playwright.config.ts` cuando se use `getByTestId`:
   ```typescript
   use: { testIdAttribute: 'data-testid' }
   ```

4. **Filtering y chaining:** usar `filter({ hasText })`, `filter({ has })`, `.nth()`, `.first()`, `.last()` para precisar sin duplicar selectors frágiles.

5. **Shadow DOM:** Playwright lo atraviesa automáticamente; no se necesita código especial en la mayoría de casos.

**Fuente adicional:** `skills/playwright-cli/references/test-generation.md` (microsoft/playwright-cli) — "Use semantic locators. The generated code uses role-based locators when possible."

---

### 5.2 Esperas y Aserciones

**Fuente:** `playwright-best-practices/core/assertions-waiting.md` (currents-dev/playwright-best-practices-skill)

6. **Siempre usar web-first assertions** (auto-retry hasta que la condición se cumpla):
   - `expect(locator).toBeVisible()`, `toHaveText()`, `toHaveValue()`, `toBeChecked()`, `toHaveCount()`.
   - NO usar aserciones genéricas de Jest/Node para elementos DOM.

7. **No usar `page.waitForTimeout()`** — es lento, frágil y arbitrario. Usar auto-waiting de Playwright o `waitForResponse`.

8. **No usar `networkidle`** como estrategia de espera en healing de tests.

9. **Polling legítimo:** usar `toPass()` o `expect.poll()` cuando el estado tarda en resolverse.

10. **Soft assertions:** usar `expect.soft()` cuando se quiere verificar múltiples condiciones sin abortar el test en la primera falla.

11. **Timeouts explícitos:** configurar `timeout` y `expect.timeout` en `playwright.config.ts`; sobreescribir por test con `test.setTimeout()` o por aserción con `{ timeout: 10000 }`.

**Fuente adicional:** `skills/playwright-cli/references/test-generation.md` (microsoft/playwright-cli) — "Never skip hooks or add sleeps as a fix. Never use `networkidle`."

---

### 5.3 Page Object Model (POM)

**Fuente:** `playwright-best-practices/core/page-object-model.md` (currents-dev/playwright-best-practices-skill)

12. **Encapsular localizadores en Page Objects** — fuente única de verdad para selectores.

13. **Estructura recomendada de directorios:**
    ```
    tests/
    ├── pages/       # Page Object classes
    ├── components/  # Reusable UI component objects
    ├── fixtures/    # Custom fixture files
    └── specs/       # Test spec files
    ```

14. **Métodos descriptivos:** `submitOrder()` en vez de `clickButton()`.

15. **Retornar nuevos Page Objects al navegar:**
    ```typescript
    async login(email, password): Promise<DashboardPage> {
      await this.emailInput.fill(email);
      await this.passwordInput.fill(password);
      await this.submitButton.click();
      return new DashboardPage(this.page);
    }
    ```

16. **No incluir aserciones en métodos del Page Object** (salvo casos muy específicos) — las aserciones van en los tests.

17. **Usar Fixtures para inyectar Page Objects** en los tests:
    ```typescript
    export const test = base.extend<Pages>({
      loginPage: async ({ page }, use) => { await use(new LoginPage(page)); },
    });
    ```

---

### 5.4 Aislamiento y Estructura de Tests

**Fuente:** `playwright-best-practices/core/test-suite-structure.md` (currents-dev/playwright-best-practices-skill) + `skills/playwright-cli/references/test-generation.md` (microsoft/playwright-cli)

18. **Cada test es independiente:** no deben depender del estado que dejó otro test.

19. **Un test por archivo** (workflow plan → generate): el nombre de archivo es kebab-case e idéntico al nombre del escenario.

20. **`test.describe`** para agrupar tests relacionados; el nombre del grupo viene del spec sin el ordinal.

21. **Importar fixtures propias** si el proyecto tiene `tests/fixtures.ts`; de lo contrario `@playwright/test`.

22. **`test.fixme()`** cuando el bug está confirmado por el usuario pero el test es correcto — nunca silenciar con skip.

---

### 5.5 Configuración de Playwright

**Fuente:** `playwright-best-practices/core/test-suite-structure.md` + `playwright-best-practices/core/configuration.md` (currents-dev/playwright-best-practices-skill)

23. **`playwright.config.ts` esencial:**
    ```typescript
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

24. **`forbidOnly: !!process.env.CI`** — evita que `test.only()` accidental rompa la CI.

25. **`retries: 2` en CI** — permite mitigar flakiness transitoria sin enmascarar bugs reales.

26. **`trace: 'on-first-retry'`** — captura trazas automáticamente en el primer retry.

---

### 5.6 Seed Test y Fixtures

**Fuente:** `skills/playwright-cli/references/test-generation.md` (microsoft/playwright-cli)

27. **Seed test mínimo:** un test que navega a la URL base, usado como punto de partida para toda exploración y generación.

28. **Fixture preferida:** mover la navegación a una fixture para que todos los escenarios la reutilicen:
    ```typescript
    export const test = baseTest.extend({
      page: async ({ page }, use) => {
        await page.goto('https://example.com/');
        await use(page);
      },
    });
    ```

29. **Siempre usar el seed/fixture, no abrir la URL directamente** con `playwright-cli` — esto captura cualquier setup personalizado definido en el test.

---

### 5.7 Tags y Filtrado

**Fuente:** `playwright-best-practices/core/test-tags.md` + `playwright-best-practices/core/test-suite-structure.md` (currents-dev/playwright-best-practices-skill)

30. **Etiquetar tests** con `@smoke`, `@critical`, `@e2e`, `@api`, `@visual`, `@slow`, etc.
    ```typescript
    test('login @smoke @auth', async ({ page }) => { ... });
    ```

31. **Ejecutar por tag:**
    ```bash
    npx playwright test --grep @smoke
    npx playwright test --grep-invert @slow
    npx playwright test --grep "@smoke|@critical"
    ```

---

### 5.8 Generación de Tests — Reglas de Código

**Fuente:** `skills/playwright-cli/references/test-generation.md` (microsoft/playwright-cli)

32. **Explorar antes de grabar:** tomar snapshots para entender la estructura de la página antes de ejecutar acciones.

33. **El código generado captura acciones, no aserciones:** las aserciones se añaden manualmente usando:
    - `toBeVisible()` — elemento renderizado y visible.
    - `toHaveText(text)` — texto del elemento.
    - `toHaveValue(value)` / `toBeEmpty()` — valor de input.
    - `toBeChecked()` / `toBeUnchecked()` — estado de checkbox.
    - `toMatchAriaSnapshot(snapshot)` — snapshot de accesibilidad parcial.

34. **`playwright-cli --raw generate-locator e5`** para obtener el localizador estable de un elemento del snapshot.

35. **`playwright-cli --raw eval "el => el.textContent" e5`** para capturar el valor esperado de una aserción de texto.

---

### 5.9 Exploración de Sitio

**Fuente:** `skills/playwright-explore-website/SKILL.md` (github/awesome-copilot)

36. **Si no se provee URL, solicitar al usuario** antes de continuar.

37. **Identificar 3–5 flujos o features centrales** durante la exploración; no explorar el sitio entero.

38. **Cerrar el contexto del browser** al finalizar la exploración.

39. **Entregable de exploración:** resumen conciso + propuesta de casos de test.

---

### 5.10 Generación de Test desde Escenario

**Fuente:** `skills/playwright-generate-test/SKILL.md` (github/awesome-copilot)

40. **No generar código prematuramente** ni basarse sólo en el escenario sin ejecutar los pasos reales.

41. **Ejecutar cada paso uno a uno** con las herramientas del MCP de Playwright.

42. **Guardar el archivo generado en el directorio `tests/`**.

43. **Ejecutar el test e iterar** hasta que pase antes de entregarlo al usuario.

---

## 6. Restricciones Técnicas Aplicadas

- Todos los comandos y reglas incluidos en este PRD están explícitamente documentados en los archivos de los repositorios fuente citados.
- No se incluyó ninguna funcionalidad inferida o inventada.
- Los comandos de `playwright-cli` se restringen a los listados en `skills/playwright-cli/SKILL.md` (microsoft/playwright-cli).
- Las reglas de buenas prácticas se restringen a los archivos de `playwright-best-practices/` (currents-dev/playwright-best-practices-skill).
- Los flujos de exploración y generación se restringen a `skills/playwright-explore-website/SKILL.md` y `skills/playwright-generate-test/SKILL.md` (github/awesome-copilot).
