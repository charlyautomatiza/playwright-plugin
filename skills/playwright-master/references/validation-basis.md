# Validation Basis

This local reference records upstream provenance and the earlier version-specific CLI validation. The skill does not depend on remote resources at runtime.

## Playwright CLI provenance

- [Microsoft playwright-cli README, v0.1.17 commit](https://github.com/microsoft/playwright-cli/blob/793cfb32572733cbcb401e6f28d05a7a914ce408/README.md#L23-L44): installation and inspecting CLI help.
- [Microsoft playwright-cli package manifest, same commit](https://github.com/microsoft/playwright-cli/blob/793cfb32572733cbcb401e6f28d05a7a914ce408/package.json): package name `@playwright/cli` and version `0.1.17`.
- [Published package](https://www.npmjs.com/package/@playwright/cli).

## Historical validation record (2026-07-27)

The previous revision recorded these checks:

```bash
npm_config_cache="$TMPDIR/npm-cache" npx -y @playwright/cli@latest --help
npm_config_cache="$TMPDIR/npm-cache" npx -y @playwright/cli@latest --help <command>
```

The checked version was `@playwright/cli@0.1.17`. This is a historical record, not a claim that the current latest release has been tested. Check the installed version and local help when using commands; do not auto-install or upgrade packages merely to reproduce the historical checks.
