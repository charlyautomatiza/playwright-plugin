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
