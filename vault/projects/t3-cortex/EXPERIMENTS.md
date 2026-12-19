---
type: experiments
project: t3-cortex
updated_at: 2026-12-18T22:25:00Z
---

# Experiments — t3-cortex

Registra mediciones reproducibles de consumo de tokens, latencia o cobertura bajo encabezados `## EXP-NNN: Título`.

## EXP-001: Validación inicial de presupuesto Hop 1 en Windows
- **Fecha:** 2026-12-18
- **Hipótesis:** `t3cortex brief` mantiene el contexto inicial de sesión por debajo de 8.000 bytes (~2.000 tokens) integrando Git en vivo, invariantes, foco actual, ADRs activos y mapa de referencias.
- **Resultado:** `[VERIFIED]` Validado automáticamente en la suite de pruebas `tests/test_t3cortex.py` con recorte elegante (graceful trim) si el tamaño supera `--max-bytes`.
