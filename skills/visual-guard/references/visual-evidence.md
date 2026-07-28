# Evidence Source for VisualGuard

This reference is self-contained.

Operational quality anchors:
- Test isolation and deterministic setup.
- Tag-based execution for suites.
- Retry and trace strategies in CI-oriented config.
- Prefer masked or stabilized screenshots when content is volatile.

## CI Configuration Anchors

Relevant `playwright.config.ts` properties for visual test suites:

```typescript
retries: process.env.CI ? 2 : 0,
trace: 'on-first-retry',
screenshot: 'only-on-failure',
```

In visual test assertions, disable animations for determinism:

```ts
await expect(page).toHaveScreenshot('dashboard.png', {
  fullPage: true,
  animations: 'disabled',
});
```

## Waiting Strategy for UI Readiness

Use concrete state-based waits before capturing screenshots, not arbitrary timeouts:

```ts
await page.getByRole('heading', { name: 'Dashboard' }).waitFor({ state: 'visible' });
await page.getByText('Loading...').waitFor({ state: 'hidden' });
```
