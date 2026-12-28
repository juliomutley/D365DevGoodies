<#
    .SYNOPSIS
        Cleans, generates labels for, compiles and best-practice-checks a single D365 F&O model.

    .DESCRIPTION
        Throws on a label or X++ compilation error, so wrap calls in try/catch when looping over models.
        Does not touch TFVC, sync the database or stop/start the D365 services.

    .PARAMETER Model
        Package folder name. Tab-completes the non-Microsoft packages; any other name can be typed.

    .PARAMETER ResetUserData
        Truncates the user-data tables first (see Reset-D365UserData.ps1). Unrecoverable. Default: off.

    .PARAMETER DisableDefender
        Pauses Defender real-time monitoring during the build, if it was on. Default: on.

    .PARAMETER ShowElapsedTime
        Prints elapsed times. Default: on.

    .PARAMETER SkipBestPractice
        Skips the best-practice check. Default: off.

    .PARAMETER RestartWebHost
        Stops IIS Express and the AOS app pool so they don't lock files, then restarts the app pool.
        Default: on.

    .EXAMPLE
        PS C:\> .\Invoke-D365ModelCompile.ps1 -Model "VFF"

        Cleans, compiles and best-practice-checks the "VFF" model.

    .EXAMPLE
        PS C:\> .\Invoke-D365ModelCompile.ps1 -Model "VFF" -SkipBestPractice -RestartWebHost:$false

        Compiles only, and leaves IIS Express and the AOS app pool alone.

    .NOTES
        Run elevated in Windows PowerShell 5.1 (not pwsh). Requires d365fo.tools, and dbatools for
        -ResetUserData.

    .LINK
        https://github.com/juliomutley/D365DevGoodies/blob/main/docs/Invoke-D365ModelCompile.md
#>

#Requires -PSEdition Desktop

param(
    [Parameter(Mandatory = $true)]
    [ArgumentCompleter({ param($c, $p, $w, $a, $f) & "$PSScriptRoot\Get-ModelNameCompletion.ps1" -WordToComplete $w })]
    [string] $Model,

    [Parameter(Mandatory = $false)]
    [switch] $ResetUserData,

    [Parameter(Mandatory = $false)]
    [switch] $DisableDefender = $true,

    [Parameter(Mandatory = $false)]
    [switch] $ShowElapsedTime = $true,

    [Parameter(Mandatory = $false)]
    [switch] $SkipBestPractice,

    [Parameter(Mandatory = $false)]
    [switch] $RestartWebHost = $true
)

#region variables
$ActionFGColor = "White"
$ActionBGColor = "DarkGreen"
$ErrorFGColor = "White"
$ErrorBGColor = "Red"
$FinishedFGColor = "Green"
$ExecutionStartTime = $(Get-Date)

$D365Environment = Get-D365EnvironmentSettings
$PackagesLocalDirectory = if ($D365Environment.Common.BinDir)
    { $D365Environment.Common.BinDir } else { 'K:\AosService\PackagesLocalDirectory' }
#endregion variables

#region Functions
function Write-ElapsedTime($TaskStartTime) {
    # -ShowElapsedTime is honoured here rather than at each call site
    if (-not $ShowElapsedTime) { return }

    $ElapsedTimeFGColor = "Cyan"
    $ElapsedTime = New-TimeSpan $TaskStartTime $(Get-Date)
    Write-Host "Elapsed time:$($ElapsedTime.ToString("hh\:mm\:ss"))" -ForegroundColor $ElapsedTimeFGColor
}

function Write-Finished($StartTime) {
    Write-Host "Finished!" -ForegroundColor $FinishedFGColor
    Write-ElapsedTime $StartTime
}
#endregion Functions

$ModelToServe = Get-D365Model $Model
if (-not $ModelToServe) {
    throw "Model $Model not found in $PackagesLocalDirectory"
}

# Opt-in, and after the existence check: a mistyped model name must not cost anyone their
# personalisations. The table list lives in Reset-D365UserData.ps1.
if ($ResetUserData) {
    & "$PSScriptRoot\Reset-D365UserData.ps1"
}

# On-access scanning slows compilation considerably; the finally block below restores it, including on the
# throws taken when label or X++ compilation fails. Only monitoring that is on is switched off (and so back on):
# a caller that already turned it off for a longer run keeps it off for every model.
$DefenderWasOn = $false
if ($DisableDefender) {
    $DefenderWasOn = -not (Get-MpPreference).DisableRealtimeMonitoring
    if ($DefenderWasOn) {
        Set-MpPreference -DisableRealtimeMonitoring $true
    }
}

# IIS Express and the AOSService app pool (w3wp) keep the built assemblies and metadata loaded, which
# locks the files cleared below and leaves them serving the old build. Stop both here and start the app pool
# again in the finally block (IIS Express is left for Visual Studio to start). A host that is not running
# is left alone.
if ($RestartWebHost) {
    . "$PSScriptRoot\D365WebHost.ps1"
    Stop-D365WebHost
}

try {
    Write-Host ""
    Write-Host "*** Servicing model $Model... ***" -ForegroundColor $ActionFGColor -BackgroundColor $ActionBGColor
    Write-Host ""

    # Clear stale logs left at the model root by previous runs
    Remove-Item "$PackagesLocalDirectory\$Model\*.*" -ErrorAction Ignore

    # Remove previously built assemblies, metadata descriptors and X++ intermediate files
    Get-ChildItem "$PackagesLocalDirectory\$Model\bin" `
        -Include "Dynamics*.*", "$Model*.MD", "*.xpp" -Recurse | Remove-Item -Force -Recurse -ErrorAction Ignore

    # Remove generated X++ metadata so the compiler regenerates it from source
    Get-ChildItem "$PackagesLocalDirectory\$Model\XppMetadata" -Recurse | Remove-Item -Force -Recurse -ErrorAction Ignore

    Write-Host ""
    Write-Host "*** Building labels for model $Model... ***" -ForegroundColor $ActionFGColor -BackgroundColor $ActionBGColor
    Write-Host ""

    $TaskStartTime = $(Get-Date)

    Invoke-D365ModuleLabelGeneration -Module $Model -LogPath $PackagesLocalDirectory

    # A non-empty label error log means label compilation failed; show it and throw
    $LabelErrorLogFile = "$PackagesLocalDirectory\$Model\Dynamics.AX.$Model.labelc.err"
    if ((Test-Path -Path $LabelErrorLogFile -PathType Leaf) -and `
        ((Get-Item -Path $LabelErrorLogFile).Length -gt 0))
    {
        Write-Host ""
        Write-Host "*** Label compilation error on model $Model... ***" -ForegroundColor $ErrorFGColor -BackgroundColor $ErrorBGColor
        Write-Host ""
        Get-Content -Path $LabelErrorLogFile
        [system.media.systemsounds]::Hand.play()
        throw "Label compilation error on model $Model, see $LabelErrorLogFile"
    }

    Write-Host ""
    Write-Host "*** Building model $Model... ***" -ForegroundColor $ActionFGColor -BackgroundColor $ActionBGColor
    Write-Host ""

    Get-D365Model $Model | Invoke-D365ModuleCompile -XRefGeneration -LogPath $PackagesLocalDirectory -Verbose:$false

    Write-Finished $TaskStartTime

    # A non-empty X++ error log means compilation failed; open it in VS Code and throw
    $ErrorLogFile = "$PackagesLocalDirectory\$Model\Dynamics.AX.$Model.xppc.err.xml"
    if ((Test-Path -Path $ErrorLogFile -PathType Leaf) -and `
        ((Get-Item -Path $ErrorLogFile).Length -gt 0))
    {
        Write-Host ""
        Write-Host "*** Compilation error on model $Model... ***" -ForegroundColor $ErrorFGColor -BackgroundColor $ErrorBGColor
        Write-Host ""
        code $ErrorLogFile
        [system.media.systemsounds]::Hand.play()
        throw "Compilation error on model $Model, see $ErrorLogFile"
    }

    # Guarded rather than an early return, so the total below is reported either way
    if (-not $SkipBestPractice) {
        Write-Host ""
        Write-Host "*** Checking Best Practices for model $Model... ***" -ForegroundColor $ActionFGColor -BackgroundColor $ActionBGColor
        Write-Host ""

        $TaskStartTime = $(Get-Date)

        Invoke-D365BestPractice -Module $Model -Model $Model -PackagesRoot -Verbose:$false
        Write-Finished $TaskStartTime
    }

    Write-ElapsedTime $ExecutionStartTime
}
finally {
    # Restore on-access scanning, including on the throws above, if this script is what switched it off
    if ($DefenderWasOn) {
        Set-MpPreference -DisableRealtimeMonitoring $false
    }

    # Start the web hosts again, including after a failed build, so the developer is not left without them
    if ($RestartWebHost) {
        Start-D365WebHost
    }
}
