<#
    .SYNOPSIS
        Imports a BACPAC file into AxDB_Newest on the local SQL Server.

    .DESCRIPTION
        Takes no parameters: set $bacpacFile in the script first. Stops the D365 services and does not
        start them again.

    .EXAMPLE
        PS C:\> .\Import-AxDbBacpac.ps1

        Imports the file set in $bacpacFile.

    .NOTES
        Requires d365fo.tools and dbatools.

    .LINK
        https://github.com/juliomutley/D365DevGoodies/blob/main/docs/Import-AxDbBacpac.md
#>

#Requires -PSEdition Desktop

$bacpacFile = "D:\BacPac\PreProd.bacpac" 
$startTime = $(get-date)
$arguments = @(
    "/Action:Import"
    , "/SourceFile:$bacpacFile"
    , "/DiagnosticsFile:$bacpacFile.importlog"
    , '/TargetConnectionString:"Data Source=localhost;Initial Catalog=AxDB_Newest;Integrated Security=True;Trust Server Certificate=True;"'
    , '/p:CommandTimeout="0"'
)

if (!(Test-Path -Path $bacpacFile)) {
    Write-Host "BACPAC file not found at $bacpacFile"
    exit 1
}

& "$PSScriptRoot\Disable-D365Service.ps1"
Invoke-D365InstallSqlPackage -Latest

Set-DbaMaxDop -SqlInstance localhost -MaxDop 0
#Alocating 40% of the total server memory for sql server
$totalServerMemory = Get-WMIObject -Computername . -class win32_ComputerSystem | Select-Object -Expand TotalPhysicalMemory
$memoryForSqlServer = ($totalServerMemory * 0.40) / 1024 / 1024
Set-DbaMaxMemory -SqlInstance . -Max $memoryForSqlServer

&"C:\temp\d365fo.tools\SqlPackage\SqlPackage.exe" $arguments

#Setting MaxDop to 1 and allocating 15% of the total server memory for sql server
$memoryForSqlServer = ($totalServerMemory * 0.15) / 1024 / 1024
Set-DbaMaxDop -SqlInstance . -MaxDop 1
Set-DbaMaxMemory -SqlInstance . -Max $memoryForSqlServer

$elapsedTime = new-timespan $startTime $(get-date)
write-host "Elapsed:$($elapsedTime.ToString("hh\:mm\:ss"))"

Write-Host "Press any key to continue..."
$Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")