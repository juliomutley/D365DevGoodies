<#
    .SYNOPSIS
        Stops the D365 services and web hosts, and disables the services.

    .DESCRIPTION
        The services stay disabled after a reboot. Run enableServices.ps1 to undo.

    .EXAMPLE
        PS C:\> .\disableServices.ps1

        Stops and disables the services.

    .NOTES
        Run it elevated in Windows PowerShell 5.1.

    .LINK
        https://github.com/juliomutley/D365DevGoodies/blob/main/docs/disableServices.md
#>

#Requires -PSEdition Desktop

. "$PSScriptRoot\D365WebHost.ps1"

# Stops IIS Express and the AOSService app pool. IIS Express is not restarted by enableServices.ps1:
# Visual Studio starts it again when needed
Stop-D365WebHost

Get-Service DynamicsAxBatch `
    , Microsoft.Dynamics.AX.Framework.Tools.DMF.SSISHelperService.exe `
    , MR2012ProcessService `
    , W3SVC `
| Set-Service -StartupType Disabled


Get-Service DynamicsAxBatch `
    , Microsoft.Dynamics.AX.Framework.Tools.DMF.SSISHelperService.exe `
    , MR2012ProcessService `
    , W3SVC `
| Stop-Service
