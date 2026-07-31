# Locator Strategy

Local reference for DynamicMocker.

Prefer semantic selectors to keep mocked-flow tests stable.

## Priority Order

1. `getByRole`
2. `getByLabel` and `getByPlaceholder`
3. `getByText`
4. `getByTestId`
5. CSS/XPath only as last resort

## Preferred Patterns

```ts
page.getByRole('button', { name: 'Submit' });
page.getByRole('heading', { name: /patients/i });
page.getByLabel('Email');
page.getByPlaceholder('Search');
page.getByText('Empty state');
page.getByTestId('patient-row');
```

## Chaining and Filtering

```ts
page.getByRole('listitem').filter({ hasText: 'Patient 1' });
page.getByRole('article').getByRole('heading');
```

## Anti-Patterns

- `locator('.btn-primary')` as default selector.
- Dynamic IDs such as `#id-12345`.
- Assertions coupled to implementation-only CSS classes.

## Practical Rule

In mocking scenarios, assert visible behavior (titles, rows, empty state, error message) rather than DOM internals.
