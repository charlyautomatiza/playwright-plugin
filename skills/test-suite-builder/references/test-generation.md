# Test Generation (Plan -> Generate -> Heal)

Self-contained reference for the plan -> generate -> heal workflow.

End-to-end workflow for authoring and maintaining Playwright tests with `playwright-cli`.

## Prerequisites

Install dependencies before using import examples:

```bash
npm install -D @playwright/test@latest
```

Install Playwright CLI if needed:

```bash
npm install -g @playwright/cli@latest
```

## 0. How Generation Works

Each `playwright-cli` action emits equivalent TypeScript:

```bash
playwright-cli open example.com/login
playwright-cli snapshot
# Output: e1 [textbox "Email"], e2 [textbox "Password"], e3 [button "Sign In"]

playwright-cli fill e1 "user@example.com"
# Ran Playwright code:
# await page.getByRole('textbox', { name: 'Email' }).fill('user@example.com');

playwright-cli click e3
# Ran Playwright code:
# await page.getByRole('button', { name: 'Sign In' }).click();
```

### Generated Code Rules

- Generated code captures actions, not assertions. Add assertions manually.
- Prefer semantic locators when possible.
- Recommended assertions: `toBeVisible()`, `toHaveText()`, `toHaveValue()`, `toBeChecked()`, `toMatchAriaSnapshot()`.

```bash
# Get stable locator from ref
playwright-cli --raw generate-locator e5

# Capture expected text for toHaveText
playwright-cli --raw eval "el => el.textContent" e5

# Capture input value for toHaveValue
playwright-cli --raw eval "el => el.value" e5
```

## 1. Planning

### 1.1 Workspace prerequisite

```bash
test -f playwright.config.ts || test -f playwright.config.js
npx --no-install playwright --version

# If Playwright is missing:
npm init playwright@latest
```

### 1.2 Seed test prerequisite

```ts
// tests/seed.spec.ts
import { test } from '@playwright/test';

test('seed', async ({ page }) => {
  await page.goto('example.com/');
});
```

Preferred fixture approach:

```ts
// tests/fixtures.ts
import { test as baseTest } from '@playwright/test';
export { expect } from '@playwright/test';

export const test = baseTest.extend({
  page: async ({ page }, use) => {
    await page.goto('example.com/');
    await use(page);
  },
});
```

### 1.3 Explore the app

```bash
PLAYWRIGHT_HTML_OPEN=never npx playwright test tests/seed.spec.ts --debug=cli
# wait for "Debugging Instructions" and session tw-XXXX
playwright-cli attach tw-XXXX
playwright-cli resume
playwright-cli snapshot
playwright-cli click e5
playwright-cli eval "location.href"
playwright-cli show --annotate
```

Important: do not open the target URL directly with `playwright-cli` during this flow. Start from the test runner debug session.

### 1.4 Write a spec plan

Save in `specs/<feature>.plan.md`:

```markdown
# <Feature> Test Plan

## Application Overview
<One paragraph describing the feature.>

## Test Scenarios

### 1. <Group Name>

**Seed:** `tests/seed.spec.ts`

#### 1.1. <kebab-case-scenario-name>

**File:** `tests/<group>/<kebab-case-scenario-name>.spec.ts`

**Steps:**
  1. <Concrete user step>
    - expect: <observable outcome>
  2. <Next step>
    - expect: <observable outcome>
```

Spec guidelines:

- Each scenario is independent and starts from the seed.
- Scenario names are English kebab-case and match test file names.
- Keep steps user-facing, not API-call-level.
- Use `- expect:` bullets so outcomes map to explicit assertions.
- If repeated flows or selectors appear, generate matching Page Objects under `tests/pages` before finalizing the spec.

## 2. Generate

### 2.1 Generate one scenario

```bash
PLAYWRIGHT_HTML_OPEN=never npx playwright test <seed-file> --debug=cli
playwright-cli attach tw-XXXX
playwright-cli resume
```

Execute spec steps with `playwright-cli` one by one. If a step is ambiguous or element is missing, update the spec and continue.

```bash
playwright-cli snapshot
playwright-cli fill e3 "John Doe"
playwright-cli press Enter
playwright-cli click e7
```

Collect generated code and write test file:

```ts
import { test, expect } from './fixtures'; // or '@playwright/test'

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

Rules:

- One test per file.
- Number step comments based on spec.
- Use `describe` names without ordinal prefixes.
- Import from local fixtures when project uses them.
- Use English names throughout the generated test and related POM files.

### 2.2 Run generated tests

```bash
PLAYWRIGHT_HTML_OPEN=never npx playwright test tests/<group>/<scenario>.spec.ts
```

If failures exist, move to section 3.

## 3. Heal

### 3.1 Identify failing tests

```bash
PLAYWRIGHT_HTML_OPEN=never npx playwright test
```

Handle one failure at a time.

### 3.2 Debug a failure

```bash
PLAYWRIGHT_HTML_OPEN=never npx playwright test tests/<group>/<scenario>.spec.ts:<line> --debug=cli
playwright-cli attach tw-XXXX
playwright-cli snapshot
playwright-cli console
playwright-cli requests
playwright-cli show --annotate
```

Common causes: selector drift, wrapper changes, ARIA/name updates, timing, assertion text updates, leaked test data.

### 3.3 Apply fix

- Update locator, assertion, step, or input in the test.
- Stop debug run and rerun test.
- Never use skip hooks or arbitrary sleeps as a fix.
- Do not rely on `networkidle` as a generic wait fix.

### 3.4 Reconcile with spec

- If fix is technical only and behavior is unchanged, keep spec unchanged.
- If user-visible behavior changed, update spec.
- If unclear whether change is intended or regression, ask user before editing spec.

### 3.5 Iterate

- Fix failures one by one and rerun after each fix.
- If app behavior is broken but test is correct and user confirms bug, use `test.fixme(...)` with rationale. Do not silently skip.

## Cross References

| For | See |
|---|---|
| `--debug=cli` / attach | [playwright-tests.md](playwright-tests.md) |
| Request mocking | [request-mocking.md](request-mocking.md) |
| CLI session management | [session-management.md](session-management.md) |