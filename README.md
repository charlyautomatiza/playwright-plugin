# playwright-plugin

Repositorio de la skill consolidada **`playwright-master`** para Claude Code — unificación de cuatro skills de Playwright en un único plugin coherente.

## ¿Qué incluye?

| Archivo | Descripción |
|---------|-------------|
| [`PRD.md`](PRD.md) | Product Requirement Document completo con evidencia extraída de los 4 repositorios fuente, matriz de desduplicación, requerimientos funcionales, arquitectura y reglas de negocio. |
| [`skills/playwright-master/SKILL.md`](skills/playwright-master/SKILL.md) | Definición de la skill consolidada lista para usar con el Skill Creator de Claude Code. |
| [`skills/playwright-master/references/`](skills/playwright-master/references/) | Referencias técnicas detalladas organizadas por área. |

## Fuentes Analizadas

| Skill | Repositorio fuente |
|-------|--------------------|
| `playwright-cli` | [microsoft/playwright-cli](https://github.com/microsoft/playwright-cli) |
| `playwright-best-practices` | [currents-dev/playwright-best-practices-skill](https://github.com/currents-dev/playwright-best-practices-skill) |
| `playwright-generate-test` | [github/awesome-copilot](https://github.com/github/awesome-copilot) → `skills/playwright-generate-test/` |
| `playwright-explore-website` | [github/awesome-copilot](https://github.com/github/awesome-copilot) → `skills/playwright-explore-website/` |

## Los 4 Pilares del Plugin

1. **Exploración/Inspección de UI** — navegar sitios, identificar flujos, documentar localizadores robustos.
2. **Generación de Tests** — workflow plan → generate → heal con código TypeScript real ejecutado en browser.
3. **Ejecución y Debugging con CLI** — todos los comandos de `playwright-cli`: open, goto, snapshot, tracing, video, network mocking, storage.
4. **Auditoría y Buenas Prácticas** — localizadores correctos, esperas, Page Object Model, aislamiento de tests, CI/CD, accesibilidad, rendimiento, seguridad.

## Uso Rápido

Instalar la skill en Claude Code:

```bash
claude skills add --skill playwright-master
```

Activadores de ejemplo:

- _"Explora este sitio: https://mi-app.com"_
- _"Genera un test para: usuario hace login y ve el dashboard"_
- _"Repara los tests en fallo"_
- _"Revisa mis tests de Playwright y aplica buenas prácticas"_
- _"Mockea la API /api/users para mis tests"_