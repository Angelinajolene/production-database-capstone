# Task 6 | MySQL restore for Windows PowerShell
param(
    [Parameter(Mandatory = $true)]
    [string]$BackupFile
)

$ErrorActionPreference = "Stop"
$DefaultsFile = Join-Path $env:USERPROFILE ".my.cnf"
$MysqlCommand = (Get-Command mysql -ErrorAction Stop).Source

if (-not (Test-Path $DefaultsFile)) {
    throw "MySQL credentials file not found: $DefaultsFile"
}

$ResolvedBackup = (Resolve-Path -LiteralPath $BackupFile).Path
if (-not (Test-Path -LiteralPath $ResolvedBackup -PathType Leaf)) {
    throw "Backup file not found: $BackupFile"
}

Write-Warning "This restore imports the database contained in the SQL dump."
Write-Warning "Test in a separate recovery environment first."
$Confirmation = Read-Host "Type RESTORE to continue"
if ($Confirmation -cne "RESTORE") {
    Write-Host "Restore cancelled."
    exit 0
}

# cmd.exe handles input redirection for the SQL dump.
$MysqlArgs = "--defaults-extra-file=`"$DefaultsFile`""
$CommandLine = "`"$MysqlCommand`" $MysqlArgs < `"$ResolvedBackup`""
cmd.exe /d /s /c $CommandLine

if ($LASTEXITCODE -ne 0) {
    throw "Database restoration failed with exit code $LASTEXITCODE."
}

Write-Host "Restore command completed. Verify tables, routines, views and data."
