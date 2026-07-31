# Element Attributes for Stable Exploration

Use this guide during Phase 1 and Phase 3 to evaluate locator stability before automating flows.

## Attribute Priority

Use this priority when selecting locators:
1. `data-testid` or equivalent testing id.
2. Semantic roles and accessible names.
3. Stable labels or placeholders.
4. Stable ids.
5. Visible text as last resort.

## Quick Inspection Commands

```bash
# Inspect testing id
playwright-cli eval "el => el.getAttribute('data-testid')" e8

# Inspect aria attributes
playwright-cli eval "el => ({ role: el.getAttribute('role'), label: el.getAttribute('aria-label') })" e8

# Generate locator candidate
playwright-cli --raw generate-locator e8
```

## What to Record in Report

For critical controls in each flow, record:
- Chosen locator.
- Why it is stable.
- Fallback locator if primary fails.

Example evidence block:

```md
Control: Login submit button
Primary locator: getByRole('button', { name: 'Sign in' })
Fallback locator: [data-testid="login-submit"]
Rationale: role+name is stable across layout changes.
```

## Anti-patterns

Avoid these unless no alternative exists:
- Deep CSS chains tied to layout.
- Dynamic class names from CSS-in-JS.
- Index-based nth-child selectors.
- Raw text locators in frequently translated UI.
