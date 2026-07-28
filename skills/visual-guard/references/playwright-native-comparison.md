# Playwright-Native Screenshot Comparison

Use this reference when the visual workflow needs a baseline comparison, diff artifact, or naming policy for screenshot snapshots.

## Comparison Rule

- Use Playwright's built-in screenshot assertion machinery as the comparison path.
- Prefer `await expect(page).toHaveScreenshot(...)` for visual comparison runs.
- Let Playwright produce the expected/current/diff artifacts for the comparison result.
- Do not use external image diff tooling, custom pixel matching scripts, or runtime package injection to decide the outcome.

## Baseline Naming Rule

- Baseline snapshot files must keep the `.png` suffix.
- Use a stable scope prefix plus timestamp suffix, for example `dashboard-overview-2026-07-29-235051.png`.
- Do not write baseline names without extension, because Playwright snapshot resolution depends on the snapshot file name.

## Artifacts

- Keep the comparison output under `docs/visual/runs/<scope>/<timestamp>/`.
- Keep the baseline snapshot under `docs/visual/baseline/` with the same scope prefix.
- Embed the Playwright-generated evidence images in the report instead of linking to external comparison output.