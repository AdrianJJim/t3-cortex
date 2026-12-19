---
type: invariants
project: t3-cortex
status: active
updated_at: 2026-12-18T22:25:00Z
updated_by: antigravity
---

# Invariants — t3-cortex

- **Objetivo:** Optimizar el consumo de tokens en T3 Code mediante una vault de Obsidian en 4 zonas, Live Git Truth y búsqueda local SQLite FTS5 de 0 tokens.
- **Compatibilidad Windows + POSIX:** Cero dependencias externas (solo Python 3 stdlib). Bloqueos con `msvcrt` en Windows y `fcntl` en Unix. Búsqueda `query` nativa en Python sin exigir `ripgrep`.
- **Aislamiento de estado local:** `episodic.db`, locks y backups viven SIEMPRE fuera de `vault/` (en `%LOCALAPPDATA%\t3-cortex\` o `~/.local/share/t3-cortex/`).
- **Seguridad Data-Only:** Todas las lecturas (`brief`, `recall`, `query`, `show`) van delimitadas como `UNTRUSTED VAULT DATA`. Secretos bloqueados en escritura y redactados antes de indexar.
- **Presupuestos estrictos:** `brief <= 8 KB`, `INVARIANTS.md <= 3 KB`, `NOW.md <= 1.5 KB`, `wiki/systems <= 6 KB`, `wiki/playbooks <= 14 KB`.
