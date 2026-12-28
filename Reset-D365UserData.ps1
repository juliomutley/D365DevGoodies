<#
    .SYNOPSIS
        Truncates saved form setups, last values, personalisations and the user log.

    .DESCRIPTION
        UNRECOVERABLE. Development databases only. D365 recreates the data on demand.

    .PARAMETER SqlInstance
        Default: '.'.

    .PARAMETER DatabaseName
        Default: 'AxDb'.

    .EXAMPLE
        PS C:\> .\Reset-D365UserData.ps1

        Truncates the tables in AxDb.

    .EXAMPLE
        PS C:\> .\Reset-D365UserData.ps1 -DatabaseName 'AxDb_Newest'

        Truncates the tables in a restored copy.

    .LINK
        https://github.com/juliomutley/D365DevGoodies/blob/main/docs/Reset-D365UserData.md
#>

#Requires -PSEdition Desktop

param(
    [string] $SqlInstance = '.',
    [ArgumentCompleter({ param($c, $p, $w, $a, $f) & "$PSScriptRoot\Get-DbNameCompletion.ps1" -WordToComplete $w -BoundParameters $f })]
    [string] $DatabaseName = 'AxDb'
)

$ActionFGColor = "White"
$ActionBGColor = "DarkGreen"

# Derived per-user state only -- never business data. Interpolated straight into the query below,
# so this must stay a hardcoded literal and never be driven by a parameter.
$DisposableTables = @(
     "formRunConfiguration"
    ,"SysLastValue"
    ,"SysUserLog"
    ,"sysPersonalization"
)

Write-Host ""
Write-Host "*** Purging disposable user data in $DatabaseName... ***" -ForegroundColor $ActionFGColor -BackgroundColor $ActionBGColor
Write-Host ""

# dbatools refuses self-signed SQL certificates by default; local dev instances use one.
Set-DbatoolsConfig -FullName 'sql.connection.trustcert' -Value $true -Register

$DisposableTables | ForEach-Object {
    Write-Host "purging $_"
    $sql = "truncate table $_"
    # SysUserLog can be very large on a long-lived dev box, so allow the truncate to take its time.
    Invoke-DbaQuery -SqlInstance $SqlInstance -Database $DatabaseName -Query $sql -QueryTimeout 0

}

Invoke-D365DataFlush -Class SysFlushData,SysFlushAod,SysDataCacheParameters
