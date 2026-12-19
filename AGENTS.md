# Instrucciones del Repositorio: `t3-cortex`

- **Slug de proyecto en la vault:** `t3-cortex`
- **Vault por defecto:** `./vault` (sobrescribible vía `T3CORTEX_DIR`)
- **Inicio rápido:** Ejecuta `t3cortex brief t3-cortex` antes de hacer cambios; actualiza `vault/projects/t3-cortex/NOW.md` vía `t3cortex now set` al cambiar de fase, registra decisiones con `t3cortex adr create`, y ejecuta `t3cortex verify t3-cortex --hop1-only` + `py -3 -m unittest discover -s tests -v` antes de cerrar.
- **Seguridad:** Nunca guardes API keys, tokens, contraseñas, claves privadas ni `settings.json` dentro de este repositorio ni de `vault/`.
