---
type: wiki
project: global
status: active
epistemic_level: verified
created_at: 2026-12-18
updated_at: 2026-12-18
updated_by: antigravity
tags: [tokens, architecture, progressive-disclosure]
summary: Explicación del patrón 3-Hop Progressive Disclosure para reducir tokens en agentes de código.
---

# Patrón 3-Hop Progressive Disclosure

## Por qué ahorra tokens
Cargar toda la documentación o el historial de conversación en cada turno multiplica los tokens de entrada y degrada la atención del modelo. El patrón **3-Hop** impone un presupuesto estricto y carga detalle solo cuando hace falta:

## Los 3 Saltos
1. **Hop 1 (`brief`, <= 8 KB):** Orientación instantánea con verdad de Git en vivo + invariantes + foco actual + índice de ADRs activos.
2. **Hop 2 (`recall` / `query`, 0 tokens LLM):** Búsqueda determinista local mediante SQLite FTS5 (BM25) o regex por zona. Solo los fragmentos relevantes llegan al prompt.
3. **Hop 3 (`show`, lectura quirúrgica):** Lee únicamente un `ADR-NNN`, un `EXP-NNN`, un `#apartado` exacto de la wiki o un chunk concreto de una sesión anterior.
