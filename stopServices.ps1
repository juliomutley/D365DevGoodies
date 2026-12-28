<#
    .SYNOPSIS
        Stops and disables the D365 services, and stops IIS.

    .DESCRIPTION
        Run startServices.ps1 to undo.

    .EXAMPLE
        PS C:\> .\stopServices.ps1

        Stops everything.

    .NOTES
        Run it elevated in Windows PowerShell 5.1.

    .LINK
        https://github.com/juliomutley/D365DevGoodies/blob/main/docs/stopServices.md
#>

& "$PSScriptRoot\disableServices.ps1"

Get-Process Batch, xppcAgent -ErrorAction Ignore | Stop-Process -Force

iisreset.exe /stop
