# Evidence Source for A11ySentinel

This reference is self-contained.

Operational quality anchors:
- Locator hierarchy (role-first strategy) improves both accessibility intent and test stability.
- Web-first assertions and test isolation for reliable CI checks.
- Accessibility coverage centers on keyboard navigation, focus behavior, labels, roles, and axe-core checks.

## Locator Preference Order

Use the following priority, which directly improves both test stability and accessibility intent:

1. `getByRole` — matches by ARIA role and accessible name
2. `getByLabel` — matches form controls by their label text
3. `getByPlaceholder` — matches by placeholder attribute
4. `getByText` — matches by visible text content
5. `getByTestId` — matches by `data-testid` attribute
6. CSS/XPath as last resort

## Forbidden Wait Anti-Patterns

| Anti-pattern | Problem | Better approach |
|---|---|---|
| `await page.waitForTimeout(5000)` | Slow, brittle, arbitrary | Use auto-waiting or `waitForResponse` |
| `await new Promise(r => setTimeout(r, 1000))` | Same issue as above | Use state or network-based waiting |
| `networkidle` as default fix | Masks root cause | Use explicit URL/response/state waits |

## CI Tag Example

Tag accessibility tests for selective execution:

```ts
test('checkout page has no serious violations @a11y', async ({ page }) => { ... });
```

Run only accessibility tests through the skill runner in CI:

```bash
scripts/run-a11y-audit.sh <run-root> "@a11y"
```
