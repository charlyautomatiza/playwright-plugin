---
name: playwright-master
description: >
  Consolidated Playwright skill for web exploration, robust locator discovery,
  TypeScript test generation with @playwright/test, and CLI-based execution,
  debugging, tracing, video capture, routing/mocking, and storage/session
  management. Use this whenever users ask to explore a site, generate or heal
  Playwright tests, debug flaky tests, or run browser automation from CLI.
allowed-tools: Bash(playwright-cli:*) Bash(npx:*) Bash(npm:*)
---

# Playwright Master

Self-contained skill. Operational guidance and evidence are in this folder and its local references.

## Code Modification Guardrail

- Never modify application code under test (frontend or backend source code).
- In on-the-fly mode, do not edit project code files; only generate runtime evidence artifacts.
- In test-code mode, only create or modify Playwright testing code and related testing artifacts.
- Allowed edits in test-code mode are limited to Playwright test files, test fixtures/page objects, Playwright config, and testing evidence docs.
- Do not modify product implementation files (for example: app source, backend source, infrastructure, database scripts, or business logic modules).

## Prerequisites

Install required dependencies before running examples with imports:

```bash
npm install -D @playwright/test@latest
```

Install Playwright CLI if you want to use `playwright-cli` commands directly:

```bash
npm install -g @playwright/cli@latest
```

## Validation Basis

- Sources:
  - https://github.com/microsoft/playwright-cli
  - https://www.npmjs.com/package/@playwright/cli
- Live CLI verification executed with:
  - `npm_config_cache="$TMPDIR/npm-cache" npx -y @playwright/cli@latest --help`
  - `npm_config_cache="$TMPDIR/npm-cache" npx -y @playwright/cli@latest --help <command>`
- Checked version: `@playwright/cli@0.1.17`
- Checked date: `2026-07-27`

## Quick Start

```bash
# Open browser and navigate
playwright-cli open example.com
playwright-cli snapshot

# Interact with an element by snapshot ref
playwright-cli click e15
playwright-cli fill e3 "user@example.com" --submit

# Generate a stable locator
playwright-cli --raw generate-locator e3

# Close browser
playwright-cli close
```

## Browser Execution Policy

- Before opening the browser, validate whether the target frontend is already reachable.
- If reachable, do not run any start command and proceed directly.
- If unreachable, use the frontend start command only as fallback when it is user-approved.
- Re-check readiness after startup attempt; if still unreachable, stop and report blocker evidence.
- For interactive browser flows, use Playwright CLI with an external browser window.
- Default browser: Chrome (`playwright-cli open <url> --browser=chrome`).
- Fallback only when Chrome is unavailable: Chromium (`--browser=chromium`).
- Do not use embedded editor/browser tooling unless the user explicitly asks for it.

## Pillar 1: Website Exploration

### When to use

Use this when the user provides a URL and asks to explore key flows, discover stable locators, and propose tests.

### Exploration flow

1. Validate target frontend readiness first; only if not reachable, run the approved start command as fallback and re-check readiness.
2. Open target URL with `playwright-cli open <url> --browser=chrome`.
3. Explore 3 to 5 critical user flows.
4. For each flow, document:
   - User interactions (click, fill, submit, navigate).
   - Relevant UI elements with robust locators.
   - Observable outcomes (URL, text, states).
5. Close browser context with `playwright-cli close`.
6. Deliver concise findings plus proposed test scenarios.

### Exploration commands

```bash
playwright-cli open my-app.com
playwright-cli snapshot
playwright-cli snapshot --depth=4
playwright-cli find "Sign in"
playwright-cli find --regex "/sign (in|up)/i"
playwright-cli --raw generate-locator e5
playwright-cli eval "el => el.id" e5
playwright-cli eval "el => el.getAttribute('data-testid')" e5
playwright-cli highlight e5
playwright-cli show --annotate
playwright-cli close
```

Reference: [references/exploration.md](references/exploration.md)

## Pillar 2: Test Generation (Plan -> Generate -> Heal)

### Mandatory rules

- Do not generate final code before reproducing steps in the browser.
- Execute steps one by one using CLI/MCP.
- Emit TypeScript tests using `@playwright/test`.
- Keep one scenario per spec file.
- Run tests and iterate until passing.

### Planning

```bash
test -f playwright.config.ts || npx --no-install playwright --version
npm init playwright@latest
PLAYWRIGHT_HTML_OPEN=never npx playwright test tests/seed.spec.ts --debug=cli
playwright-cli attach tw-XXXX
playwright-cli resume
playwright-cli snapshot
```

### Generate

```bash
PLAYWRIGHT_HTML_OPEN=never npx playwright test tests/seed.spec.ts --debug=cli
playwright-cli attach tw-XXXX
playwright-cli snapshot
playwright-cli fill e3 "value"
playwright-cli click e7
PLAYWRIGHT_HTML_OPEN=never npx playwright test tests/<group>/<scenario>.spec.ts
```

### Heal

```bash
PLAYWRIGHT_HTML_OPEN=never npx playwright test
PLAYWRIGHT_HTML_OPEN=never npx playwright test tests/<group>/<scenario>.spec.ts:<line> --debug=cli
playwright-cli attach tw-XXXX
playwright-cli snapshot
playwright-cli console
playwright-cli requests
playwright-cli show --annotate
```

- Never fix failures with `waitForTimeout()` or arbitrary sleeps.
- If behavior change is intentional vs regression, confirm with user before rewriting specs.

Reference: [references/test-generation.md](references/test-generation.md)

## Pillar 3: CLI Execution and Debugging

### Core commands

```bash
playwright-cli open
playwright-cli goto playwright.dev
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
playwright-cli eval "document.title"
playwright-cli dialog-accept
playwright-cli dialog-dismiss
playwright-cli resize 1920 1080
playwright-cli close
```

### Navigation

```bash
playwright-cli go-back
playwright-cli go-forward
playwright-cli reload
```

### Keyboard and mouse

```bash
playwright-cli press Enter
playwright-cli keydown Shift
playwright-cli keyup Shift
playwright-cli mousemove 150 300
playwright-cli mousedown
playwright-cli mouseup
playwright-cli mousewheel 0 100
```

### Save artifacts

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
playwright-cli tab-new example.com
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

Reference: [references/storage-state.md](references/storage-state.md)

### Network mocking

```bash
playwright-cli route "**/*.jpg" --status=404
playwright-cli route "api.example.com/**" --body='{"mock": true}'
playwright-cli route-list
playwright-cli unroute "**/*.jpg"
playwright-cli unroute
```

Reference: [references/request-mocking.md](references/request-mocking.md)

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
playwright-cli --raw generate-locator e5
playwright-cli highlight e5
playwright-cli highlight e5 --style="outline: 3px dashed red"
playwright-cli highlight --hide
```

References:
- [references/tracing.md](references/tracing.md)
- [references/video-recording.md](references/video-recording.md)
- [references/running-code.md](references/running-code.md)

### Sessions and external browser attach

```bash
playwright-cli -s=mysession open example.com --persistent
playwright-cli -s=mysession click e6
playwright-cli -s=mysession close
playwright-cli list
playwright-cli close-all
playwright-cli kill-all

playwright-cli attach --cdp=chrome
playwright-cli attach --cdp=localhost:9222
playwright-cli open --browser=firefox
playwright-cli open --browser=webkit
playwright-cli open --mobile
playwright-cli open --profile=/path/to/profile
playwright-cli open --config=my-config.json
```

Reference: [references/session-management.md](references/session-management.md)

## Pillar 4: Best Practices and Quality Audit

### Locator order

1. `getByRole`
2. `getByLabel`, `getByPlaceholder`
3. `getByText`, `getByTitle`
4. `getByTestId`
5. `locator('css=...')` and `locator('xpath=...')` as last resort

Reference: [references/locators.md](references/locators.md)

### Assertions and waits

- Prefer web-first assertions with auto-retry.
- Do not use `waitForTimeout()` as synchronization strategy.
- Avoid `networkidle` as a generic fix.
- Use `expect.poll` or `expect(...).toPass()` for legitimate polling.

Reference: [references/assertions-waiting.md](references/assertions-waiting.md)

### Page Object Model

```typescript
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

Reference: [references/page-object-model.md](references/page-object-model.md)

### Suite configuration

Use robust CI defaults and tagging strategy documented in:
[references/test-suite-structure.md](references/test-suite-structure.md)

## Task References

| Task | Reference |
|---|---|
| Explore site and map flows | [references/exploration.md](references/exploration.md) |
| Plan -> Generate -> Heal tests | [references/test-generation.md](references/test-generation.md) |
| Robust locators and anti-patterns | [references/locators.md](references/locators.md) |
| Web-first assertions and waits | [references/assertions-waiting.md](references/assertions-waiting.md) |
| Page Object Model and components | [references/page-object-model.md](references/page-object-model.md) |
| Suite structure, tags, config | [references/test-suite-structure.md](references/test-suite-structure.md) |
| Request mocking | [references/request-mocking.md](references/request-mocking.md) |
| Session management | [references/session-management.md](references/session-management.md) |
| Storage state and cookies | [references/storage-state.md](references/storage-state.md) |
| Tracing | [references/tracing.md](references/tracing.md) |
| Video recording | [references/video-recording.md](references/video-recording.md) |
| Element attributes | [references/element-attributes.md](references/element-attributes.md) |
| Run custom browser code | [references/running-code.md](references/running-code.md) |