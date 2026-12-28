<#
    .SYNOPSIS
        Restarts SQL Server, IIS and the D365 services.

    .EXAMPLE
        PS C:\> .\Restart-D365Service.ps1

        Restarts everything.

    .NOTES
        Run it elevated in Windows PowerShell 5.1.

    .LINK
        https://github.com/juliomutley/D365DevGoodies/blob/main/docs/Restart-D365Service.md
#>

& "$PSScriptRoot\Disable-D365Service.ps1"

Get-Process Batch -ErrorAction Ignore | Stop-Process -Force -ErrorAction Ignore

Restart-Service MSSQLSERVER -Force

# Sets the D365 services back to Automatic and starts them, plus SSRS and the AOSService app pool
& "$PSScriptRoot\Enable-D365Service.ps1"

iisreset.exe
