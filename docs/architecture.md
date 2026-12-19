# Arquitectura Técnica — T3Cortex (`v1.0.0`)

## 1. Principios de Diseño

1. **Recuperación Progresiva en 3 Saltos (3-Hop Progressive Disclosure):** los agentes nunca leen la vault completa. Arrancan con `brief` (`<= 8 KB`), buscan con `recall` (`0` tokens LLM) o `query`, y leen piezas exactas con `show`.
2. **Propiedad Estricta de Datos:**
   - **Estado volátil de Git:** calculado en vivo por `brief` (`GIT_OPTIONAL_LOCKS=0`), nunca escrito manualmente en Markdown.
   - **Reglas duraderas vs. foco descartable:** `INVARIANTS.md` (`<= 3 KB`, no cronológico) está estrictamente separado de `NOW.md` (`<= 1.5 KB`, reemplazado atómicamente vía `t3cortex now set`).
   - **Índices autoderivados:** sin `STATE.md`, `TASKS.md` ni `DECISIONS.md` manuales; los ADRs activos se derivan automáticamente evaluando las cadenas `supersedes:` en el frontmatter YAML.
3. **Cero dependencias externas y multiplataforma real:**
   - Implementado al 100% con la biblioteca estándar de Python 3 (`sqlite3` con FTS5, `re`, `json`, `subprocess`, `pathlib`).
   - Bloqueo de concurrencia multiplataforma (`msvcrt.locking` en Windows, `fcntl.flock` en Unix) + escrituras atómicas con `os.replace`.
   - Búsqueda `query` nativa en Python (no falla si `ripgrep` no está instalado).
4. **Cero "Dreaming" automático:** `hygiene-report` es estrictamente de solo lectura y cuesta 0 tokens. Jamás se lanzan tareas LLM ocultas que consuman tu cuota sin permiso.

## 2. Presupuestos de Bytes y Recorte Elegante (`Graceful Trim`)

| Artefacto | Presupuesto | Comportamiento si se supera |
| :--- | :---: | :--- |
| `brief` (Hop 1 total) | `<= 8.000 B` | Recorte automático en orden: (1) quita `Log(-3)` → (2) quita snippet de handoff → (3) limita playbooks a 2 → (4) recorta ADRs intermedios preservando los 2 primeros, los `pin: true` y los 2 más recientes. |
| `INVARIANTS.md` | `<= 3.000 B` | Aviso en `t3cortex verify` (`BUDGET_INVARIANTS_EXCEEDED`). |
| `NOW.md` | `<= 1.500 B` | `t3cortex now set` rechaza la escritura salvo `--force`. |
| `wiki/systems/*.md` | `<= 6.000 B` (ideal `<= 5 KB`) | Aviso `WIKI_BUDGET_ADVISORY` en `verify`. |
| `wiki/playbooks/*.md` | `5–10 KB` (máx. `14.000 B`) | Aviso `WIKI_BUDGET_ADVISORY` en `verify`. |

## 3. Índice Episódico SQLite FTS5 (`episodic.db`)

- **Ubicación:** `%LOCALAPPDATA%\t3-cortex\index\episodic.db` (Windows) o `~/.local/share/t3-cortex/index/episodic.db` (Linux/macOS). Vive **siempre fuera de `vault/`**.
- **Fuentes indexadas incrementalmente (por `mtime`/`size`):**
  1. **Vault Markdown:** `EXPERIMENTS.md` troceado por `## EXP-NNN`; páginas `wiki/` > 8 KB o notas > 20 KB troceadas por `##` (con sub-troceado a 15 KB).
  2. **Sesiones T3 Code / Antigravity:** solo `transcript.jsonl` compacto bajo `~/.t3/userdata/providers/antigravity/` (nunca `transcript_full.jsonl`).
  3. **Sesiones Codex:** `~/.codex/sessions/**/*.jsonl`.
  4. **Historial Git:** últimos 200 commits por proyecto registrado.
- **Refresco:** automático en `recall` si el índice tiene más de 5 minutos, manual vía `t3cortex index [--rebuild]`, o tras cada ejecución de `scripts/backup-vault.ps1`.
