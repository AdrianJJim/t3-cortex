---
type: wiki
project: global
status: active
epistemic_level: verified
created_at: 2026-12-18
updated_at: 2026-12-18
updated_by: antigravity
tags: [source, reference, agentvault]
summary: Resumen inmutable de la arquitectura de referencia Rubense110/agentvault v2.5.2.
---

# Referencia: Rubense110/agentvault (v2.5.2)

- **Repositorio original:** `https://github.com/Rubense110/agentvault`
- **Licencia:** MIT
- **Ideas clave adoptadas en T3Cortex:**
  - Vault de Obsidian en 4 zonas (`global/`, `projects/`, `wiki/`, `handoffs/`) + gobernanza `_meta/`.
  - Separación estricta entre `INVARIANTS.md` (<= 3 KB, reglas duraderas), `NOW.md` (<= 1.5 KB, foco descartable) y ADRs inmutables con cadena `supersedes:`.
  - Estado Git calculado en vivo (`GIT_OPTIONAL_LOCKS=0`), prohibiendo archivos manuales `STATE.md`/`DECISIONS.md`.
  - Índice episódico local SQLite FTS5 (`episodic.db`) con troceado por `##`, redacción previa de secretos y coste de 0 tokens LLM.
  - Defensa Data-Only (`BEGIN/END UNTRUSTED VAULT DATA`) y economía de subagentes/modelos.
