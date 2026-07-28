# Website Exploration for Testing

Self-contained reference for website exploration with Playwright.

## Purpose

Explore a website with Playwright CLI or MCP, identify key flows, document robust locators, and propose test cases from findings.

## Specific Instructions

1. Open target URL using Playwright MCP Server or `playwright-cli open <url>`.
2. Identify and explore 3 to 5 core flows or features.
3. For each flow, document:
   - User interactions (click, fill, submit, navigate).
   - Relevant UI elements with robust locators.
   - Observable outcomes (URL changes, text updates, state changes).
4. Close browser context when done (`playwright-cli close`).
5. Deliver concise findings summary.
6. Propose and generate candidate test scenarios.

## Command Flow

```bash
# 1. Open browser
playwright-cli open my-app.com

# 2. Capture initial snapshot
playwright-cli snapshot

# 3. Explore core flows
playwright-cli click e5
playwright-cli snapshot
playwright-cli fill e8 "test"
playwright-cli click e10

# 4. Find specific content
playwright-cli find "Sign in"
playwright-cli find --regex "/sign (in|up)/i"

# 5. Generate robust locators
playwright-cli --raw generate-locator e8

# 6. Inspect additional attributes
playwright-cli eval "el => el.getAttribute('data-testid')" e8

# 7. Highlight element for visual verification
playwright-cli highlight e8

# 8. Interactive review with user (optional)
playwright-cli show --annotate

# 9. Mobile emulation (if needed)
playwright-cli close
playwright-cli open --mobile my-app.com
playwright-cli snapshot

# 10. Close
playwright-cli close
```

## Delivery Format

### Exploration Summary

```markdown
## Site: <URL>
**Browser:** <chromium|firefox|webkit>
**Date:** <date>

### Identified Flows

1. **Authentication**
   - URL: /login
   - Elements: email field (`getByLabel('Email')`), password field (`getByLabel('Password')`), submit button (`getByRole('button', { name: 'Sign in' })`)
   - Outcome: redirects to /dashboard after successful login

2. **Product Search**
   - URL: /products
   - Elements: search input (`getByRole('searchbox')`), search button (`getByRole('button', { name: 'Search' })`), result list (`getByRole('list')`)
   - Outcome: list updates with matching results

3. ...

### Proposed Test Cases

1. Successful login with valid credentials
2. Failed login shows error message
3. Existing product search returns results
4. Empty search shows empty state
5. ...
```

## Important Notes

- Prefer `getByRole` over CSS selectors when documenting locators.
- Capture URL state before and after key navigation points.
- If authentication is required, document login flow first.
- For dynamic content, note which elements vary across visits.