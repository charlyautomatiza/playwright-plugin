# Exploración de Sitio Web para Testing

> Extraído de: `skills/playwright-explore-website/SKILL.md` (github/awesome-copilot)
> y `skills/playwright-cli/SKILL.md` (microsoft/playwright-cli)

## Propósito

Explorar un sitio web con Playwright CLI o MCP, identificar los flujos y funcionalidades clave, documentar localizadores robustos y proponer casos de test a partir de los hallazgos.

## Instrucciones Específicas

1. **Navegar a la URL** con Playwright MCP Server o `playwright-cli open <url>`. Si el usuario no provee URL, solicitarla antes de continuar.
2. **Identificar y explorar 3–5 flujos o features centrales** del sitio.
3. **Documentar** para cada flujo:
   - Interacciones del usuario (click, fill, submit, navigate…).
   - Elementos UI relevantes con sus localizadores robustos.
   - Outcomes esperados observables (URLs, textos, estados).
4. **Cerrar el contexto del browser** al finalizar (`playwright-cli close`).
5. **Entregar resumen conciso** de hallazgos.
6. **Proponer y generar casos de test** a partir de la exploración.

## Flujo de Comandos

```bash
# 1. Abrir el browser
playwright-cli open https://mi-app.com

# 2. Capturar snapshot inicial (ver todos los elementos interactivos)
playwright-cli snapshot

# 3. Explorar flujos clave
playwright-cli click e5           # navegar a una sección
playwright-cli snapshot           # ver nuevo estado
playwright-cli fill e8 "test"     # interactuar con formulario
playwright-cli click e10          # submit

# 4. Buscar elementos específicos
playwright-cli find "Sign in"
playwright-cli find --regex "/sign (in|up)/i"

# 5. Obtener localizadores robustos
playwright-cli --raw generate-locator e8
# → getByRole('textbox', { name: 'Search' })

# 6. Inspeccionar atributos adicionales
playwright-cli eval "el => el.getAttribute('data-testid')" e8

# 7. Resaltar elemento para verificación visual
playwright-cli highlight e8

# 8. Revisión interactiva con el usuario (opcional)
playwright-cli show --annotate

# 9. Emulación móvil (si aplica)
playwright-cli close
playwright-cli open --mobile https://mi-app.com
playwright-cli snapshot

# 10. Cerrar al terminar
playwright-cli close
```

## Formato de Entregable

### Resumen de Exploración

```markdown
## Sitio: <URL>
**Browser:** <chromium|firefox|webkit>
**Fecha:** <fecha>

### Flujos Identificados

1. **Autenticación**
   - URL: /login
   - Elementos: campo email (getByLabel('Email')), campo password (getByLabel('Password')), botón submit (getByRole('button', { name: 'Sign in' }))
   - Outcome: redirige a /dashboard tras login exitoso

2. **Búsqueda de productos**
   - URL: /products
   - Elementos: input búsqueda (getByRole('searchbox')), botón buscar (getByRole('button', { name: 'Search' })), lista resultados (getByRole('list'))
   - Outcome: lista se actualiza con resultados que coinciden con el término

3. ...

### Casos de Test Propuestos

1. Login exitoso con credenciales válidas
2. Login fallido muestra mensaje de error
3. Búsqueda de producto existente retorna resultados
4. Búsqueda vacía muestra estado vacío
5. ...
```

## Notas Importantes

- Preferir `getByRole` sobre CSS selectors al documentar localizadores.
- Capturar el estado de la URL antes y después de cada navegación.
- Si el sitio requiere autenticación, documentar el flujo de login primero.
- Para sitios con contenido dinámico, anotar qué elementos cambian entre visitas.
