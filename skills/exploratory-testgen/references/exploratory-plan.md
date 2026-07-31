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

## Browser and Evidence Contract

- Playwright is required for execution.
- Browser launch policy is Chrome first, Chromium fallback.
- Screenshots must remain under the selected report output root.
- Reports must link screenshots using relative paths.

Recommended output layout:

```text
docs/testing/
  exploratory-<flow-or-scope>-<timestamp>.md
  screenshots/
    <flow-id>/
      01-start.png
      02-transition.png
      03-final-or-error.png
```

## Exploration CLI Reference (Phase 3 only)

Use these commands during Phase 3 (Exploratory Execution), after the user has approved the test plan:

```bash
# 0. Choose output root and flow id
OUTPUT_DIR="docs/testing"
FLOW_ID="login"
TS="$(date +%Y%m%d-%H%M%S)"
REPORT_PATH="$OUTPUT_DIR/exploratory-$FLOW_ID-$TS.md"
SHOT_DIR="$OUTPUT_DIR/screenshots/$FLOW_ID"
mkdir -p "$SHOT_DIR"

# 1. Open browser in Chrome (fallback to Chromium if needed)
playwright-cli open --browser chrome my-app.com || playwright-cli open --browser chromium my-app.com

# 2. Capture initial snapshot
playwright-cli snapshot --output "$SHOT_DIR/01-start.png"

# 3. Explore core flows
playwright-cli click e5
playwright-cli snapshot --output "$SHOT_DIR/02-transition.png"
playwright-cli fill e8 "test"
playwright-cli click e10
playwright-cli snapshot --output "$SHOT_DIR/03-final-or-error.png"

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
playwright-cli open --browser chrome --mobile my-app.com || playwright-cli open --browser chromium --mobile my-app.com
playwright-cli snapshot --output "$SHOT_DIR/04-mobile.png"

# 10. Close
playwright-cli close
```

If your local `playwright-cli` variant does not support `--output`, run the equivalent Playwright code and save screenshots directly in `$SHOT_DIR`.

## Report Linking Pattern

After execution, include flow evidence in the report using relative paths:

```md
## Flow: Login

Result: OK

Evidence:
- ![Login start](./screenshots/login/01-start.png)
- ![Login transition](./screenshots/login/02-transition.png)
- ![Login final](./screenshots/login/03-final-or-error.png)
```

Validation checklist before closing execution:
- All linked screenshots exist on disk.
- All screenshot paths in report are relative.
- No screenshot link escapes output root.
