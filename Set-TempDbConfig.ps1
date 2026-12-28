<#
    .SYNOPSIS
        Sizes TempDB from the size of AxDb and the number of cores.

    .EXAMPLE
        PS C:\> .\Set-TempDbConfig.ps1

        Configures TempDB on the local instance.

    .NOTES
        Requires dbatools. Restart SQL Server afterwards.

    .LINK
        https://github.com/juliomutley/D365DevGoodies/blob/main/docs/Set-TempDbConfig.md
#>

$totalCores = $Env:NUMBER_OF_PROCESSORS
$axDbSize = Get-DbaDbSpace -SqlInstance . -Database axdb | Select-Object -First 1 | Select-Object -ExpandProperty UsedSpace
$tempDbTotalSize = $axDbSize.Megabyte * 0.20
$tempdbLogSize = ($tempDbTotalSize / $totalCores) * 2

Set-DbaTempDbConfig -SqlInstance . `
    -DataFileSize $tempDbTotalSize `
    -DataFileCount $totalCores `
    -LogFileSize $tempdbLogSize `
    -DisableGrowth