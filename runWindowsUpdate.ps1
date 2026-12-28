<#
    .SYNOPSIS
        Installs all available Windows and Microsoft updates.

    .EXAMPLE
        PS C:\> .\runWindowsUpdate.ps1

        Installs the updates.

    .NOTES
        Run it elevated.

    .LINK
        https://github.com/juliomutley/D365DevGoodies/blob/main/docs/runWindowsUpdate.md
#>

#region run windows update
if (Get-Module -ListAvailable -Name PSWindowsUpdate) {
    Write-Host "Updating powershell module PSWindowsUpdate"
    Update-Module -Name PSWindowsUpdate -Force
}
else {
    Write-Host "Installing powershell module PSWindowsUpdate"
    Install-Module -Name PSWindowsUpdate -SkipPublisherCheck -Scope AllUsers
}
Import-Module PSWindowsUpdate

Install-WindowsUpdate -MicrosoftUpdate -AcceptAll
#endregion