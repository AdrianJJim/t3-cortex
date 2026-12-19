---
id: ADR-001
type: adr
project: t3-cortex
title: Arquitectura 3-Hop con Vault en 4 Zonas y CLI Multiplataforma Stdlib
status: accepted
epistemic_level: decision
created_at: 2026-12-18
updated_at: 2026-12-18
updated_by: antigravity
artifacts: [bin/t3cortex.py, vault/_meta/SCHEMA.md]
supersedes: []
pin: true
summary: Adoptar 3-Hop Progressive Disclosure + SQLite FTS5 en Python stdlib compatible nativamente con Windows y T3 Code.
---

# ADR-001 — Arquitectura 3-Hop con Vault en 4 Zonas y CLI Multiplataforma Stdlib

## Contexto
- [VERIFIED] Cargar manualmente archivos de estado extensos o transcripciones completas al iniciar cada hilo en T3 Code desperdicia miles de tokens y genera desincronización con Git.
- [VERIFIED] El repositorio de referencia `Rubense110/agentvault` v2.5.2 demuestra que una vault Markdown de 4 zonas + Live Git Truth + SQLite FTS5 reduce drásticamente el consumo de tokens, pero depende de utilidades exclusivas de Linux (`fcntl`, `systemd`, `bash`, `rg`).

## Decisión
- [DECISION] Implementar `t3-cortex` en Python 3 estándar sin dependencias externas, reemplazando `fcntl` por un gestor de locks multiplataforma (`msvcrt` en Windows / `fcntl` en POSIX) y `ripgrep` por búsqueda regex nativa en Python.
- [DECISION] Alojar la vault lista para abrir en Obsidian en `vault/`, manteniendo `episodic.db`, locks y backups estrictamente fuera de la vault en `%LOCALAPPDATA%\t3-cortex\`.

## Consecuencias
- **Positivas:** Funciona de inmediato en Windows + T3 Code + Obsidian sin instalar dependencias ni levantar servidores vectoriales.
- **Trade-offs:** Para sincronización móvil opcional entre dispositivos se documenta el uso de Git o Self-hosted LiveSync por separado.
