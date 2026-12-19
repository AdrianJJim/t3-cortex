<#
.SYNOPSIS
  Instalador idempotente de T3Cortex para Windows (T3 Code + Antigravity + Codex + Claude).

.DESCRIPTION
  1. Instala el launcher `t3cortex.cmd` en `%LOCALAPPDATA%\t3-cortex\bin` y lo añade al PATH del usuario.
  2. Configura la fuente canónica en `%USERPROFILE%\.agents\` (`AGENTS.md`, `hooks.json`, `skills\t3cortex-memory\SKILL.md`).
  3. Copia/enlaza la configuración a los perfiles de T3 Code (Google Antigravity), Codex y Claude Code sin sobrescribir archivos manuales salvo con `-Force`.
  4. Construye el índice inicial SQLite FTS5 (`episodic.db`) fuera de la vault.
#>
param(
  [switch]$Force,
  [switch]$SkipIndex
)

$ErrorActionPreference = 'Stop'

$RepoDir = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$VaultDir = Join-Path $RepoDir 'vault'
$LocalBin = Join-Path $env:LOCALAPPDATA 't3-cortex\bin'
$CanonicalRoot = Join-Path $env:USERPROFILE '.agents'
$CanonicalAgents = Join-Path $CanonicalRoot 'AGENTS.md'
$CanonicalHooks = Join-Path $CanonicalRoot 'hooks.json'
$CanonicalSkillDir = Join-Path $CanonicalRoot 'skills\t3cortex-memory'

Write-Host "=== T3Cortex Windows Installer ===" -ForegroundColor Cyan
Write-Host "Repo:  $RepoDir"
Write-Host "Vault: $VaultDir"

# 1. Shim en %LOCALAPPDATA%\t3-cortex\bin\t3cortex.cmd
New-Item -ItemType Directory -Force -Path $LocalBin | Out-Null
$ShimPath = Join-Path $LocalBin 't3cortex.cmd'
$ShimContent = @"
@echo off
setlocal
if "%T3CORTEX_DIR%"=="" set "T3CORTEX_DIR=$VaultDir"
where py >nul 2>nul
if %ERRORLEVEL%==0 (
  py -3 "$RepoDir\bin\t3cortex.py" %*
  exit /b %ERRORLEVEL%
)
python "$RepoDir\bin\t3cortex.py" %*
exit /b %ERRORLEVEL%
"@
Set-Content -Path $ShimPath -Value $ShimContent -Encoding ASCII
Write-Host "[OK]   Launcher instalado: $ShimPath" -ForegroundColor Green

# 2. Añadir LocalBin al User PATH si no está presente
$UserPath = [Environment]::GetEnvironmentVariable('Path', 'User')
if (-not $UserPath) { $UserPath = '' }
$PathItems = $UserPath -split ';' | Where-Object { $_ -ne '' }
if ($PathItems -notcontains $LocalBin) {
  $NewPath = ($PathItems + $LocalBin) -join ';'
  [Environment]::SetEnvironmentVariable('Path', $NewPath, 'User')
  $env:Path = "$LocalBin;$env:Path"
  Write-Host "[OK]   Añadido al PATH de usuario: $LocalBin (reinicia terminales abiertas)" -ForegroundColor Green
} else {
  Write-Host "[OK]   Ya estaba en el PATH de usuario: $LocalBin" -ForegroundColor DarkGreen
}

# 3. Poblar fuente canónica %USERPROFILE%\.agents\
New-Item -ItemType Directory -Force -Path $CanonicalSkillDir | Out-Null
Copy-Item -Path (Join-Path $RepoDir 'config\agents\AGENTS.md') -Destination $CanonicalAgents -Force
Copy-Item -Path (Join-Path $RepoDir 'config\agents\skills\t3cortex-memory\SKILL.md') -Destination (Join-Path $CanonicalSkillDir 'SKILL.md') -Force

$HooksRaw = Get-Content -Path (Join-Path $RepoDir 'config\agents\hooks.json') -Raw -Encoding UTF8
$EscapedRepo = $RepoDir -replace '\\', '\\'
$HooksRendered = $HooksRaw.Replace('__REPO_DIR__', $EscapedRepo)
Set-Content -Path $CanonicalHooks -Value $HooksRendered -Encoding UTF8
Write-Host "[OK]   Configuración canónica actualizada en $CanonicalRoot" -ForegroundColor Green

function Sync-AgentFile {
  param([string]$Src, [string]$Dst)
  $DstParent = Split-Path -Parent $Dst
  New-Item -ItemType Directory -Force -Path $DstParent | Out-Null
  if ((Test-Path $Dst) -and (-not $Force)) {
    $SrcHash = (Get-FileHash $Src -Algorithm SHA256).Hash
    $DstHash = (Get-FileHash $Dst -Algorithm SHA256).Hash
    if ($SrcHash -eq $DstHash) {
      Write-Host "[OK]   Sin cambios: $Dst" -ForegroundColor DarkGreen
    } else {
      Write-Host "[SKIP] Archivo existente distinto (usa -Force para reemplazar): $Dst" -ForegroundColor Yellow
    }
    return
  }
  Copy-Item -Path $Src -Destination $Dst -Force
  Write-Host "[OK]   Sincronizado: $Dst" -ForegroundColor Green
}

# 4. Cablear perfiles de Google Antigravity dentro de T3 Code
# (Solo AGENTS.md — evita duplicar reglas en cada turno si también existe GEMINI.md idéntico)
$AgBase = Join-Path $env:USERPROFILE '.t3\userdata\providers\antigravity'
if (Test-Path $AgBase) {
  Get-ChildItem -Directory $AgBase | ForEach-Object {
    $CfgDir = Join-Path $_.FullName 'config'
    if (Test-Path $CfgDir) {
      Sync-AgentFile $CanonicalAgents (Join-Path $CfgDir 'AGENTS.md')
      $DupGemini = Join-Path $CfgDir 'GEMINI.md'
      if (Test-Path $DupGemini) {
        if ((Get-FileHash $DupGemini -Algorithm SHA256).Hash -eq (Get-FileHash $CanonicalAgents -Algorithm SHA256).Hash) {
          Remove-Item -Path $DupGemini -Force
          Write-Host "[OK]   Eliminado GEMINI.md duplicado para evitar doble carga de tokens: $DupGemini" -ForegroundColor Green
        }
      }
      Sync-AgentFile $CanonicalHooks (Join-Path $CfgDir 'hooks.json')
      Sync-AgentFile (Join-Path $CanonicalSkillDir 'SKILL.md') (Join-Path $CfgDir 'skills\t3cortex-memory\SKILL.md')
    }
  }
}

# 5. Cablear Codex y Claude si existen o crear estructura lista
Sync-AgentFile $CanonicalAgents (Join-Path $env:USERPROFILE '.codex\AGENTS.md')
Sync-AgentFile (Join-Path $CanonicalSkillDir 'SKILL.md') (Join-Path $env:USERPROFILE '.codex\skills\t3cortex-memory\SKILL.md')
Sync-AgentFile $CanonicalAgents (Join-Path $env:USERPROFILE '.claude\CLAUDE.md')
Sync-AgentFile (Join-Path $CanonicalSkillDir 'SKILL.md') (Join-Path $env:USERPROFILE '.claude\skills\t3cortex-memory\SKILL.md')

# 6. Construir índice episódico SQLite FTS5 inicial
if (-not $SkipIndex) {
  Write-Host "`nConstruyendo índice episódico local SQLite FTS5..." -ForegroundColor Cyan
  & $ShimPath index
  & $ShimPath verify --hop1-only
}

Write-Host "`n[DONE] T3Cortex instalado correctamente." -ForegroundColor Green
Write-Host "Abre '$VaultDir' en Obsidian -> Open folder as vault." -ForegroundColor Cyan
