<#
.SYNOPSIS
  Backup local automático de la vault fuera del directorio sincronizado.

.DESCRIPTION
  Mantiene en `%LOCALAPPDATA%\t3-cortex\backups\`:
  1. Repositorio Git local con historial completo archivo por archivo.
  2. Archivo diario `.zip` con retención de 14 días.
  3. Refresco incremental del índice SQLite FTS5 (`t3cortex index --quiet`).
#>
param(
  [int]$RetentionDays = 14
)

$ErrorActionPreference = 'Stop'

$RepoDir = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$VaultDir = if ($env:T3CORTEX_DIR) { $env:T3CORTEX_DIR } else { Join-Path $RepoDir 'vault' }
$BackupRoot = if ($env:T3CORTEX_BACKUP_DIR) { $env:T3CORTEX_BACKUP_DIR } else { Join-Path $env:LOCALAPPDATA 't3-cortex\backups' }
$BackupRepo = Join-Path $BackupRoot 'repo'
$ArchiveDir = Join-Path $BackupRoot 'archives'

if (-not (Test-Path $VaultDir)) {
  Write-Error "Vault no encontrada: $VaultDir"
  exit 1
}

New-Item -ItemType Directory -Force -Path $BackupRepo, $ArchiveDir | Out-Null

if (-not (Test-Path (Join-Path $BackupRepo '.git'))) {
  git -C $BackupRepo init -q -b main
  git -C $BackupRepo config user.name 'T3Cortex Backup'
  git -C $BackupRepo config user.email 'backup@localhost'
}

# Espejar la vault excluyendo temporales y .git
$RobocopyArgs = @(
  $VaultDir, $BackupRepo,
  '/MIR', '/NFL', '/NDL', '/NJH', '/NJS', '/NP',
  '/XD', '.git', '.livesync',
  '/XF', '*.tmp', '*.temp', '*.lock', 'workspace.json', 'workspace-mobile.json'
)
& robocopy @RobocopyArgs | Out-Null
if ($LASTEXITCODE -ge 8) {
  Write-Error "Robocopy falló con código $LASTEXITCODE"
  exit 1
}

git -C $BackupRepo add -A
git -C $BackupRepo diff --cached --quiet
if ($LASTEXITCODE -ne 0) {
  $Ts = (Get-Date).ToUniversalTime().ToString('yyyy-MM-ddTHH:mm:ssZ')
  git -C $BackupRepo commit -q -m "snapshot: $Ts"
  Write-Host "[OK] Snapshot Git creado: snapshot: $Ts" -ForegroundColor Green
} else {
  Write-Host "[OK] Sin cambios en la vault desde el último snapshot." -ForegroundColor DarkGreen
}

# Archivo ZIP diario + limpieza de retención
$Day = (Get-Date).ToUniversalTime().ToString('yyyy-MM-dd')
$ZipPath = Join-Path $ArchiveDir "t3-cortex-$Day.zip"
if (-not (Test-Path $ZipPath)) {
  Compress-Archive -Path (Join-Path $VaultDir '*') -DestinationPath $ZipPath -Force
  Write-Host "[OK] Archivo diario creado: $ZipPath" -ForegroundColor Green
}

$Cutoff = (Get-Date).AddDays(-$RetentionDays)
Get-ChildItem -Path $ArchiveDir -Filter 't3-cortex-*.zip' | Where-Object { $_.LastWriteTime -lt $Cutoff } | Remove-Item -Force

# Refrescar índice episódico SQLite FTS5
$Cli = Join-Path $RepoDir 'bin\t3cortex.cmd'
if (Test-Path $Cli) {
  & $Cli index --quiet
}
Write-Host "[DONE] Backup local completado en $BackupRoot" -ForegroundColor Cyan
