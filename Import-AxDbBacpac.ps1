<#
    .SYNOPSIS
        Imports a BACPAC file as AxDB_Newest, next to the live AxDb.

    .DESCRIPTION
        Stops the D365 services during the import and starts them again if they were running.
        Run Rename-AxDbNewest.ps1 afterwards to make the imported database live.

    .PARAMETER Path
        The .bacpac file.

    .PARAMETER DatabaseName
        Name of the new database. Default: 'AxDB_Newest'.

    .PARAMETER Force
        DROPS the database first if it already exists. Default: off.

    .EXAMPLE
        PS C:\> .\Import-AxDbBacpac.ps1 -Path "J:\temp\PreProd.bacpac"

        Imports the file as AxDB_Newest.

    .EXAMPLE
        PS C:\> .\Import-AxDbBacpac.ps1 -Path "J:\temp\PreProd.bacpac" -WhatIf

        Runs the checks without importing anything.

    .NOTES
        Run it elevated in Windows PowerShell 5.1. Requires d365fo.tools and dbatools. Takes hours.

    .LINK
        https://github.com/juliomutley/D365DevGoodies/blob/main/docs/Import-AxDbBacpac.md
#>

#Requires -PSEdition Desktop
#Requires -RunAsAdministrator

[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory = $true)]
    [ValidateScript({ if (Test-Path -LiteralPath $_ -PathType Leaf) { $true } else { throw "BACPAC file '$_' not found." } })]
    [string] $Path,

    [ArgumentCompleter({ param($c, $p, $w, $a, $f) & "$PSScriptRoot\Get-DbNameCompletion.ps1" -WordToComplete $w -BoundParameters $f })]
    [string] $DatabaseName = 'AxDB_Newest',

    [switch] $Force
)

$ErrorActionPreference = 'Stop'

Set-DbatoolsConfig -FullName 'sql.connection.trustcert' -Value $true -Register

# -Force must never reach the live database, its rollback copy or a system database
$DatabaseName = $DatabaseName.Trim()
if ($DatabaseName -in 'AxDb', 'AxDb_old', 'AxDb_swap', 'master', 'model', 'msdb', 'tempdb') {
    throw "'$DatabaseName' cannot be imported over. Import under another name, then promote it with Rename-AxDbNewest.ps1."
}

$existing = Get-DbaDatabase -SqlInstance . -Database $DatabaseName -EnableException
if ($existing -and -not $Force) {
    throw "Database '$DatabaseName' already exists. Pass -Force to drop it first, or -DatabaseName to use another name."
}

$Path = (Resolve-Path -LiteralPath $Path).ProviderPath

#region disk space
# The uncompressed table data is the least the database can need; its indexes come on top
Add-Type -AssemblyName System.IO.Compression.FileSystem
try { $archive = [IO.Compression.ZipFile]::OpenRead($Path) }
catch { throw "'$Path' is not a valid BACPAC file: $($_.Exception.InnerException.Message) Nothing was changed." }
try { $required = [long]($archive.Entries | Measure-Object -Property Length -Sum).Sum }
finally { $archive.Dispose() }

$drive = [IO.Path]::GetPathRoot((Get-DbaDefaultPath -SqlInstance . -EnableException).Data)
$available = ([IO.DriveInfo]$drive).AvailableFreeSpace
if ($existing) {
    # The files of the dropped database give their space back
    foreach ($file in Get-DbaDbFile -SqlInstance . -Database $DatabaseName -EnableException) {
        if ([IO.Path]::GetPathRoot($file.PhysicalName) -eq $drive) { $available += [long]$file.Size.Byte }
    }
}
Write-Host ('{0} needs at least {1:n1} GB plus indexes, {2:n1} GB available' -f $drive, ($required / 1GB), ($available / 1GB))
if ($required -gt $available) { throw "Not enough disk space on $drive. Nothing was changed." }
if ($required * 1.5 -gt $available) {
    Write-Warning "$drive may run out of space: indexes can add a lot to the minimum above."
}
#endregion disk space

$action = if ($existing) { "DROP it, then import '$Path'" } else { "Import '$Path'" }
if (-not $PSCmdlet.ShouldProcess($DatabaseName, $action)) { return }

$startTime = Get-Date

# Before anything is stopped, so a failed download leaves the environment as it was
$sqlPackage = 'C:\temp\d365fo.tools\SqlPackage\SqlPackage.exe'
try { Invoke-D365InstallSqlPackage -Latest }
catch { Write-Warning "Could not download the latest SqlPackage: $($_.Exception.Message)" }
if (-not (Test-Path -LiteralPath $sqlPackage)) { throw "SqlPackage.exe not found at $sqlPackage. Nothing was changed." }

# Read before anything changes, so the finally block puts back exactly what was there
$originalMaxMemory = (Get-DbaMaxMemory -SqlInstance . -EnableException).MaxValue
$originalMaxDop = (Get-DbaSpConfigure -SqlInstance . -Name MaxDegreeOfParallelism -EnableException).ConfiguredValue
if ($null -eq $originalMaxMemory -or $null -eq $originalMaxDop) {
    throw "Could not read the SQL Server max memory or MAXDOP. Nothing was changed."
}
$servicesWereRunning = (Get-Service DynamicsAxBatch, W3SVC -ErrorAction Ignore).Status -contains 'Running'

try {
    & "$PSScriptRoot\Disable-D365Service.ps1"

    # At least 40% of the RAM, and never less than the server already has
    $totalMemory = (Get-CimInstance -ClassName Win32_ComputerSystem).TotalPhysicalMemory / 1MB
    $importMemory = [int][Math]::Max($originalMaxMemory, $totalMemory * 0.40)
    Set-DbaMaxMemory -SqlInstance . -Max $importMemory -EnableException | Out-Null
    Set-DbaMaxDop -SqlInstance . -MaxDop 0 -EnableException | Out-Null

    if ($existing) {
        # SQL Server leaves the files on disk when it drops an offline database
        if (-not $existing.IsAccessible) {
            Set-DbaDbState -SqlInstance . -Database $DatabaseName -Online -Confirm:$false -EnableException | Out-Null
        }
        Remove-DbaDatabase -SqlInstance . -Database $DatabaseName -Confirm:$false -EnableException | Out-Null
    }

    $arguments = @(
        '/Action:Import'
        "/SourceFile:$Path"
        "/DiagnosticsFile:$Path.importlog"
        '/TargetServerName:localhost'
        "/TargetDatabaseName:$DatabaseName"
        '/TargetTrustServerCertificate:True'
        '/p:CommandTimeout=0'
    )

    # SqlPackage reports failure through its exit code; its error output must not stop the script first
    $ErrorActionPreference = 'Continue'
    & $sqlPackage $arguments
    $exitCode = $LASTEXITCODE
    $ErrorActionPreference = 'Stop'

    if ($exitCode -ne 0) {
        throw "SqlPackage failed with exit code $exitCode; see $Path.importlog. '$DatabaseName' may be incomplete: run again with -Force to replace it."
    }
}
finally {
    # Each step on its own, so one failure does not skip the others
    $ErrorActionPreference = 'Stop'
    try { Set-DbaMaxMemory -SqlInstance . -Max $originalMaxMemory -EnableException | Out-Null }
    catch { Write-Warning "Could not restore max memory to $originalMaxMemory MB: $($_.Exception.Message)" }
    try { Set-DbaMaxDop -SqlInstance . -MaxDop $originalMaxDop -EnableException | Out-Null }
    catch { Write-Warning "Could not restore MAXDOP to ${originalMaxDop}: $($_.Exception.Message)" }
    if ($servicesWereRunning) {
        try { & "$PSScriptRoot\Enable-D365Service.ps1" }
        catch { Write-Warning "Could not start the D365 services: $($_.Exception.Message)" }
    }
}

Write-Host "Imported '$DatabaseName' in $((New-TimeSpan $startTime (Get-Date)).ToString('hh\:mm\:ss'))." -ForegroundColor Green
Write-Host "To make it live, run: .\Rename-AxDbNewest.ps1 -AxDBNewest '$DatabaseName'"
