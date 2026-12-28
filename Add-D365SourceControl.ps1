<#
    .SYNOPSIS
        Adds untracked xml files of the configured models to TFVC.

    .DESCRIPTION
        Runs "tf add" in each model folder. Models without a descriptor on disk are skipped.

    .PARAMETER Models
        Package folder names. Default: ModelsToBuild from models.json.

    .PARAMETER PackagesLocalDirectory
        Default: the D365 environment's packages directory.

    .PARAMETER TfExePath
        Path to TF.exe. Pass it if already known; finding it is slow.

    .EXAMPLE
        PS C:\> .\Add-D365SourceControl.ps1

        Adds the untracked xml files of every ModelsToBuild model.

    .EXAMPLE
        PS C:\> .\Add-D365SourceControl.ps1 -Models 'FleetManagement'

        Adds the untracked xml files of one model.

    .LINK
        https://github.com/juliomutley/D365DevGoodies/blob/main/docs/Add-D365SourceControl.md
#>

#Requires -PSEdition Desktop

param(
    [Parameter(Mandatory = $false)]
    [string[]] $Models,

    [Parameter(Mandatory = $false)]
    [string] $PackagesLocalDirectory,

    [Parameter(Mandatory = $false)]
    [string] $TfExePath
)

#region variables
$ErrorBGColor = "Red"
$ErrorFGColor = "White"
$ActionFGColor = "White"
$ActionBGColor = "DarkGreen"
$FinishedFGColor = "Green"
$currentDirectory = Get-Location

if (-not $Models) {
    $Models = (& "$PSScriptRoot\Get-ModelConfig.ps1").ModelsToBuild
}

if (-not $PackagesLocalDirectory) {
    $PackagesLocalDirectory = (Get-D365EnvironmentSettings).Common.BinDir
}

if (-not $TfExePath) {
    [bool] $vsSetupExists = $null -ne (Get-Command Get-VSSetupInstance -ErrorAction SilentlyContinue)
    if (!$vsSetupExists)
    {
        Write-Verbose "Installing the VSSetup module..."
        Install-Module VSSetup -Scope CurrentUser -Force
    }
    # Select Visual Studio 2022 specifically (version 17.x)
    [string] $visualStudioInstallationPath = (Get-VSSetupInstance | Where-Object { $_.InstallationVersion -like '17.*' } | Select-VSSetupInstance -Latest -Require Microsoft.Component.MSBuild).InstallationPath

    $TfExePath = (Get-ChildItem $visualStudioInstallationPath -Recurse -Filter "TF.exe" | Select-Object -First 1).FullName
}
#endregion variables

#region Functions
function ElapsedTime($TaskStartTime) {
    $ElapsedTimeFGColor = "Cyan"
    $ElapsedTime = New-TimeSpan $TaskStartTime $(Get-Date)
    Write-Host "Elapsed time:$($ElapsedTime.ToString("hh\:mm\:ss"))" -ForegroundColor $ElapsedTimeFGColor
}

function Finished($StartTime) {
    Write-Host "Finished!" -ForegroundColor $FinishedFGColor
    ElapsedTime $StartTime
}
#endregion Functions

#Region Main
Write-Host ""
Write-Host "*** Adding untracked files to source control... ***" -ForegroundColor $ActionFGColor -BackgroundColor $ActionBGColor
Write-Host ""

$TaskStartTime = $(Get-Date)

try
{
    $Models | ForEach-Object {
        if (Test-Path "$PackagesLocalDirectory\$_\Descriptor\*.xml" -PathType Leaf)
        {
            [xml]$XmlDocument = Get-Content -Path "$PackagesLocalDirectory\$_\Descriptor\*.xml"

            $ModelName = $XmlDocument.AxModelInfo.Name

            Set-Location "$PackagesLocalDirectory\$_\$ModelName"
            $TFArgs = @('add', './*.xml', '/recursive')
            &$TfExePath $TFArgs
        }
    }
}
finally
{
    Set-Location $currentDirectory
}

Finished $TaskStartTime
#end region
