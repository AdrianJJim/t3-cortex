# T3Cortex (`v1.0.0`) — Vault de Obsidian para Optimizar Tokens en T3 Code

> **Memoria persistente multi-agente para T3 Code (Google Antigravity, Codex y Claude Code) + Obsidian**, diseñada de forma nativa para **Windows (y compatible con Linux/macOS)** en Python 3 estándar, sin bases de datos vectoriales, sin dependencias externas y con búsqueda local SQLite FTS5 de **0 tokens**.

Inspirado en la arquitectura de [Rubense110/agentvault](https://github.com/Rubense110/agentvault) (`v2.5.2`) y adaptado nativamente para trabajar con **Windows, PowerShell, T3 Code y Obsidian** desde el minuto 1.

---

## ¿Por qué usar T3Cortex?

Cuando trabajas con agentes en **T3 Code**, los tokens se desperdician principalmente por dos razones:
1. **Re-exploración constante y archivos de estado enormes:** en cada hilo nuevo, el agente vuelve a leer decenas de archivos o carga documentos `STATE.md` / `DECISIONS.md` desactualizados que contradicen a Git.
2. **Historial fragmentado:** las decisiones clave de sesiones pasadas o hilos interrumpidos quedan enterradas en logs enormes imposibles de reinyectar sin quemar contexto.

**T3Cortex** lo resuelve mediante **Descubrimiento Progresivo en 3 Saltos (3-Hop Progressive Disclosure)**:

| Salto | Comando | Coste | Qué hace |
| :---: | :--- | :---: | :--- |
| **Hop 1** | `t3cortex brief <proyecto>` | **<= 8 KB** (~2.000 tokens) | Calcula el estado real de **Git en vivo** (`GIT_OPTIONAL_LOCKS=0`), añade `INVARIANTS.md` (<= 3 KB), `NOW.md` (<= 1.5 KB), los **ADRs activos** (ocultando los sustituidos) y un mapa compacto de `wiki/`, experimentos y último handoff. |
| **Hop 2** | `t3cortex recall "<consulta>"` / `query` | **0 tokens LLM** | Busca localmente en **SQLite FTS5 (BM25)** sobre toda la vault (troceada por `##`), sesiones previas de T3/Codex y los últimos 200 commits Git, devolviendo solo los fragmentos relevantes. |
| **Hop 3** | `t3cortex show <ID>` | **Quirúrgico** | Lee únicamente un `ADR-NNN`, `EXP-NNN`, una sección `#apartado` de `wiki/`, un `handoff/<id>` o un chunk de sesión. Si una sección no existe, falla explícitamente en lugar de volcar el archivo entero. |

---

## Arquitectura del Sistema

```text
  T3 Code (Antigravity / Codex / Claude Code)
       │  ~/.agents/{AGENTS.md, hooks.json, skills/t3cortex-memory/SKILL.md}
       ▼
  CLI `t3cortex` (Python 3 stdlib · Windows / Linux / macOS)
       ├── Hop 1: `brief [proyecto]` (<= 8 KB con recorte elegante automático)
       │     ├── Live Git Truth (rama, HEAD SHA, dirty files, worktrees <= 3, Log(-3))
       │     ├── INVARIANTS.md (<= 3 KB) + NOW.md (<= 1.5 KB)
       │     ├── Active ADRs (DAG automático mediante `supersedes:`)
       │     └── Mapa de referencias (`wiki/`, últimos 3 `EXP`, último `handoff`)
       ├── Hop 2: `recall "<q>"` (SQLite FTS5 BM25, 0 tokens) / `query "<regex>"` (Python nativo)
       └── Hop 3: `show <ADR|EXP|wiki/<slug>[#sec]|handoff/<id>>` (Delimitado Data-Only)
       │
       ├──► Vault de Obsidian (`./vault/`) — 4 Zonas en Markdown plano
       ├──► Índice Episódico (`%LOCALAPPDATA%\t3-cortex\index\episodic.db`) — NO sincronizado
       └──► Backups Locales (`%LOCALAPPDATA%\t3-cortex\backups\`) — Git + ZIP 14 días
```

---

## Estructura de la Vault de Obsidian (`./vault/`)

```text
vault/
├── .obsidian/                      # Configuración lista para abrir directamente en Obsidian
├── .livesync/ignore                # Reglas de exclusión si decides sincronizar con LiveSync
├── _meta/                          # Gobernanza: SCHEMA.md, INDEX.md, LOG.md y plantillas
├── global/                         # ZONA 1: preferencias, infraestructura y procedimientos
├── projects/<slug>/                # ZONA 2: memoria operativa por proyecto (sin STATE.md manual)
│   ├── INVARIANTS.md               #   Reglas duraderas y trampas (<= 3 KB)
│   ├── NOW.md                      #   Foco actual descartable (<= 1.5 KB, atomic replace)
│   ├── EXPERIMENTS.md              #   Estudios reproducibles (## EXP-NNN)
│   └── decisions/ADR-NNN-*.md      #   Decisiones inmutables (supersedes:, artifacts:, pin:)
├── wiki/                           # ZONA 3: conocimiento bajo demanda ("documenta en wiki")
│   ├── INDEX.md                    #   Catálogo mantenido
│   ├── systems/                    #   Runbooks de herramientas/entornos (<= 5 KB)
│   ├── concepts/                   #   Patrones y conceptos reutilizables
│   ├── playbooks/                  #   Casos de estudio cerrados (5–10 KB, máx. 14 KB)
│   └── sources/                    #   Resúmenes inmutables de referencias externas
└── handoffs/                       # ZONA 4: traspasos append-only por hito
```

---

## Instalación Rápida en Windows (2 minutos)

### 1. Clona el repositorio y ejecuta el instalador
```powershell
git clone https://github.com/AdrianJJim/t3-cortex.git
cd t3-cortex
powershell -ExecutionPolicy Bypass -File .\scripts\install-windows.ps1
```

Esto hace automáticamente (de forma idempotente y sin borrar archivos tuyos):
- Instala el comando global `t3cortex` en `%LOCALAPPDATA%\t3-cortex\bin` y lo añade a tu `PATH` de usuario.
- Configura `~/.agents/{AGENTS.md, hooks.json, skills/t3cortex-memory/SKILL.md}` y lo sincroniza con tus perfiles de **T3 Code (Antigravity)**, **Codex** y **Claude Code**.
- Construye el índice inicial **SQLite FTS5** (`episodic.db`) fuera del repositorio.

### 2. Abre la vault en Obsidian
1. Abre **Obsidian**.
2. Selecciona **Open folder as vault** (Abrir carpeta como bóveda).
3. Elige la carpeta `t3-cortex\vault`.

### 3. Registra tus proyectos activos (ejemplo: `portfolio`)
```powershell
t3cortex init-project portfolio --workspace "C:\Users\adrian\Documents\programaciont3\portfolio" --goal "Portfolio personal profesional" --write-memory-json
t3cortex index
t3cortex brief portfolio
```

---

## Referencia Rápida de Comandos

```powershell
# Hop 1 — Orientación inicial (<= 8 KB con Live Git Truth)
t3cortex brief [proyecto]

# Hop 2 — Búsqueda local sin tokens LLM
t3cortex recall "términos de búsqueda" --project <slug> [--source all|vault|sessions|git]
t3cortex query "patrón-regex" --project <slug> [--zone decisions|experiments|wiki|...]

# Hop 3 — Lectura quirúrgica de un registro o sección exacta
t3cortex show ADR-001 --project <slug>
t3cortex show wiki/systems/t3code-obsidian-workflow#arranque-de-sesion-hop-1

# Escritura atómica y segura (con bloqueo de secretos)
Get-Content .\mi-now.md -Raw | t3cortex now set --project <slug> --agent antigravity
t3cortex adr create --project <slug> --title "Usar caché local" --supersedes ADR-001
Get-Content .\mi-handoff.md -Raw | t3cortex handoff --project <slug> --agent antigravity --title "Hito completado"

# Auditoría, diagnóstico de higiene (0 tokens) y backup
t3cortex verify [proyecto] --hop1-only
t3cortex verify [proyecto] --strict
t3cortex hygiene-report [proyecto]
t3cortex index [--rebuild]
t3cortex status
powershell -ExecutionPolicy Bypass -File .\scripts\backup-vault.ps1

# Ejecutar suite de tests unitarios (100% determinista)
py -3 -m unittest discover -s tests -v
```

---

## Documentación y Guías en PDF

- **Documentación Markdown (GitHub):**
  - [Arquitectura técnica (4 zonas, 3-Hop y FTS5)](docs/architecture.md)
  - [Instalación en Windows, Obsidian y T3 Code](docs/installation-windows.md)
  - [Operación diaria, backups y mantenimiento](docs/operations.md)
  - [Modelo de seguridad y defensa Data-Only](docs/security-model.md)
- **Guías en PDF listas para leer/imprimir:**
  - [01 — Resumen Técnico de Referencia (`Rubense110/agentvault`)](docs/pdf/01-Resumen-AgentVault-Referencia.pdf)
  - [02 — Guía Completa de Uso de `T3Cortex`](docs/pdf/02-Guia-Uso-T3Cortex.pdf)

---

## Licencia y Créditos

Distribuido bajo licencia [MIT](LICENSE). Arquitectura inspirada en el excelente trabajo de [Rubense110/agentvault](https://github.com/Rubense110/agentvault).
