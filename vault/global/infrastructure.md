---
type: global
project: global
status: active
updated_at: 2026-12-18
summary: Entorno local de desarrollo en Windows con T3 Code, Python 3.12, Node v22 y Obsidian.
---

# Infraestructura y Entorno Local

- **Sistema operativo:** Windows (PowerShell 5.1).
- **Entorno de agentes:** T3 Code (Google Antigravity / Codex / modelos configurados).
- **Runtimes disponibles:**
  - Python 3.12 (invocado mediante `py -3`; SQLite FTS5 habilitado de serie).
  - Node.js v22+.
  - Git con Git Credential Manager.
- **Rutas de T3Cortex (fuera de la vault para no sincronizar archivos binarios/locales):**
  - Índice FTS5: `%LOCALAPPDATA%\t3-cortex\index\episodic.db`
  - Locks de concurrencia: `%LOCALAPPDATA%\t3-cortex\locks\`
  - Backups locales: `%LOCALAPPDATA%\t3-cortex\backups\`
