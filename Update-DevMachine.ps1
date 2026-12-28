<#
    .SYNOPSIS
        Updates installed apps, Visual Studio, its extensions and Windows.

    .DESCRIPTION
        RESTARTS THE COMPUTER if an update needs it, unless -NoReboot is given. Closes Visual Studio without saving.

    .PARAMETER NoReboot
        Installs the updates without restarting; restart later yourself. Default: off.

    .EXAMPLE
        PS C:\> .\Update-DevMachine.ps1

        Updates everything, and restarts if needed.

    .EXAMPLE
        PS C:\> .\Update-DevMachine.ps1 -WhatIf

        Lists the steps without running them.

    .EXAMPLE
        PS C:\> .\Update-DevMachine.ps1 -NoReboot

        Updates everything without restarting.

    .NOTES
        Run it elevated. Requires Chocolatey and the .NET SDK.

    .LINK
        https://github.com/juliomutley/D365DevGoodies/blob/main/docs/Update-DevMachine.md
#>

#Requires -RunAsAdministrator

[CmdletBinding(SupportsShouldProcess)]
param(
    [switch] $NoReboot
)

# Command-line programs report failure through their exit code, not as a PowerShell error.
# 1641 and 3010 mean success with a restart started or needed
function Write-ExitCodeWarning {
    param([string] $Command)

    if ($LASTEXITCODE -notin 0, 1641, 3010) {
        Write-Warning "$Command failed with exit code $LASTEXITCODE."
    }
}

if ($PSCmdlet.ShouldProcess('Chocolatey packages', 'Update')) {
    choco upgrade all -y
    Write-ExitCodeWarning 'choco upgrade'
}

if ($PSCmdlet.ShouldProcess('Visual Studio', 'Close and update')) {
    Get-Process devenv -ErrorAction Ignore | Stop-Process -Force -ErrorAction Ignore

    dotnet tool update -g dotnet-vs
    Write-ExitCodeWarning 'dotnet tool update'
    vs update --all
    Write-ExitCodeWarning 'vs update'
}

if ($PSCmdlet.ShouldProcess('Visual Studio extensions', 'Install')) {
    & "$PSScriptRoot\Install-VSExtension.ps1"
}

$rebootText = if ($NoReboot) { 'without restarting' } else { 'and restart if needed' }
if ($PSCmdlet.ShouldProcess('Windows and Microsoft updates', "Install $rebootText")) {
    if (Get-Module -ListAvailable -Name PSWindowsUpdate) {
        Write-Host "Updating powershell module PSWindowsUpdate"
        Update-Module -Name PSWindowsUpdate -Force
    }
    else {
        Write-Host "Installing powershell module PSWindowsUpdate"
        Install-Module -Name PSWindowsUpdate -SkipPublisherCheck -Scope AllUsers
    }
    Import-Module PSWindowsUpdate

    # One of the two is always on: with neither, Install-WindowsUpdate stops to ask about the restart
    Install-WindowsUpdate -MicrosoftUpdate -AcceptAll -AutoReboot:(-not $NoReboot) -IgnoreReboot:$NoReboot
}
