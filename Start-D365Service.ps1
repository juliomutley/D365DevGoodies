<#
    .SYNOPSIS
        Enables and starts the D365 services. Same as Enable-D365Service.ps1.

    .EXAMPLE
        PS C:\> .\Start-D365Service.ps1

        Starts the services.

    .NOTES
        Run it elevated in Windows PowerShell 5.1.

    .LINK
        https://github.com/juliomutley/D365DevGoodies/blob/main/docs/Start-D365Service.md
#>

& "$PSScriptRoot\Enable-D365Service.ps1"
