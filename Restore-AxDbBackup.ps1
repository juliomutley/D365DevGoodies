<#
    .SYNOPSIS
        Restores a SQL Server backup as AxDB_Newest, next to the live AxDb.

    .DESCRIPTION
        Checks the disk space first and leaves AxDb alone.
        Run Rename-AxDbNewest.ps1 afterwards to make the restored database live.

    .PARAMETER Path
        The .bak file. SQL Server reads it, so its service account needs access to it.

    .PARAMETER DatabaseName
        Name of the restored database. Default: 'AxDB_Newest'.

    .PARAMETER DataDirectory
        Folder for the data files. Default: the SQL Server default.

    .PARAMETER LogDirectory
        Folder for the log files. Default: the SQL Server default.

    .PARAMETER Force
        OVERWRITES the database if it already exists. Default: off.

    .PARAMETER ScriptOnly
        Returns the T-SQL instead of restoring.

    .EXAMPLE
        PS C:\> .\Restore-AxDbBackup.ps1 -Path "J:\MSSQL_BACKUP\Preprod.bak"

        Restores the backup as AxDB_Newest.

    .EXAMPLE
        PS C:\> .\Restore-AxDbBackup.ps1 -Path "J:\MSSQL_BACKUP\Preprod.bak" -ScriptOnly

        Returns the T-SQL without restoring anything.

    .NOTES
        Requires dbatools.

    .LINK
        https://github.com/juliomutley/D365DevGoodies/blob/main/docs/Restore-AxDbBackup.md
#>

[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory = $true)]
    [ValidateScript({ if (Test-Path -LiteralPath $_ -PathType Leaf) { $true } else { throw "Backup file '$_' not found." } })]
    [string] $Path,

    [ArgumentCompleter({ param($c, $p, $w, $a, $f) & "$PSScriptRoot\Get-DbNameCompletion.ps1" -WordToComplete $w -BoundParameters $f })]
    [string] $DatabaseName = 'AxDB_Newest',

    [string] $DataDirectory,

    [string] $LogDirectory,

    [switch] $Force,

    [switch] $ScriptOnly
)

$ErrorActionPreference = 'Stop'

Set-DbatoolsConfig -FullName 'sql.connection.trustcert' -Value $true -Register

# -Force must never reach the live database, its rollback copy or a system database
$DatabaseName = $DatabaseName.Trim()
if ($DatabaseName -in 'AxDb', 'AxDb_old', 'AxDb_swap', 'master', 'model', 'msdb', 'tempdb') {
    throw "'$DatabaseName' cannot be restored over. Restore under another name, then promote it with Rename-AxDbNewest.ps1."
}

$exists = [bool](Get-DbaDatabase -SqlInstance . -Database $DatabaseName -EnableException)
if ($exists -and -not $Force) {
    throw "Database '$DatabaseName' already exists. Pass -Force to overwrite it, or -DatabaseName to use another name."
}

$Path = (Resolve-Path -LiteralPath $Path).ProviderPath
$defaultPath = Get-DbaDefaultPath -SqlInstance . -EnableException
if (-not $DataDirectory) { $DataDirectory = $defaultPath.Data }
if (-not $LogDirectory) { $LogDirectory = $defaultPath.Log }

#region disk space
# The restored files have the size they had when the backup was taken, however small the .bak is
$requiredByDrive = @{}
foreach ($file in Read-DbaBackupHeader -SqlInstance . -Path $Path -FileList -EnableException) {
    $directory = if ($file.Type -eq 'L') { $LogDirectory } else { $DataDirectory }
    $requiredByDrive[[IO.Path]::GetPathRoot($directory).ToUpper()] += [long]$file.Size
}

if ($requiredByDrive.Count -eq 0) {
    throw "SQL Server could not read '$Path'. Check that it is a backup file and that the SQL Server service account has access to it. Nothing was restored."
}

# Files that are about to be overwritten give their space back
$reusableByDrive = @{}
if ($exists) {
    foreach ($file in Get-DbaDbFile -SqlInstance . -Database $DatabaseName -EnableException) {
        $reusableByDrive[[IO.Path]::GetPathRoot($file.PhysicalName).ToUpper()] += [long]$file.Size.Byte
    }
}

$shortage = foreach ($drive in $requiredByDrive.Keys | Sort-Object) {
    if ($drive -notmatch '^[A-Z]:') {
        Write-Warning "Cannot check the free space of $drive."
        continue
    }
    $required = $requiredByDrive[$drive]
    $available = ([IO.DriveInfo]$drive).AvailableFreeSpace + [long]$reusableByDrive[$drive]
    Write-Host ('{0} needs {1:n1} GB, {2:n1} GB available' -f $drive, ($required / 1GB), ($available / 1GB))
    if ($required -gt $available) { $drive }
}

if ($shortage) {
    $message = "Not enough disk space on $($shortage -join ', ')."
    if ($ScriptOnly) { Write-Warning $message } else { throw "$message Nothing was restored." }
}
#endregion disk space

$restore = @{
    SqlInstance              = '.'
    Path                     = $Path
    DatabaseName             = $DatabaseName
    DestinationDataDirectory = $DataDirectory
    DestinationLogDirectory  = $LogDirectory
    ReplaceDbNameInFile      = $true
    WithReplace              = $Force
    # Without it, dbatools reports a failed restore as a warning and carries on
    EnableException          = $true
}

if ($ScriptOnly) {
    Restore-DbaDatabase @restore -OutputScriptOnly
    return
}

$action = if ($exists) { "OVERWRITE with '$Path'" } else { "Restore from '$Path'" }
if (-not $PSCmdlet.ShouldProcess($DatabaseName, $action)) { return }

$startTime = Get-Date
Restore-DbaDatabase @restore | Out-Null

if (-not (Get-DbaDatabase -SqlInstance . -Database $DatabaseName -EnableException).IsAccessible) {
    throw "'$DatabaseName' is not online after the restore; check it in SSMS."
}

Write-Host "Restored '$DatabaseName' in $((New-TimeSpan $startTime (Get-Date)).ToString('hh\:mm\:ss'))." -ForegroundColor Green
Write-Host "To make it live, run: .\Rename-AxDbNewest.ps1 -AxDBNewest '$DatabaseName'"
