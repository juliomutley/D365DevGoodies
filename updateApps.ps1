<#
    .SYNOPSIS
        Updates installed apps, Visual Studio, its extensions and Windows.

    .DESCRIPTION
        RESTARTS THE COMPUTER if an update needs it, unless -NoReboot is given. Closes Visual Studio without saving.

    .PARAMETER NoReboot
        Installs the updates without restarting; restart later yourself. Default: off.

    .EXAMPLE
        PS C:\> .\updateApps.ps1

        Updates everything, and restarts if needed.

    .EXAMPLE
        PS C:\> .\updateApps.ps1 -NoReboot

        Updates everything without restarting.

    .NOTES
        Run it elevated, from the repository folder. Requires Chocolatey and the .NET SDK.

    .LINK
        https://github.com/juliomutley/D365DevGoodies/blob/main/docs/updateApps.md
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

.\InstallVsExtension.ps1

#region run windows update
$Module2Service = $('PSWindowsUpdate')

$Module2Service | ForEach-Object {
    if (Get-Module -ListAvailable -Name $_) {
        Write-Host "Updating powershell module" $_
        Update-Module -Name $_ -Force
    } 
    else {
        Write-Host "Installing powershell module" $_
        Install-Module -Name $_ -SkipPublisherCheck -Scope AllUsers
        Import-Module $_
    }
}
Install-Module PSWindowsUpdate
# One of the two is always passed: with neither, Install-WindowsUpdate stops to ask about the restart
$rebootOption = if ($NoReboot) { @{ IgnoreReboot = $true } } else { @{ AutoReboot = $true } }
Install-WindowsUpdate -MicrosoftUpdate -AcceptAll @rebootOption
#endregion