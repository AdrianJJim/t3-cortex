# Operación Diaria, Mantenimiento y Backups

## 1. Flujo Diario con T3 Code

### Al iniciar un hilo nuevo
- El hook `SessionStart` recuerda al agente el slug activo.
- El agente ejecuta **Hop 1**:
  ```powershell
  t3cortex brief <slug>
  ```
- En menos de 8 KB (~2.000 tokens), el agente ya sabe en qué rama Git estás, qué archivos cambiaron, cuáles son las reglas permanentes (`INVARIANTS.md`), en qué paso exacto lo dejaste (`NOW.md`) y qué decisiones siguen vigentes (`Active ADRs`).

### Cuando necesitas recordar algo de sesiones anteriores
- **Hop 2 (0 tokens LLM):**
  ```powershell
  t3cortex recall "autenticación jwt" --project <slug>
  t3cortex recall "hook" --source sessions --limit 5
  t3cortex query "ADR-00" --project <slug> --zone decisions
  ```
- **Hop 3 (lectura quirúrgica):**
  ```powershell
  t3cortex show ADR-001 --project <slug>
  t3cortex show EXP-001 --project <slug>
  t3cortex show wiki/systems/t3code-obsidian-workflow#trampas-conocidas-en-windows
  t3cortex show antigravity:<id>#c1
  ```

### Al cambiar de fase o cerrar un hito
1. **Actualizar el foco actual (`NOW.md`, <= 1.5 KB):**
   ```powershell
   @"
   - [VERIFIED] Nueva sección desplegada y probada en local.
   - **Next:** Añadir tests E2E para el formulario de contacto.
   "@ | t3cortex now set --project <slug> --agent antigravity
   ```
2. **Registrar una decisión arquitectónica (ADR inmutable):**
   ```powershell
   t3cortex adr create --project <slug> --title "Migrar estilos a CSS Modules" --artifacts "src/styles/main.css"
   ```
   Si reemplaza una decisión anterior, añade `--supersedes ADR-001` y el antiguo desaparecerá automáticamente del `brief`.
3. **Crear un Handoff (solo 1 al cerrar un hito o cambiar de agente):**
   ```powershell
   @"
   ## Trabajo Completado
   - [VERIFIED] Refactorización terminada.
   ## Siguientes Pasos
   1. Revisar PR y desplegar.
   "@ | t3cortex handoff --project <slug> --agent antigravity --title "Fin de fase 1"
   ```
4. **Verificar higiene antes de terminar:**
   ```powershell
   t3cortex verify <slug> --hop1-only
   ```

## 2. Protocolo "Documenta en Wiki" (Bajo Demanda)

Solo cuando le digas al agente *"documenta en wiki"*:
- **Runbooks reutilizables** (herramientas, flags, errores recurrentes) → `vault/wiki/systems/<tool>.md` (`<= 5 KB`).
- **Casos de estudio cerrados** (hitos terminados, auditorías) → `vault/wiki/playbooks/YYYY-MM-DD-<proyecto>-<slug>.md` (`5–10 KB`, máx. `14 KB`).
- Siempre actualiza `vault/wiki/INDEX.md`, ejecuta `t3cortex index` y pasa `t3cortex verify <slug>`.

## 3. Recuperación desde Backup Local

Los backups se guardan en `%LOCALAPPDATA%\t3-cortex\backups\repo`:

```powershell
# Ver historial de un archivo concreto
git -C "$env:LOCALAPPDATA\t3-cortex\backups\repo" log --oneline -n 10 -- projects/t3-cortex/NOW.md

# Restaurar la última versión válida
git -C "$env:LOCALAPPDATA\t3-cortex\backups\repo" show HEAD:projects/t3-cortex/NOW.md > .\vault\projects\t3-cortex\NOW.md
```
