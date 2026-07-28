# Session-Scoped Mocking

Local reference for DynamicMocker.

Use independent browser sessions when validating parallel mock scenarios.

## Named Sessions in CLI

```bash
npx -y playwright-cli -s=auth open app.example.com/login
npx -y playwright-cli -s=public open app.example.com
npx -y playwright-cli list
npx -y playwright-cli -s=auth close
npx -y playwright-cli close-all
```

## Why It Matters

- Prevents cookie and storage collisions.
- Lets you test role-based flows simultaneously.
- Improves reproducibility of mock behavior.

## Cleanup

Use `close-all` and delete unused session data after exploratory runs.
