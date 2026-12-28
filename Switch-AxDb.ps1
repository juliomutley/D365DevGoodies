<#
    .SYNOPSIS
        Promotes a restored database to AxDb, keeping the current one as AxDb_old.

    .DESCRIPTION
        DESTRUCTIVE: permanently drops the previous AxDb_old. -Rollback drops nothing.
        Asks before changing anything, then restarts SQL Server and the D365 services.

    .PARAMETER AxDBNewest
        Database to promote. Default: 'AxDB_Newest'.

    .PARAMETER Rollback
        Swaps AxDb and AxDb_old instead. Run it again to swap them back.

    .EXAMPLE
        PS C:\> .\Switch-AxDb.ps1 -WhatIf

        Shows what would be promoted and dropped, without changing anything.

    .EXAMPLE
        PS C:\> .\Switch-AxDb.ps1

        Promotes AxDB_Newest to AxDb.

    .EXAMPLE
        PS C:\> .\Switch-AxDb.ps1 -Rollback

        Goes back to the previous AxDb.

    .NOTES
        Run it elevated in Windows PowerShell 5.1. Requires dbatools.

    .LINK
        https://github.com/juliomutley/D365DevGoodies/blob/main/docs/Switch-AxDb.md
#>
[CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'High', DefaultParameterSetName = 'Promote')]
param(
    [Parameter(ParameterSetName = 'Promote')]
    [ArgumentCompleter({ param($c, $p, $w, $a, $f) & "$PSScriptRoot\Get-DbNameCompletion.ps1" -WordToComplete $w -BoundParameters $f })]
    [string]$AxDBNewest = "AxDB_Newest",

    [Parameter(Mandatory = $true, ParameterSetName = 'Rollback')]
    [switch]$Rollback
)

$ErrorActionPreference = 'Stop'

function Test-Db($Name) {
    [bool](Get-DbaDatabase -SqlInstance . -Database $Name)
}

function Test-DbOnline($Name) {
    [bool](Get-DbaDatabase -SqlInstance . -Database $Name).IsAccessible
}

# A database can still be recovering after a restart or a rename, so give it time before giving up
function Wait-DbOnline($Name, $TimeoutSeconds = 300) {
    $deadline = (Get-Date).AddSeconds($TimeoutSeconds)
    while (-not (Test-DbOnline $Name)) {
        if ((Get-Date) -gt $deadline) {
            throw "$Name is not online after $TimeoutSeconds seconds. The D365 services are still stopped: check the databases in SSMS before starting them."
        }
        Start-Sleep -Seconds 3
    }
}

# Renames a database and its files, and stops the script unless the result is there and online
function Rename-Db($Name, $NewName) {
    Write-Host "Renaming $Name to $NewName" -ForegroundColor Cyan
    Rename-DbaDatabase -SqlInstance . -Database $Name -DatabaseName $NewName -FileName $NewName -LogicalName $NewName -Move
    if ((Test-Db $Name) -or -not (Test-Db $NewName)) {
        throw "Renaming $Name to $NewName did not complete. The D365 services are still stopped: check both databases in SSMS before starting them."
    }
    # dbatools takes the database offline to rename its files, and only warns if it fails to bring it back
    if ("$((Get-DbaDatabase -SqlInstance . -Database $NewName).Status)" -like '*Offline*') {
        Write-Warning "$NewName was left offline by the rename - bringing it online."
        Set-DbaDbState -SqlInstance . -Database $NewName -Online -Confirm:$false | Out-Null
    }
    Wait-DbOnline $NewName
}

$identity = [Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
if (-not $identity.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    throw "Run this from an elevated PowerShell session - it stops and starts Windows services."
}

Set-DbatoolsConfig -FullName 'sql.connection.trustcert' -Value $true -Register

# Every check comes before anything is stopped or dropped, so a refusal leaves the environment as it was.
$swapName = 'AxDb_swap'
if ($Rollback) {
    if (-not (Test-Db 'AxDb_old')) { throw "There is no AxDb_old to go back to. Nothing was changed." }
    if (Test-Db $swapName) { throw "'$swapName' exists, left by an interrupted rollback. Check it in SSMS first. Nothing was changed." }
    $target = 'AxDb and AxDb_old'
    $action = 'Swap the two databases and restart SQL Server and the D365 services'
}
else {
    # AxDb_old exists, so it would pass the check below, but it is dropped before the renames
    $AxDBNewest = $AxDBNewest.Trim()
    if ($AxDBNewest -in 'AxDb', 'AxDb_old', $swapName, 'master', 'model', 'msdb', 'tempdb') {
        throw "'$AxDBNewest' cannot be promoted. To go back to the previous database, use -Rollback. Nothing was changed."
    }
    if (-not (Test-Db $AxDBNewest)) {
        Write-Warning "Database '$AxDBNewest' does not exist. Nothing was changed."
        Write-Host "Available databases:"
        (Get-DbaDatabase -SqlInstance . -ExcludeSystem).Name | Sort-Object | Write-Host
        return
    }
    if (-not (Test-DbOnline $AxDBNewest)) { throw "'$AxDBNewest' is not online. Nothing was changed." }
    $target = "'$AxDBNewest'"
    $dropText = if (Test-Db 'AxDb_old') { 'PERMANENTLY DROP the existing AxDb_old, ' } else { '' }
    $action = "${dropText}keep AxDb as AxDb_old, promote to AxDb, and restart SQL Server and the D365 services"
}

if ((Test-Db 'AxDb') -and -not (Test-DbOnline 'AxDb')) {
    throw "AxDb is not online, so it cannot be renamed. Bring it online or remove it in SSMS first. Nothing was changed."
}

if (-not $PSCmdlet.ShouldProcess($target, $action)) { return }

# SQL Server leaves the files on disk when it drops an offline database, and an offline one cannot be
# renamed either
if ((Test-Db 'AxDb_old') -and -not (Test-DbOnline 'AxDb_old')) {
    Write-Host "Bringing AxDb_old online" -ForegroundColor Cyan
    Set-DbaDbState -SqlInstance . -Database AxDb_old -Online -Confirm:$false | Out-Null
    if (-not (Test-DbOnline 'AxDb_old')) { throw "AxDb_old could not be brought online. No database was dropped or renamed." }
}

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
foreach ($name in 'AxDb', 'AxDb_old', $(if (-not $Rollback) { $AxDBNewest })) {
    if ($name -and (Test-Db $name)) { Wait-DbOnline $name }
}

if ($Rollback) {
    if (Test-Db 'AxDb') { Rename-Db 'AxDb' $swapName }
    Rename-Db 'AxDb_old' 'AxDb'
    if (Test-Db $swapName) { Rename-Db $swapName 'AxDb_old' }
}
else {
    if (Test-Db 'AxDb_old') {
        Write-Host "Dropping the previous AxDb_old" -ForegroundColor Cyan
        Remove-DbaDatabase -SqlInstance . -Database AxDb_old -Confirm:$false
        if (Test-Db 'AxDb_old') { throw "AxDb_old could not be dropped - it is still in use." }
    }

    if (Test-Db 'AxDb') {
        Rename-Db 'AxDb' 'AxDb_old'
    }
    else {
        Write-Warning "No AxDb found - nothing to keep as AxDb_old."
    }

    Rename-Db $AxDBNewest 'AxDb'
}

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
