<#
    .SYNOPSIS
        Adds missing xml files of a single model to TFVC.

    .PARAMETER Model
        Package folder name.

    .EXAMPLE
        PS C:\> .\Add-D365TFSourceControl.ps1 -Model "MyModel"

        Adds the missing xml files of the "MyModel" model.

    .LINK
        https://github.com/juliomutley/D365DevGoodies/blob/main/docs/Add-D365TFSourceControl.md
#>

#Requires -PSEdition Desktop

param (
    [Parameter(Mandatory = $true)]
    [string]$Model
)

# Save the current location to restore it later
$currentLocation = Get-Location

# Retrieve Dynamics 365 environment settings
$D365Environment = Get-D365EnvironmentSettings

# Get the local directory for packages from the environment settings
$PackagesLocalDirectory = $D365Environment.Common.BinDir

# Navigate to the specified model's directory
Set-Location "$PackagesLocalDirectory\$Model"

# Locate the installation path of the latest Visual Studio instance
[string] $visualStudioInstallationPath = (Get-VSSetupInstance | Select-VSSetupInstance -Latest -Require Microsoft.Component.MSBuild).InstallationPath

# Find the TF.exe executable within the Visual Studio installation
$tfExe = (Get-ChildItem $visualStudioInstallationPath -Recurse -Filter "TF.exe" | Select-Object -First 1).FullName

# Define the arguments for the TFS "add" command
$TFArgs = @('add', './*.xml', '/recursive')

# Execute the TF.exe command to add missing XML files
&$tfExe $TFArgs

# Restore the original location
Set-Location $currentLocation