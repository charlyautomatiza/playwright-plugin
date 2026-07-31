# Storage State and Credentials Handling

Use this reference to keep authenticated exploration reproducible without exposing secrets.

## Credential Policy

- Use non-sensitive test accounts only.
- Never place secrets in report artifacts.
- Redact sensitive values from screenshots when needed.

## Storage State Workflow

1. Authenticate once with a test profile.
2. Save storage state for repeatable execution.
3. Reuse storage state for approved flows.
4. Reset state for negative or permission scenarios.

Code example with Playwright:

```ts
import { chromium } from '@playwright/test';

const browser = await chromium.launch({ channel: 'chrome' });
const context = await browser.newContext();
const page = await context.newPage();
await page.goto('https://example.local/login');
// Complete login...
await context.storageState({ path: 'docs/testing/state/auth-state.json' });
await browser.close();
```

Reuse example:

```ts
const browser = await chromium.launch({ channel: 'chrome' });
const context = await browser.newContext({ storageState: 'docs/testing/state/auth-state.json' });
```

## Output Root Consistency

When this skill runs with output root `docs/testing`, store related artifacts under that root:
- Reports: `docs/testing/exploratory-<flow>-<timestamp>.md`
- Screenshots: `docs/testing/screenshots/<flow-id>/...`
- Optional state artifacts: `docs/testing/state/...`

## Validation

Before reporting complete:
- Storage state file paths are valid.
- Screenshot links remain relative to report location.
- No reference points outside output root.
