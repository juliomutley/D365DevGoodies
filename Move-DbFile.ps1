<#
    .SYNOPSIS
        Moves the data and log files of a database to other drives.

    .DESCRIPTION
        Shrinks the log first. Drives are set in the script: G: for data, H: for logs.

    .PARAMETER dbName
        Database to move. Default: 'AxDb'.

    .EXAMPLE
        PS C:\> .\Move-DbFile.ps1

        Moves the files of AxDb.

    .NOTES
        Run it elevated. Requires dbatools.

    .LINK
        https://github.com/juliomutley/D365DevGoodies/blob/main/docs/Move-DbFile.md
#>

param(
    [ArgumentCompleter({ param($c, $p, $w, $a, $f) & "$PSScriptRoot\Get-DbNameCompletion.ps1" -WordToComplete $w -BoundParameters $f })]
    [string]$dbName = 'AxDb'
)
$dataDrive='G:'
$LogDrive='H:'

If(!(test-path "$dataDrive\MSSQL_DATA"))
{
    New-Item -ItemType Directory -Force -Path "$dataDrive\MSSQL_DATA"
}

If(!(test-path "$logDrive\MSSQL_LOGS"))
{
    New-Item -ItemType Directory -Force -Path "$logDrive\MSSQL_LOGS"
}

Set-DbatoolsConfig -FullName 'sql.connection.trustcert' -Value $true -Register
Invoke-DbaDbShrink -SqlInstance . -Database $dbName -FileType Log -ShrinkMethod TruncateOnly

Move-DbaDbFile -SqlInstance . -Database $dbName -FileType Data -FileDestination "$dataDrive\MSSQL_DATA"
Move-DbaDbFile -SqlInstance . -Database $dbName -FileType Log  -FileDestination "$logDrive\MSSQL_LOGS"