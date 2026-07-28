# Evidence Source for ExploratoryTestGen

This reference is self-contained.

This skill stays aligned with the following constraints:
- Non-invasive behavior: suggest only, do not edit code or infrastructure.
- Approval gate: propose plan first, execute after explicit user approval.
- Discovery-first execution model with five phases:
  1) functional discovery,
  2) plan for approval,
  3) exploratory execution,
  4) findings and recommendations,
  5) final report.
- Required report destination: docs/testing.
- Required report sections and coverage model.

## Exploration CLI Reference (Phase 3 only)

Use these commands during Phase 3 (Exploratory Execution), after the user has approved the test plan:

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
