# Test Suite Structure

Local reference for DynamicMocker.

Organize mocked scenarios as explicit, independent test cases.

## Suggested Layout

```text
tests/
  e2e/
    patients-mocking.spec.ts
  fixtures/
    api-mocks.ts
```

## Playwright Configuration

```typescript
reporter: [['list'], ['html', { open: 'never' }]],
use: {
  trace: 'on-first-retry',
  screenshot: process.env.CI ? 'only-on-failure' : 'on',
  video: 'retain-on-failure',
},
```

Local runs capture passing and failing tests for visual evidence; CI keeps `only-on-failure` to control artifact volume. Never pass a single `--reporter` value to `npx playwright test`; it replaces the configured reporters.

## Scenario Naming

- One behavior per test.
- Name by outcome: `shows empty state when patients list is empty`.
- Keep success and failure flows separate.

## Tagging Example

```ts
test('shows empty state when list is empty @mock @e2e', async ({ page }) => {
  // ...
});
```

## Isolation Rules

- Register routes inside each test unless shared fixture is intentional.
- Avoid route leakage across tests.
- Keep deterministic payloads for reproducibility.

## Run Command

```bash
npx playwright test
```
