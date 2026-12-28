<#
    .SYNOPSIS
        Builds a model's SSRS reports and publishes them, without Visual Studio.

    .DESCRIPTION
        Throws on failure. Compile the model first if its X++ changed.

    .PARAMETER Model
        Package folder name.

    .PARAMETER ReportName
        AxReport names, not design names. Default: every report of the model.

    .PARAMETER SkipPublish
        Generates the RDL files only.

    .EXAMPLE
        PS C:\> .\Invoke-D365ReportCompile.ps1 -Model "VFF" -ReportName "VFFCustSalesOrderStatus"

        Builds and publishes one report.

    .NOTES
        Run elevated in Windows PowerShell 5.1.

    .LINK
        https://github.com/juliomutley/D365DevGoodies/blob/main/docs/Invoke-D365ReportCompile.md
#>

#Requires -PSEdition Desktop

param(
    [Parameter(Mandatory = $true)]
    [string] $Model,

    [Parameter(Mandatory = $false)]
    [string[]] $ReportName = '*',

    [Parameter(Mandatory = $false)]
    [switch] $SkipPublish
)

#region variables
$ActionFGColor = "White"
$ActionBGColor = "DarkGreen"
$ErrorFGColor = "White"
$ErrorBGColor = "Red"
$FinishedFGColor = "Green"
$ExecutionStartTime = $(Get-Date)

# One-box development machine: the packages and SSRS are always local
$PackagesLocalDirectory = 'K:\AosService\PackagesLocalDirectory'
$ReportServerIp = '127.0.0.1'

$ReportCompilerPath = Join-Path $PackagesLocalDirectory 'bin\reportsc.exe'
$ModelRoot = Join-Path $PackagesLocalDirectory $Model
$ReportsFolder = Join-Path $ModelRoot 'Reports'
$CompilerLogFile = Join-Path $ModelRoot "Dynamics.AX.$Model.reportsc.log"
$CompilerXmlLogFile = Join-Path $ModelRoot "Dynamics.AX.$Model.reportsc.xml"
$DeploymentLogFile = 'C:\temp\d365fo.tools\AxReportDeployment.log'
#endregion variables

#region Functions
function Write-ElapsedTime($TaskStartTime) {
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
if ($ModelToServe) {
    $IsReportCompilerFound = Test-Path -Path $ReportCompilerPath -PathType Leaf

    if ($IsReportCompilerFound) {
        $IsPublishPossible = $SkipPublish -or ($PSVersionTable.PSEdition -eq 'Desktop')

        if ($IsPublishPossible) {
            Write-Host ""
            Write-Host "*** Generating RDL files for model $Model... ***" -ForegroundColor $ActionFGColor -BackgroundColor $ActionBGColor
            Write-Host ""

            $TaskStartTime = $(Get-Date)

            # Stale logs from an earlier run would be mistaken for this run's diagnostics
            Remove-Item -Path $CompilerLogFile, $CompilerXmlLogFile -ErrorAction Ignore

            # The report compiler reads the compiled model from the model's bin folder
            $CompilerArguments = @(
                "-metadata=$PackagesLocalDirectory",
                "-modelmodule=$Model",
                "-name=$($ReportName -join ',')",
                "-output=$ReportsFolder",
                "-LabelsPath=$PackagesLocalDirectory",
                "-compiledILFolder=$(Join-Path $ModelRoot 'bin')",
                "-log=$CompilerLogFile",
                "-xmllog=$CompilerXmlLogFile"
            )

            & $ReportCompilerPath @CompilerArguments | Out-Host
            $CompilerExitCode = $LASTEXITCODE

            # Errors and fatal errors in the XML log mean report generation failed; show them and throw
            $CompilerErrors = @()
            if (Test-Path -Path $CompilerXmlLogFile -PathType Leaf) {
                $CompilerErrors = @(([xml](Get-Content -Path $CompilerXmlLogFile -Raw)).Diagnostics.Items.Diagnostic |
                    Where-Object { $_.Severity -in 'Error', 'Fatal' })
            }

            $GeneratedRdlFiles = @(Get-ChildItem -Path $ReportsFolder -Filter '*.rdl' -ErrorAction Ignore |
                Where-Object { $_.LastWriteTime -ge $TaskStartTime })

            $IsGenerationSuccessful = ($CompilerExitCode -eq 0) -and ($CompilerErrors.Count -eq 0) -and ($GeneratedRdlFiles.Count -gt 0)

            if ($IsGenerationSuccessful) {
                Write-Host "Generated $($GeneratedRdlFiles.Count) RDL file(s) in ${ReportsFolder}:"
                $GeneratedRdlFiles | ForEach-Object { Write-Host "  $($_.Name)" }
                Write-Finished $TaskStartTime
            }
            else {
                Write-Host ""
                Write-Host "*** Report generation error on model $Model... ***" -ForegroundColor $ErrorFGColor -BackgroundColor $ErrorBGColor
                Write-Host ""
                $CompilerErrors | ForEach-Object { Write-Host "$($_.Severity): $($_.Path) $($_.Message)" }
                [system.media.systemsounds]::Hand.play()
                throw "Report generation error on model $Model (exit code $CompilerExitCode, $($CompilerErrors.Count) error(s), $($GeneratedRdlFiles.Count) RDL file(s) written), see $CompilerLogFile"
            }

            if (-not $SkipPublish) {
                Write-Host ""
                Write-Host "*** Publishing reports of model $Model to SSRS... ***" -ForegroundColor $ActionFGColor -BackgroundColor $ActionBGColor
                Write-Host ""

                $TaskStartTime = $(Get-Date)

                # Publish-D365SsrsReport takes <ReportName>.<DesignName>, the RDL file name without its extension
                $DeployedReportNames = @($GeneratedRdlFiles | ForEach-Object { $_.BaseName })

                $DeploymentLogLinesBefore = 0
                if (Test-Path -Path $DeploymentLogFile -PathType Leaf) {
                    $DeploymentLogLinesBefore = @(Get-Content -Path $DeploymentLogFile).Count
                }

                Publish-D365SsrsReport -Module $Model -ReportName $DeployedReportNames `
                    -PackageDirectory $PackagesLocalDirectory -ToolsBasePath $PackagesLocalDirectory `
                    -ReportServerIp $ReportServerIp `
                    -LogFile $DeploymentLogFile

                # The cmdlet logs its failures and returns without throwing, so read what it wrote this run
                $DeploymentLogLines = @()
                if (Test-Path -Path $DeploymentLogFile -PathType Leaf) {
                    $DeploymentLogLines = @(Get-Content -Path $DeploymentLogFile | Select-Object -Skip $DeploymentLogLinesBefore)
                }

                # Failures seen in the log (2026-11-04, SSRS rejecting an RDL value): a "Publish-AXReport :" error line,
                # a SoapException, "Something went wrong", and a result-table row whose status is Error
                $DeploymentFailures = @($DeploymentLogLines | Where-Object { $_ -match '(?i)(\b(exception|failed|failure)\b|Publish-AXReport\s*:|went wrong|\sError\s*$)' })

                if ($DeploymentFailures.Count -eq 0) {
                    Write-Host "Published $($DeployedReportNames.Count) report design(s); deployment log: $DeploymentLogFile"
                    Write-Finished $TaskStartTime
                }
                else {
                    Write-Host ""
                    Write-Host "*** SSRS deployment error on model $Model... ***" -ForegroundColor $ErrorFGColor -BackgroundColor $ErrorBGColor
                    Write-Host ""
                    $DeploymentFailures | ForEach-Object { Write-Host $_ }
                    [system.media.systemsounds]::Hand.play()
                    throw "SSRS deployment error on model $Model, see $DeploymentLogFile"
                }
            }

            Write-ElapsedTime $ExecutionStartTime
        }
        else {
            throw "Publishing needs Windows PowerShell 5.1 (d365fo.tools loads .NET Framework assemblies); this is $($PSVersionTable.PSEdition). Use powershell.exe, or pass -SkipPublish."
        }
    }
    else {
        throw "Report compiler not found: $ReportCompilerPath"
    }
}
else {
    throw "Model $Model not found in $PackagesLocalDirectory"
}
