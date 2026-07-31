# Baseline Comparison Reporting Contract

Use this contract for every on-the-fly visual run.

## Outcome Values

- `NO BASELINE`: no prior baseline exists for the scope prefix.
- `OK`: baseline exists and current capture matches within policy.
- `NOK`: baseline exists and current capture differs beyond policy.

## Required Artifacts

For scope `<scope>` and timestamp `<timestamp>`:

- Report: `docs/visual/visual-evidence-<scope>-<timestamp>.md`
- Current capture: `docs/visual/runs/<scope>/<timestamp>/current.png`
- Optional diff: `docs/visual/runs/<scope>/<timestamp>/diff.png`
- Optional comparison metadata: `docs/visual/runs/<scope>/<timestamp>/comparison.json`
- Baseline: `docs/visual/baseline/<scope>-<timestamp>.png`

Playwright-native screenshot assertions are the comparison authority for this workflow. External diff scripts should not replace the native matcher when generating the report.

## Embedded Evidence Rules

Never deliver links-only evidence. Embed images inline in the report.

For `NO BASELINE`:
- Embed current capture.
- Mark it as first baseline creation.

For `OK`:
- Embed previous baseline.
- Embed current capture.
- State explicitly that both are equal under current tolerance policy.

For `NOK`:
- Embed previous baseline.
- Embed current capture.
- Embed diff image when generated.
- State what changed and why it is considered a mismatch.

## Minimal Report Template

```md
# Visual Evidence - <scope> - <timestamp>

## 1. Executive Summary
- Outcome: OK | NOK | NO BASELINE
- Scope: <scope>
- URL: <target-url>

## 2. Preflight
- Reachable before start attempt: yes/no
- Fallback start command used: yes/no

## 3. Baseline Resolution
- Previous baseline found: yes/no
- Previous baseline path: <path or none>

## 4. Comparison Result
- Tolerance policy: <strict/practical + details>
- Result details: <equal or mismatch summary>

## 5. Evidence Gallery
### Previous baseline
![Previous baseline](relative/path/to/previous-baseline.png)

### Current capture
![Current capture](relative/path/to/current.png)

### Diff (if any)
![Diff](relative/path/to/diff.png)

## 6. Decision
- Baseline updated: yes/no
- Reason: <intentional change, regression suspected, first baseline, etc>
```

## Practical Comparison Notes

- Prefer Playwright snapshot comparison as primary mechanism.
- Keep any generated diff artifacts under `docs/visual/runs/...` and embed them.
- Baseline names must preserve the `.png` extension so snapshot resolution remains valid.
- Keep one scope per report when possible.
