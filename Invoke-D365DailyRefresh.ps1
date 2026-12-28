<#
    .SYNOPSIS
        Unattended full refresh: get latest, compile all models, sync the database, refresh entities.

    .DESCRIPTION
        Models come from models.json. Takes hours; logs a transcript to d:\temp.
        The entity refresh runs only when tenantId, clientId and secretKey are all given.

    .PARAMETER tenantId
        Microsoft Entra tenant id.

    .PARAMETER clientId
        Entra application (client) id.

    .PARAMETER secretKey
        Client secret of that application.

    .PARAMETER ResetUserData
        Truncates the user-data tables first (see Reset-D365UserData.ps1). Unrecoverable. Default: off.

    .EXAMPLE
        PS C:\> .\Invoke-D365DailyRefresh.ps1

        Runs the full refresh, without the entity refresh.

    .EXAMPLE
        PS C:\> .\Invoke-D365DailyRefresh.ps1 -tenantId $tenant -clientId $client -secretKey $secret

        Runs the full refresh and then refreshes the entity list.

    .NOTES
        Run elevated in Windows PowerShell 5.1.

    .LINK
        https://github.com/juliomutley/D365DevGoodies/blob/main/docs/Invoke-D365DailyRefresh.md
#>

#Requires -PSEdition Desktop

[CmdletBinding()]
Param(
    [Parameter(Mandatory=$false, ValueFromPipeline=$true)]
    [String] $tenantId,

    [Parameter(Mandatory=$false, ValueFromPipeline=$true)]
    [String] $clientId,

    [Parameter(Mandatory=$false, ValueFromPipeline=$true)]
    [string] $secretKey,

    [Parameter(Mandatory=$false)]
    [switch] $ResetUserData
)

# Bail out before touching the environment rather than failing mid-run
$CurrentPrincipal = [Security.Principal.WindowsPrincipal]::new([Security.Principal.WindowsIdentity]::GetCurrent())
if (-not $CurrentPrincipal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host ""
    Write-Host "*** This script must run elevated. Re-run it as administrator. ***" -ForegroundColor White -BackgroundColor Red
    Write-Host ""
    exit 1
}

if(-not(Test-Path "d:\temp"))
{
    mkdir "d:\temp"
}
$execDate = (Get-Date).tostring('yyyyMMdd')
Start-Transcript "d:\temp\updateDevLog$execDate.log" -Force

Set-MpPreference -DisableRealtimeMonitoring $true

#region install modules
$Module2Service = $('dbatools',
    'd365fo.tools',
    'd365fo.integrations')

$Module2Service | ForEach-Object {
    if (Get-Module -ListAvailable -Name $_) {
        Write-Host "Updating powershell module" $_
        Update-Module -Name $_ -Force
    } 
    else {
        Write-Host "Installing powershell module" $_
        Install-Module -Name $_ -SkipPublisherCheck -Scope AllUsers
    }
    Import-Module $_
}
#endregion

#region models
$ModelConfig        = & "$PSScriptRoot\Get-ModelConfig.ps1"
$Models2Compile     = $ModelConfig.ModelsToBuild
$Models2UndoChanges = $ModelConfig.ModelsToUndoChanges
#endregion models

#region variables
$ErrorBGColor = "Red"
$ErrorFGColor = "White"
$ActionFGColor = "White"
$ActionBGColor = "DarkGreen"
$FinishedFGColor = "Green"
$D365Environment = Get-D365EnvironmentSettings
$currentDirectory = Get-Location
$ExecutionStartTime = $(Get-Date)
$PackagesLocalDirectory = $D365Environment.Common.BinDir

[bool] $vsSetupExists = $null -ne (Get-Command Get-VSSetupInstance -ErrorAction SilentlyContinue)
if (!$vsSetupExists)
{
    Write-Verbose "Installing the VSSetup module..."
    Install-Module VSSetup -Scope CurrentUser -Force
}
# Select Visual Studio 2022 specifically (version 17.x)
[string] $visualStudioInstallationPath = (Get-VSSetupInstance | Where-Object { $_.InstallationVersion -like '17.*' } | Select-VSSetupInstance -Latest -Require Microsoft.Component.MSBuild).InstallationPath

$tfExe = (Get-ChildItem $visualStudioInstallationPath -Recurse -Filter "TF.exe" | Select-Object -First 1).FullName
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

function pause ($message) {
    Write-Host ""
    Write-Host "*** $message ***" -ForegroundColor $ErrorFGColor -BackgroundColor $ErrorBGColor
    Write-Host
}

#endregion Functions

#Region Main
stop-process -name devenv -ErrorAction Ignore

# Opt-in: the table list lives in Reset-D365UserData.ps1, shared with the other orchestrators
if ($ResetUserData) {
    & "$PSScriptRoot\Reset-D365UserData.ps1"
}

Write-Host ""
Write-Host "*** Stopping services... ***" -ForegroundColor $ActionFGColor -BackgroundColor $ActionBGColor
Write-Host ""

$TaskStartTime = $(Get-Date)

# Stops IIS Express before the environment is killed (Visual Studio starts it again when needed);
# the compile loop below passes -RestartWebHost:$false, since the environment stays down until the sync is done
. "$PSScriptRoot\D365WebHost.ps1"
Stop-D365IISExpress

Stop-D365Environment -Kill

Finished $TaskStartTime

#clear IIS logs
Get-ChildItem -File "C:\inetpub\logs\LogFiles" -Recurse | Where-Object {$_.CreationTime -lt ((Get-Date).AddDays(-7).Date)} | Remove-Item

Write-Host ""
Write-Host "*** Undoing ISV changes... ***" -ForegroundColor $ActionFGColor -BackgroundColor $ActionBGColor
Write-Host ""

$TaskStartTime = $(Get-Date)

$Models2UndoChanges | ForEach-Object {
    $TFArgs = @('undo', '*', '/recursive', '/noprompt') 
    if(!(Test-Path "$packagesLocalDirectory\$_"))
    {
        Write-Host ""
        Write-Host "*** $_ not found, try a get latest from Visual Studio... ***" -ForegroundColor $ErrorFGColor -BackgroundColor $ErrorBGColor
        Write-Host ""
        Pause("Press any key to continue...")
        Set-Location $currentDirectory
        exit
    }
    Set-Location "$packagesLocalDirectory\$_"
    &$tfExe $TFArgs
    if($LASTEXITCODE -gt 1)
    {
        Write-Host ""
        Write-Host "*** $_ failed to undo changes, aborting... ***" -ForegroundColor $ErrorFGColor -BackgroundColor $ErrorBGColor
        Write-Host ""
        Pause("Press any key to continue...")
        Set-Location $currentDirectory
        exit
    }
}

Finished $TaskStartTime

Write-Host ""
Write-Host "*** Getting latest changes from Azure DevOps... ***" -ForegroundColor $ActionFGColor -BackgroundColor $ActionBGColor
Write-Host ""

$TaskStartTime = $(Get-Date)

$Models2Compile | ForEach-Object {
    $TFArgs = @('get', '/recursive')
    if(!(Test-Path "$packagesLocalDirectory\$_"))
    {
        Write-Host ""
        Write-Host "*** $_ not found, try a get latest from Visual Studio... ***" -ForegroundColor $ErrorFGColor -BackgroundColor $ErrorBGColor
        Write-Host ""
        Set-Location $currentDirectory
        Pause("Press any key to continue...")
        exit
    }
    Set-Location "$packagesLocalDirectory\$_"
    &$tfExe $TFArgs
    if($LASTEXITCODE -gt 1)
    {
        Write-Host ""
        Write-Host "*** $_ failed to get latest changes, aborting... ***" -ForegroundColor $ErrorFGColor -BackgroundColor $ErrorBGColor
        Write-Host ""
        Pause("Press any key to continue...")
        Set-Location $currentDirectory
        exit
    }
}

Finished $TaskStartTime

# Recipe lives in Add-D365SourceControl.ps1 -- change it there, not here.
& "$PSScriptRoot\Add-D365SourceControl.ps1" -Models $Models2Compile -PackagesLocalDirectory $PackagesLocalDirectory -TfExePath $tfExe

$TaskStartTime = $(Get-Date)

# Invoke-D365ModelCompile.ps1 throws on a label or compilation error rather than exiting, since an
# exit in a child script would only end the child and let this one run on into the sync.
# Real-time monitoring is already off for the whole run (see above); the child sees that and leaves it off,
# rather than switching it back on after the first model.
try
{
    $Models2Compile | ForEach-Object {
        & "$PSScriptRoot\Invoke-D365ModelCompile.ps1" -Model $_ -RestartWebHost:$false
    }
}
catch
{
    Write-Host ""
    Write-Host "*** $($_.Exception.Message) ***" -ForegroundColor $ErrorFGColor -BackgroundColor $ErrorBGColor
    Write-Host ""
    Set-Location $currentDirectory
    Set-MpPreference -DisableRealtimeMonitoring $false
    Stop-Transcript
    exit 1
}

Write-Host ""
Write-Host "*** Finished servicing all models. ***" -ForegroundColor $ActionFGColor -BackgroundColor $ActionBGColor
Write-Host ""

ElapsedTime $TaskStartTime
#end region

#region sync db
Write-Host ""
Write-Host "*** Syncronizing database... ***" -ForegroundColor $ActionFGColor -BackgroundColor $ActionBGColor
Write-Host ""

$TaskStartTime = $(Get-Date)

# Sync-D365Database.ps1 owns the whole recipe: SQL max memory and MAXDOP up for the sync and back down
# afterwards, in a finally so an interrupted sync still hands the machine back.
& "$PSScriptRoot\Sync-D365Database.ps1"

Write-Host ""
Write-Host "*** Starting services... ***" -ForegroundColor $ActionFGColor -BackgroundColor $ActionBGColor
Write-Host ""

&"$PSScriptRoot\Enable-D365Service.ps1"
Start-D365Environment

Finished $TaskStartTime

Write-Host ""
Write-Host "*** All done! ***" -ForegroundColor $ActionFGColor -BackgroundColor $ActionBGColor
Write-Host ""

#end region

ElapsedTime $ExecutionStartTime
$MenuItem = 'FeatureManagementCheckForUpdates'

$D365Url = Get-D365Url
$D365Url = $D365Url.Url
Write-Host "$D365Url/?mi=$MenuItem"

Set-Location $currentDirectory

Start-Process "$D365Url/?mi=$MenuItem"

# Refresh data entities
if (($tenantId -eq $null -or $tenantId -eq "") `
    -or ($clientId -eq $null -or $clientId -eq "") `
    -or ($secretKey -eq $null -or $secretKey -eq "")) {
    # Do nothing
}    
else {
    # Update Microsoft Entra application    
    $appName = "Automation"
    $adminUser = "admin"

    $deleteAppSql = "DELETE FROM [dbo].[SYSAADCLIENTTABLE] WHERE AADCLIENTID = '$clientId'"
    Invoke-DbaQuery -Query $deleteAppSql -SqlInstance "." -Database "AxDb"

    Import-D365AadApplication `
        -Name $appName `
        -UserId $adminUser `
        -ClientId $clientId   
    
    # Set default Odata configuration
    $odataConfigName = "D365EntityRefresh"

    Add-D365ODataConfig `
        -Name $odataConfigName `
        -Tenant $tenantID `
        -Url $D365Url `
        -ClientId $clientId `
        -ClientSecret $secretKey `
        -Force

    Set-D365ActiveODataConfig -Name $odataConfigName

    # Initiaze Dmf
    $token = Get-D365ODataToken    

    Write-Host "Refresh entity list"
    Invoke-D365DmfInit -Verbose -Token $token -EnableException $true
}

#endregion Refresh data entities

#Region SO maintenance
& "$PSScriptRoot\Update-DevMachine.ps1"
#endregion SO maintenance

Set-MpPreference -DisableRealtimeMonitoring $false

Stop-Transcript
exit