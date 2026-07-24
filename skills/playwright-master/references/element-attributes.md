# Inspecting Element Attributes

> Source: `skills/playwright-cli/references/element-attributes.md` (microsoft/playwright-cli)

When the snapshot doesn't show an element's `id`, `class`, `data-*` attributes, or other DOM properties, use `eval` to inspect them.

## Examples

```bash
playwright-cli snapshot
# snapshot shows a button as e7 but doesn't reveal its id or data attributes

# get the element's id
playwright-cli eval "el => el.id" e7

# get all CSS classes
playwright-cli eval "el => el.className" e7

# get a specific attribute
playwright-cli eval "el => el.getAttribute('data-testid')" e7
playwright-cli eval "el => el.getAttribute('aria-label')" e7

# get a computed style property
playwright-cli eval "el => getComputedStyle(el).display" e7
```

## Generating Stable Locators

```bash
# Generate a robust Playwright locator from a snapshot ref
playwright-cli --raw generate-locator e7
# → getByRole('button', { name: 'Submit' })

# Use the generated locator in your test
await page.getByRole('button', { name: 'Submit' }).click();
```
