<#
    .SYNOPSIS
        Promotes a restored database to AxDb, keeping the current one as AxDb_old.

    .DESCRIPTION
        DESTRUCTIVE: permanently drops the previous AxDb_old. Restarts SQL Server and the D365 services.

    .PARAMETER AxDBNewest
        Database to promote. Default: 'AxDbNewest'.

    .EXAMPLE
        PS C:\> .\Rename-AxDbNewest.ps1

        Promotes AxDbNewest to AxDb.

    .EXAMPLE
        PS C:\> .\Rename-AxDbNewest.ps1 -AxDBNewest 'AxDb_Restored_20260728'

        Promotes another restored copy to AxDb.

    .NOTES
        Run elevated. Requires dbatools.

    .LINK
        https://github.com/juliomutley/D365DevGoodies/blob/main/docs/Rename-AxDbNewest.md
#>
param(
    [ArgumentCompleter({ param($c, $p, $w, $a, $f) & "$PSScriptRoot\Get-DbNameCompletion.ps1" -WordToComplete $w -BoundParameters $f })]
    [string]$AxDBNewest = "AxDbNewest"
)

$ErrorActionPreference = 'Stop'

function Test-Db($Name) {
    [bool](Get-DbaDatabase -SqlInstance . -Database $Name)
}

$identity = [Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
if (-not $identity.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    throw "Run this from an elevated PowerShell session - it stops and starts Windows services."
}

Set-DbatoolsConfig -FullName 'sql.connection.trustcert' -Value $true -Register

# Check the parameter before anything is stopped or dropped, so a typo cannot leave
# the environment half torn down.
if (-not (Test-Db $AxDBNewest)) {
    Write-Warning "Database '$AxDBNewest' does not exist. Nothing was changed."
    Write-Host "Available databases:"
    (Get-DbaDatabase -SqlInstance . -ExcludeSystem).Name | Sort-Object | Write-Host
    return
}
Write-Host "Found '$AxDBNewest' - promoting it to AxDb." -ForegroundColor Cyan

Write-Host "Stopping D365 F&O services" -ForegroundColor Cyan
# Stops IIS Express, the AOSService app pool and the D365 services
& "$PSScriptRoot\Disable-D365Service.ps1"
iisreset /stop

Get-Process Batch -ErrorAction Ignore | Stop-Process -Force

# Bouncing the engine is the reliable way to drop sessions still holding AxDb -
# a crashed AOS or an idle SSMS window will otherwise block the rename.
Write-Host "Restarting SQL Server to drop pending connections" -ForegroundColor Cyan
Stop-Service MSSQLSERVER -Force
Start-Service MSSQLSERVER

# 'Running' does not mean the engine is accepting connections yet.
$deadline = (Get-Date).AddMinutes(3)
while (-not (Test-DbaConnection -SqlInstance . -SkipPSRemoting -ErrorAction SilentlyContinue -WarningAction SilentlyContinue).ConnectSuccess) {
    if ((Get-Date) -gt $deadline) { throw "SQL Server did not accept connections within 3 minutes." }
    Start-Sleep -Seconds 3
}
Write-Host "SQL Server is back up." -ForegroundColor Green

Write-Host "Removing an old AxDB database if it exists" -ForegroundColor Cyan
if (Test-Db 'AxDb_old') {
    Get-DbaDatabase -SqlInstance . -Database AxDb_old | Remove-DbaDatabase -Confirm:$false
    if (Test-Db 'AxDb_old') { throw "AxDb_old could not be dropped - it is still in use." }
}

Write-Host "Renaming the current AxDB database to AxDB_old" -ForegroundColor Cyan
if (Test-Db 'AxDb') {
    Rename-DbaDatabase -SqlInstance . -Database AxDb -DatabaseName AxDb_old -FileName AxDb_old -LogicalName AxDb_old -Move
    if (Test-Db 'AxDb') { throw "AxDb still exists after renaming it to AxDb_old - stopping before the next rename overwrites it." }
}
else {
    Write-Warning "No AxDb found - nothing to keep as AxDb_old."
}

Write-Host "Renaming the backup acceptance database to AxDB" -ForegroundColor Cyan
Rename-DbaDatabase -SqlInstance . -Database $AxDBNewest -DatabaseName AxDb -FileName AxDB -LogicalName AxDB -Move

$axDb = Get-DbaDatabase -SqlInstance . -Database AxDb
if (-not $axDb -or -not $axDb.IsAccessible) {
    throw "AxDb is missing or not accessible after the rename - do not start the services, check SSMS first."
}
Write-Host "AxDb is live: $([math]::Round($axDb.SizeMB)) MB, status $($axDb.Status)." -ForegroundColor Green

Write-Host "Starting D365 F&O services" -ForegroundColor Cyan
# Sets the D365 services back to Automatic and starts them, plus SSRS and the AOSService app pool
& "$PSScriptRoot\Enable-D365Service.ps1"
iisreset /start

[system.media.systemsounds]::Hand.play()
