# Visual Regression Quality Baseline

Use these rules when creating or reviewing screenshot-based tests. They keep visual comparisons deterministic and reviewable, separate rendering evidence from product assertions, and prevent unstable setup or hidden network behavior from producing misleading baselines.

## MUST

- All domain values referenced by a spec must come from typed test-data modules. Do not hardcode IDs, names, counts, or credentials in specs.
- Specs must access data by semantic role, for example `seed.pendingReviewDerivation.id`, instead of literal strings such as `DRV-2025-001`.
- Credentials are read from `process.env` only and must fail loudly when missing. Never embed secrets in POMs, fixtures, or specs.
- Login methods in Page Objects must accept credentials as parameters and keep secrets out of method names or embedded literals.
- Each test gets exactly one layer tag (`@e2e | @api | @a11y | @visual | @performance | @security`) and at most one priority tag (`@smoke | @critical`).
- Numeric budgets such as timing thresholds or count expectations live in a budget module, not inline in the spec.
- When a test has more than two phases, use `test.step` to make the flow explicit.
- Use real browser behavior and Playwright assertions; never substitute an implementation detail for a product check.

## SHOULD

- Keep test names, file names, and symbols in English.
- Keep one user-visible behavior per spec and separate setup from assertions.
- Extract reusable fixtures, Page Objects, and typed payloads instead of duplicating infrastructure.
- Prefer `getByRole` / `getByLabel` / `getByPlaceholder` and assert on visible UI results.

## WON'T

- `expect(await page.content()).not.toContain(...)` as the primary security assertion.
- `as` casts over imported data without a runtime contract check.
- Static fixture data in JSON under `tests/data/**`. Use `*.ts` with `as const` or typed modules instead.
- `route.continue()` as the default fallback for an unhandled endpoint; unknown API paths should fail loudly.
- `fullPage: true` screenshots without masking volatile content such as timestamps, IDs, or generated text.
- Repeating locators in the spec when the Page Object already exposes them.
- Mixed-language file names, test names, or describe blocks.

## Artifact Discovery

Before generating or healing tests, inspect the target project for existing artifacts that may already own the flow:

1. Review `tests/pages/**`, `tests/fixtures/**`, `tests/types/**`, and `tests/data/**`.
2. Reuse an existing auth helper, route mock, or domain type instead of re-implementing it.
3. If a matching artifact exists but is incomplete, extend it with parameters or options rather than duplicating it.
4. Record the reused artifact and the reason for extension in the run evidence.

This rule is local to the target project and does not require coordination across skill packages.
