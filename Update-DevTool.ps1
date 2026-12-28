<#
    .SYNOPSIS
        Updates installed apps, Visual Studio, its extensions and Windows.

    .DESCRIPTION
        RESTARTS THE COMPUTER if an update needs it, unless -NoReboot is given. Closes Visual Studio without saving.

    .PARAMETER NoReboot
        Installs the updates without restarting; restart later yourself. Default: off.

    .EXAMPLE
        PS C:\> .\Update-DevTool.ps1

        Updates everything, and restarts if needed.

    .EXAMPLE
        PS C:\> .\Update-DevTool.ps1 -NoReboot

        Updates everything without restarting.

    .NOTES
        Run it elevated, from the repository folder. Requires Chocolatey and the .NET SDK.

    .LINK
        https://github.com/juliomutley/D365DevGoodies/blob/main/docs/Update-DevTool.md
#>

param(
    [switch] $NoReboot
)

choco upgrade all -y
Set-DbatoolsConfig -FullName 'sql.connection.trustcert' -Value $true -Register
#region Update visual studio
Get-Process devenv | Stop-Process -ErrorAction Ignore

dotnet tool update -g dotnet-vs
vs update --all

#endregion

.\Install-VSExtension.ps1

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

# One of the two is always on: with neither, Install-WindowsUpdate stops to ask about the restart
Install-WindowsUpdate -MicrosoftUpdate -AcceptAll -AutoReboot:(-not $NoReboot) -IgnoreReboot:$NoReboot
#endregion