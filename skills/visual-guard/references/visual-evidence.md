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
screenshot: process.env.CI ? 'only-on-failure' : 'on',
```

In visual test assertions, disable animations for determinism:

```ts
await expect(page).toHaveScreenshot('dashboard.png', {
  fullPage: true,
  animations: 'disabled',
});
```

## Native Screenshot Comparison Contract

- Use Playwright's `toHaveScreenshot` matcher to compare the current capture against the baseline.
- Keep the snapshot file name valid and stable, including the `.png` extension.
- Use Playwright-generated screenshot artifacts as the authoritative visual evidence.
- Avoid custom image diff packages or manual pixel comparison scripts when the native matcher is available.

## Waiting Strategy for UI Readiness

Use concrete state-based waits before capturing screenshots, not arbitrary timeouts:

```ts
await page.getByRole('heading', { name: 'Dashboard' }).waitFor({ state: 'visible' });
await page.getByText('Loading...').waitFor({ state: 'hidden' });
```
