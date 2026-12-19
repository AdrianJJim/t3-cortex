---
type: wiki
project: global
status: active
epistemic_level: verified
created_at: 2026-12-18
updated_at: 2026-12-18
updated_by: antigravity
tags: [t3code, obsidian, windows, tokens]
summary: Runbook práctico para trabajar a diario con T3 Code, Obsidian y la CLI t3cortex en Windows.
---

# Runbook: Flujo T3 Code + Obsidian en Windows

## Arranque de sesión (Hop 1)
1. Abre tu proyecto en T3 Code. Si ejecutaste `scripts/install-windows.ps1`, el hook `SessionStart` inyecta automáticamente un recordatorio de 1 línea con el slug del proyecto.
2. El agente ejecuta `t3cortex brief <slug>` y recibe en **<= 8 KB** el estado real de Git, `INVARIANTS.md`, `NOW.md`, los ADRs activos y el mapa de referencias.

## Búsqueda sin gastar tokens (Hop 2 y Hop 3)
- Antes de leer archivos largos o buscar a ciegas en el historial:
  ```powershell
  t3cortex recall "palabras clave" --project <slug>
  t3cortex show ADR-001 --project <slug>
  t3cortex show wiki/systems/t3code-obsidian-workflow#arranque-de-sesion-hop-1
  ```

## Edición humana en Obsidian
- Abre la carpeta `vault/` en Obsidian (**Open folder as vault**).
- Puedes revisar `INVARIANTS.md`, consultar el Graph View de tus decisiones (`ADR-*`) y editar notas normalmente.
- Tras editar notas manualmente desde Obsidian, ejecuta `t3cortex verify` y `t3cortex index` para auditar secretos/presupuestos y refrescar SQLite FTS5.

## Trampas conocidas en Windows
- [VERIFIED] En Windows, el comando `python` puede abrir el alias de Microsoft Store; `bin/t3cortex.cmd` prioriza `py -3` automáticamente.
- [VERIFIED] Nunca abras `episodic.db` ni guardes `.env` dentro de `vault/`.
