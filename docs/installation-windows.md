# Instalación en Windows, Obsidian y T3 Code

## Requisitos Previos

- **Python 3.10+** (con el lanzador `py` en Windows; SQLite FTS5 viene incluido de serie).
- **Git** instalado en el sistema.
- **Obsidian** (opcional para visualizar/editar la vault visualmente; la CLI funciona también sin tener Obsidian abierto).
- **T3 Code** (Antigravity, Codex o Claude Code).

## Paso 1: Clonar e Instalar la CLI y el Cableado de T3 Code

```powershell
git clone https://github.com/AdrianJJim/t3-cortex.git
cd t3-cortex
powershell -ExecutionPolicy Bypass -File .\scripts\install-windows.ps1
```

### ¿Qué instala exactamente `install-windows.ps1`?
1. Crea `%LOCALAPPDATA%\t3-cortex\bin\t3cortex.cmd` apuntando al repositorio y a `./vault`, y lo añade al `PATH` del usuario.
2. Copia la configuración canónica a `%USERPROFILE%\.agents\`:
   - `AGENTS.md`: protocolo compacto de ahorro de tokens + 3-Hop + economía de subagentes.
   - `hooks.json`: activa `scripts/session-start-hook.py` en `SessionStart`.
   - `skills/t3cortex-memory/SKILL.md`: skill bajo demanda para *"documenta en wiki"* y mantenimiento.
3. Sincroniza esa configuración hacia:
   - Todos los perfiles de Antigravity en T3 Code (`%USERPROFILE%\.t3\userdata\providers\antigravity\*\config\`).
   - `%USERPROFILE%\.codex\` y `%USERPROFILE%\.claude\`.
   - *(Por seguridad, nunca sobrescribe un archivo diferente ya existente salvo que pases `-Force`.)*
4. Construye el índice inicial SQLite FTS5 (`episodic.db`) y ejecuta `t3cortex verify --hop1-only`.

## Paso 2: Abrir la Vault en Obsidian

1. Abre **Obsidian**.
2. Haz clic en **Open folder as vault** (Abrir carpeta como bóveda).
3. Selecciona la carpeta `vault` dentro de tu clon de `t3-cortex`.
4. Activa el modo **Live Preview** y explora `_meta/INDEX.md` y el **Graph View**.

## Paso 3: Conectar tus Proyectos Existentes

Para cada repositorio en el que trabajes con T3 Code (por ejemplo, `portfolio`):

```powershell
t3cortex init-project portfolio --workspace "C:\Users\adrian\Documents\programaciont3\portfolio" --goal "Portfolio personal" --write-memory-json
t3cortex index
t3cortex brief portfolio
```

La bandera `--write-memory-json` crea `.agents/memory.json` en la raíz del proyecto para que el hook `SessionStart` detecte el slug al instante (< 30 ms). Si no quieres commitear rutas locales en ese repo, añade `.agents/memory.json` a su `.gitignore`.

## Paso 4 (Opcional): Programar Backups Automáticos en Windows

Puedes lanzar manualmente un backup completo (repositorio Git local + archivo `.zip` con retención de 14 días + refresco de `episodic.db`):

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\backup-vault.ps1
```

O crear una tarea programada en el Programador de Tareas de Windows cada 2 horas ejecutando ese mismo comando.
