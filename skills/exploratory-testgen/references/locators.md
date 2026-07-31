# Locator Stability and Anti-patterns

Use this guide to assess locator quality during exploratory testing.

## Preferred Locator Strategy

1. `getByTestId` when the id is stable and intentional.
2. `getByRole` with accessible name.
3. `getByLabel` for form controls.
4. `getByPlaceholder` for stable placeholders.
5. `locator('#stable-id')` when ids are predictable.

## Review Questions per Locator

- Is the locator resilient to layout changes?
- Is it resilient to responsive breakpoints?
- Is it resilient to localization changes?
- Is it unique within the current view?

## Fragility Signals

Mark as fragile when locator depends on:
- `nth()` index for repeated elements.
- Utility class chains.
- Parent-child depth assumptions.
- Text that changes frequently (counters, timestamps).

## Evidence Template

```md
Flow: Create derivation
Element: Save button
Candidate locator: getByRole('button', { name: 'Guardar' })
Stability rating: High
Risk notes: Name may change if localization updates.
Fallback: [data-testid="save-derivation"]
```

## Remediation Suggestions (Non-invasive)

- Propose dedicated testing ids for unstable controls.
- Improve aria labels when role/name targeting is ambiguous.
- Add unique labels to repeated actions in tables or lists.
