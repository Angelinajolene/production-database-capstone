# Task 6 | MySQL backup for Windows PowerShell
$ErrorActionPreference = "Stop"

$Database = "saas_management"
$BackupDirectory = Join-Path $PSScriptRoot "backups"
$DefaultsFile = Join-Path $env:USERPROFILE ".my.cnf"

$DumpCommand = (Get-Command mysqldump -ErrorAction Stop).Source

if (-not (Test-Path $DefaultsFile)) {
    throw "MySQL credentials file not found: $DefaultsFile"
}

New-Item -ItemType Directory -Force -Path $BackupDirectory | Out-Null
$Timestamp = Get-Date -Format "yyyyMMdd_HHmmss"
$BackupFile = Join-Path $BackupDirectory "${Database}_${Timestamp}.sql"
$TempFile = "$BackupFile.tmp"

Write-Host "Starting backup of $Database..."

& $DumpCommand `
    "--defaults-extra-file=$DefaultsFile" `
    "--single-transaction" `
    "--quick" `
    "--routines" `
    "--triggers" `
    "--events" `
    "--databases" `
    $Database `
    "--result-file=$TempFile"

if ($LASTEXITCODE -ne 0) {
    Remove-Item $TempFile -ErrorAction SilentlyContinue
    throw "Database backup failed."
}

Move-Item -Force $TempFile $BackupFile
Write-Host "Backup completed: $BackupFile"

# Delete SQL backups older than 30 days.
Get-ChildItem -Path $BackupDirectory -Filter "${Database}_*.sql" -File |
    Where-Object { $_.LastWriteTime -lt (Get-Date).AddDays(-30) } |
    Remove-Item -Force

Write-Host "Retention cleanup completed (30 days)."
