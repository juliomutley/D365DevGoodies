<#
.SYNOPSIS
    Runs a full D365 F&O database synchronisation with SQL Server and Defender tuned for the job.

.DESCRIPTION
    Wraps 'Invoke-D365DbSync' with the environment tweaks that make a sync run at a
    reasonable speed on a development box, then puts everything back afterwards.

    Sequence:
      1. Tell dbatools to trust the local SQL certificate (avoids connection errors).
      2. Raise SQL Server max memory to 70% of physical RAM and set MAXDOP to 0
         (unlimited parallelism) so the sync can use the whole machine.
      3. Turn off Windows Defender real-time monitoring, which otherwise scans every
         file the sync touches and slows it down considerably.
      4. Run the database synchronisation with detailed verbosity, logging to a freshly
         emptied log directory.
      5. Restore the machine for normal development use: Defender back on, and SQL Server
         max memory and the database's MAXDOP back to the values they had before step 2.
      6. Print the total elapsed time.

    The original max memory and MAXDOP are read before anything changes; if either cannot
    be read, the script stops without touching SQL Server or Defender.

    Steps 3-5 run inside a try/finally, so the restore happens even if the sync throws
    or the script is cancelled — the box is never left with Defender off and SQL Server
    holding 70% of RAM.

.PARAMETER DbName
    Database the MAXDOP settings are applied to. Defaults to 'AxDb'.
    Note: this only scopes the MAXDOP calls — 'Invoke-D365DbSync' always syncs the
    database configured for the local D365 environment, not this parameter.

.PARAMETER LogPath
    Directory the sync logs are written to. Defaults to 'syncLog' under the packages
    local directory of the local D365 environment.

    The directory is deleted before the sync runs, so each run's logs stand alone —
    do not point this at anything you want to keep.

.EXAMPLE
    .\syncDB.ps1

    Syncs the local D365 environment, tuning MAXDOP on 'AxDb' and logging to
    <PackagesLocalDirectory>\syncLog.

.EXAMPLE
    .\syncDB.ps1 -DbName 'AxDb_Newest'

    Same, but applies the MAXDOP changes to 'AxDb_Newest'.

.EXAMPLE
    .\syncDB.ps1 -LogPath 'D:\temp\syncLog'

    Same, but writes the sync logs to D:\temp\syncLog.

.NOTES
- Run it with Windows PowerShell 5.1 (`powershell.exe`), never PowerShell 7 (`pwsh`): d365fo.tools loads
  .NET Framework assemblies, and under `pwsh` the D365 tooling fails with misleading path errors. A
  `#Requires -PSEdition Desktop` line makes `pwsh` refuse to start the script with a clear message.
  From a `pwsh` or VS Code terminal:
  `powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "& '.\syncDB.ps1'"`
    Requires: d365fo.tools, dbatools.
    Must be run elevated — it changes SQL Server instance settings and Defender
    preferences.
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
