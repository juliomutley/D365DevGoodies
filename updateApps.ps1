<#
    .SYNOPSIS
        Updates installed apps, Visual Studio, its extensions and Windows.

    .DESCRIPTION
        RESTARTS THE COMPUTER if an update needs it. Closes Visual Studio without saving.

    .EXAMPLE
        PS C:\> .\updateApps.ps1

        Updates everything.

    .NOTES
        Run it elevated, from the repository folder. Requires Chocolatey and the .NET SDK.

    .LINK
        https://github.com/juliomutley/D365DevGoodies/blob/main/docs/updateApps.md
#>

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
Install-WindowsUpdate -MicrosoftUpdate -AcceptAll -AutoReboot
#endregion