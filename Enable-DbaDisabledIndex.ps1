<#
    .SYNOPSIS
        Re-enables the disabled indexes in one database on the local SQL Server.

    .DESCRIPTION
        Rebuilds every index on each affected table, not only the disabled ones.

    .PARAMETER Database
        Database to fix. Exact name, no wildcards.

    .PARAMETER SqlInstance
        Default: 'localhost'.

    .EXAMPLE
        PS C:\> .\Enable-DbaDisabledIndex.ps1 -Database AXDB -WhatIf

        Shows which tables would be rebuilt, without changing anything.

    .LINK
        https://github.com/juliomutley/D365DevGoodies/blob/main/docs/Enable-DbaDisabledIndex.md
#>

#Requires -Modules dbatools
[CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'High')]
param(
    [Parameter(Mandatory)]
    [ArgumentCompleter({ param($c, $p, $w, $a, $f) & "$PSScriptRoot\Get-DbNameCompletion.ps1" -WordToComplete $w -BoundParameters $f })]
    [string]$Database,
    [string]$SqlInstance = 'localhost'
)

$ErrorActionPreference = 'Stop'

# -WhatIf:$false is required, not optional. Find-DbaDbDisabledIndex declares
# SupportsShouldProcess and gates its own SELECT behind ShouldProcess, so
# $WhatIfPreference propagating from this script would suppress discovery and
# make a dry run report "nothing disabled".
$disabled = Find-DbaDbDisabledIndex -SqlInstance $SqlInstance -Database $Database -EnableException -WhatIf:$false

if (-not $disabled) {
    Write-Host "No disabled indexes in $Database."
    return
}

foreach ($group in $disabled | Group-Object SchemaName, TableName) {

    $schema = $group.Group[0].SchemaName
    $table  = $group.Group[0].TableName
    $sql    = "ALTER INDEX ALL ON [$schema].[$table] REBUILD;"

    if (-not $PSCmdlet.ShouldProcess("$Database [$schema].[$table]", "REBUILD ALL ($($group.Count) disabled)")) {
        Write-Host $sql
        continue
    }

    try {
        Invoke-DbaQuery -SqlInstance $SqlInstance -Database $Database -Query $sql -EnableException
        Write-Host "Rebuilt  [$schema].[$table]  ($($group.Count) index(es) re-enabled)"
    } catch {
        Write-Warning "Failed   [$schema].[$table] : $($_.Exception.Message)"
    }
}

if (Find-DbaDbDisabledIndex -SqlInstance $SqlInstance -Database $Database -WhatIf:$false) {
    Write-Warning "Some indexes are still disabled."
}
