# Storage Management

> Source: `skills/playwright-cli/references/storage-state.md` (microsoft/playwright-cli)

Manage cookies, localStorage, sessionStorage, and browser storage state.

## Storage State

```bash
# Save complete browser state (cookies + storage)
playwright-cli state-save
playwright-cli state-save my-auth-state.json

# Restore storage state
playwright-cli state-load my-auth-state.json
playwright-cli open https://example.com   # reload para aplicar cookies
```

## Cookies

```bash
playwright-cli cookie-list
playwright-cli cookie-list --domain=example.com
playwright-cli cookie-get session_id
playwright-cli cookie-set session abc123
playwright-cli cookie-set session abc123 --domain=example.com --path=/ --httpOnly --secure --sameSite=Lax
playwright-cli cookie-set remember_me token123 --expires=1893456000
playwright-cli cookie-delete session_id
playwright-cli cookie-clear
```

## Local Storage

```bash
playwright-cli localstorage-list
playwright-cli localstorage-get token
playwright-cli localstorage-set theme dark
playwright-cli localstorage-set user_settings '{"theme":"dark","language":"en"}'
playwright-cli localstorage-delete token
playwright-cli localstorage-clear
```

## Session Storage

```bash
playwright-cli sessionstorage-list
playwright-cli sessionstorage-get form_data
playwright-cli sessionstorage-set step 3
playwright-cli sessionstorage-delete step
playwright-cli sessionstorage-clear
```

## Patrón: Reutilización de Estado de Autenticación

```bash
# Paso 1: login y guardar estado
playwright-cli open https://app.example.com/login
playwright-cli fill e1 "user@example.com"
playwright-cli fill e2 "password123"
playwright-cli click e3
playwright-cli state-save auth.json

# Paso 2: restaurar estado (sin login)
playwright-cli state-load auth.json
playwright-cli open https://app.example.com/dashboard
# ¡Ya está autenticado!
```

## Notas de Seguridad

- No commitear archivos de storage state con tokens de auth.
- Agregar `*.auth-state.json` al `.gitignore`.
- Eliminar archivos de estado tras completar la automatización.
- Usar variables de entorno para datos sensibles.
