<#
    .SYNOPSIS
        Enables and starts the D365 services, SSRS and the AOS app pool.

    .DESCRIPTION
        Undoes Disable-D365Service.ps1. IIS Express is left for Visual Studio to start.

    .EXAMPLE
        PS C:\> .\Enable-D365Service.ps1

        Enables and starts the services.

    .NOTES
        Run it elevated in Windows PowerShell 5.1. Requires d365fo.tools.

    .LINK
        https://github.com/juliomutley/D365DevGoodies/blob/main/docs/Enable-D365Service.md
#>

#Requires -PSEdition Desktop

Get-Service DynamicsAxBatch `
    , Microsoft.Dynamics.AX.Framework.Tools.DMF.SSISHelperService.exe `
    , MR2012ProcessService `
    , W3SVC `
    , SQLServerReportingServices `
| Set-Service -StartupType automatic

Start-D365Environment
Start-Service SQLServerReportingServices

# Starts the AOSService app pool (IIS Express is left for Visual Studio to start)
. "$PSScriptRoot\D365WebHost.ps1"
Start-D365WebHost