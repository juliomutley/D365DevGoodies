<#
    .SYNOPSIS
        Runs a full database sync with SQL Server and Defender tuned for speed.

    .DESCRIPTION
        Restores the original SQL Server and Defender settings afterwards, even if the sync fails.

    .PARAMETER DbName
        Database whose MAXDOP is tuned; the sync always uses the environment's own database. Default: 'AxDb'.

    .PARAMETER LogPath
        Log directory. DELETED before each run. Default: syncLog in the packages directory.

    .EXAMPLE
        PS C:\> .\Sync-D365Database.ps1

        Syncs the local environment.

    .NOTES
        Run elevated in Windows PowerShell 5.1.

    .LINK
        https://github.com/juliomutley/D365DevGoodies/blob/main/docs/Sync-D365Database.md
#>

#Requires -PSEdition Desktop

param(
    [ArgumentCompleter({ param($c, $p, $w, $a, $f) & "$PSScriptRoot\Get-DbNameCompletion.ps1" -WordToComplete $w -BoundParameters $f })]
    [string]$DbName = 'AxDb',

    [string]$LogPath
)

#region functions
# Prints how long has passed since $TaskStartTime, as hh:mm:ss.
function ElapsedTime($TaskStartTime) {
    $ElapsedTimeFGColor = "Cyan"
    $ElapsedTime = New-TimeSpan $TaskStartTime $(Get-Date)
    Write-Host "Elapsed time:$($ElapsedTime.ToString("hh\:mm\:ss"))" -ForegroundColor $ElapsedTimeFGColor
}

# Closing banner: "Finished!" plus the total run time.
function Finished($StartTime) {
    $FinishedFGColor = "Green"
    Write-Host "Finished!" -ForegroundColor $FinishedFGColor
    ElapsedTime $StartTime
}
#endregion Functions

$TaskStartTime = $(Get-Date)

# Resolved here rather than in the param block so the D365 module is loaded by the time we ask.
if (-not $LogPath) {
    $PackagesLocalDirectory = (Get-D365EnvironmentSettings).Common.BinDir
    $LogPath = Join-Path $PackagesLocalDirectory 'syncLog'
}

# dbatools refuses self-signed SQL certificates by default; local dev instances use one.
Set-DbatoolsConfig -FullName 'sql.connection.trustcert' -Value $true -Register

# Remember the current settings so the finally block puts back exactly what was there,
# not a fixed value. MaxValue is in MB; DatabaseMaxDop is the database-scoped setting that
# Set-DbaMaxDop -Database changes. Stop before changing anything if either can't be read.
$originalMaxMemory = (Get-DbaMaxMemory -SqlInstance .).MaxValue
$originalMaxDop    = (Test-DbaMaxDop -SqlInstance . | Where-Object Database -eq $DbName).DatabaseMaxDop

if ($null -eq $originalMaxMemory -or $null -eq $originalMaxDop) {
    throw "Could not read the current SQL Server max memory or the MAXDOP of '$DbName'; nothing was changed."
}

Write-Host "Saved SQL Server max memory: $originalMaxMemory MB, MAXDOP of ${DbName}: $originalMaxDop"

# Memory limits are expressed in MB, so convert from the bytes WMI reports.
$totalServerMemory = Get-CimInstance -ClassName Win32_ComputerSystem | Select-Object -ExpandProperty TotalPhysicalMemory
$memoryForSqlServer = ($totalServerMemory * 0.7) / 1024 / 1024

# Give SQL Server the machine for the duration of the sync.
Set-DbaMaxMemory -SqlInstance . -Max $memoryForSqlServer
Set-DbaMaxDop -SqlInstance . -Database $DbName -MaxDop 0

try {
    # Real-time scanning inspects every file the sync writes; disabling it is the single
    # biggest speed-up here.
    Set-MpPreference -DisableRealtimeMonitoring $true

    # Start from an empty log directory so this run's logs are not mixed with the last one's.
    Remove-Item $LogPath -Recurse -Force -ErrorAction Ignore

    Invoke-D365DbSync -LogPath $LogPath -Verbosity Detailed
}
finally {
    # Always hand the machine back, even if the sync failed or was interrupted.
    Set-MpPreference -DisableRealtimeMonitoring $false

    Set-DbaMaxMemory -SqlInstance . -Max $originalMaxMemory
    Set-DbaMaxDop -SqlInstance . -Database $DbName -MaxDop $originalMaxDop

    Write-Host "Restored SQL Server max memory: $originalMaxMemory MB, MAXDOP of ${DbName}: $originalMaxDop"
}

Finished $TaskStartTime
