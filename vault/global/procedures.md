---
type: global
project: global
status: active
updated_at: 2026-12-18
summary: Procedimientos estándar para incorporar proyectos, cerrar hitos y documentar en wiki.
---

# Procedimientos Estándar

## Incorporar un Proyecto Nuevo
```powershell
t3cortex init-project <slug> --workspace "C:\ruta\al\repo" --goal "Objetivo principal" --write-memory-json
t3cortex index
t3cortex verify <slug> --hop1-only
```

## Cerrar un Hito o Cambiar de Fase
1. Reemplazar `NOW.md` de forma atómica con `t3cortex now set --project <slug> --agent antigravity --file <ruta>`.
2. Si se tomó una decisión arquitectónica relevante, registrarla con `t3cortex adr create`.
3. Si se transfiere el trabajo a otro hilo o agente, crear **1** handoff con `t3cortex handoff`.
4. Verificar higiene antes de cerrar: `t3cortex verify <slug> --hop1-only`.

## Documentar en Wiki (Bajo Demanda)
Solo cuando se pida explícitamente *"documenta en wiki"*:
- Runbook de herramienta/entorno → `wiki/systems/<tool>.md` (<= 5 KB).
- Caso de estudio cerrado → `wiki/playbooks/YYYY-MM-DD-<project>-<slug>.md` (5–10 KB, máx. 14 KB).
- Actualizar `wiki/INDEX.md` y ejecutar `t3cortex index` + `t3cortex verify <slug>`.
