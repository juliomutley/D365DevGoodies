<#
    .SYNOPSIS
        Stops and disables the D365 services, and stops IIS.

    .DESCRIPTION
        Run Start-D365Service.ps1 to undo.

    .EXAMPLE
        PS C:\> .\Stop-D365Service.ps1

        Stops everything.

    .NOTES
        Run it elevated in Windows PowerShell 5.1.

    .LINK
        https://github.com/juliomutley/D365DevGoodies/blob/main/docs/Stop-D365Service.md
#>

& "$PSScriptRoot\Disable-D365Service.ps1"

Get-Process Batch, xppcAgent -ErrorAction Ignore | Stop-Process -Force

iisreset.exe /stop
