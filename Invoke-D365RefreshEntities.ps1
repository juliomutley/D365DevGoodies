<#
    .SYNOPSIS
        Refreshes the data entity list by running its class through SysClassRunner in the browser.

    .DESCRIPTION
        Needs a signed-in browser session and the VFFDevTools model. The refresh runs in that
        browser session, so keep the tab open until it reports completion.

    .PARAMETER ClassName
        Class to run. Default: VFFDevEntityListRefresh.

    .PARAMETER Url
        Environment URL. Default: the local environment.

    .EXAMPLE
        PS C:\> .\Invoke-D365RefreshEntities.ps1

        Refreshes the entity list of the local environment.

    .LINK
        https://github.com/juliomutley/D365DevGoodies/blob/main/docs/Invoke-D365RefreshEntities.md
#>

#Requires -PSEdition Desktop

[CmdletBinding()]
param (
    [string] $ClassName = 'VFFDevEntityListRefresh',

    [string] $Url
)

if ([string]::IsNullOrWhiteSpace($Url)) {
    Import-Module d365fo.tools -ErrorAction Stop
    $Url = (Get-D365Url).Url
}

$classRunnerUrl = '{0}/?mi=SysClassRunner&cls={1}' -f $Url.TrimEnd('/'), $ClassName

Write-Host "Opening $classRunnerUrl"
Start-Process $classRunnerUrl
