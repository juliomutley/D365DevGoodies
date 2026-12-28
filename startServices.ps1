<#
    .SYNOPSIS
        Enables and starts the D365 services. Same as enableServices.ps1.

    .EXAMPLE
        PS C:\> .\startServices.ps1

        Starts the services.

    .NOTES
        Run it elevated in Windows PowerShell 5.1.

    .LINK
        https://github.com/juliomutley/D365DevGoodies/blob/main/docs/startServices.md
#>

& "$PSScriptRoot\enableServices.ps1"
