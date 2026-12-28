<#
    .SYNOPSIS
        Deletes D365 reports from the local SSRS server.

    .DESCRIPTION
        A name with a wildcard lists the matching reports and asks before deleting them.
        A single report is deleted without asking.

    .PARAMETER reportName
        Report name as shown under /Dynamics, for example MyReport.Report. Accepts * and ?.

    .EXAMPLE
        PS C:\> .\Remove-D365SSRSReport.ps1 -reportName "MyReport.Report"

        Deletes /Dynamics/MyReport.Report.

    .EXAMPLE
        PS C:\> .\Remove-D365SSRSReport.ps1 -reportName "MyReport.*"

        Lists every design of MyReport and, after confirmation, deletes them.

    .NOTES
        Run it in Windows PowerShell 5.1. Installs the ReportingServicesTools module if it is missing.

    .LINK
        https://github.com/juliomutley/D365DevGoodies/blob/main/docs/Remove-D365SSRSReport.md
#>

#Requires -PSEdition Desktop

param (
    [Parameter(Mandatory = $true)]
    [ValidatePattern('\S')]
    [string]$reportName
)

# Installs ReportingServicesTools without prompting if it is missing, then loads it. Not a
# "#Requires -Modules" line: that is checked before the script starts, so it could never install anything.
function Import-ReportingServicesTools {
    $ErrorActionPreference = 'Stop'
    $ProgressPreference = 'SilentlyContinue'
    $moduleName = 'ReportingServicesTools'

    if (-not (Get-Module -ListAvailable -Name $moduleName)) {
        [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12

        # AllUsers needs elevation
        $principal = [Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
        $isAdmin = $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
        $scope = if ($isAdmin) { 'AllUsers' } else { 'CurrentUser' }

        # Without the NuGet provider, Install-Module stops to ask for it
        if (-not (Get-PackageProvider -ListAvailable -Name NuGet -ErrorAction Ignore)) {
            Install-PackageProvider -Name NuGet -MinimumVersion 2.8.5.201 -Scope $scope -Force | Out-Null
        }

        # -Force also skips the untrusted-repository question
        Install-Module -Name $moduleName -Scope $scope -SkipPublisherCheck -Force
    }

    Import-Module $moduleName
}

function Remove-SSRSReport {
    [CmdletBinding()]
    param (
        [string]$reportName
    )

    # Define the SSRS server URL
    $ssrsServerUrl = "http://localhost/reportserver/"

    # Remove-RsCatalogItem takes literal paths, so a wildcard is matched here against the deployed reports
    if ($reportName -match '[*?]') {
        $reports = @(Get-RsFolderContent -RsFolder '/Dynamics' -ErrorAction Stop |
            Where-Object { $_.TypeName -eq 'Report' -and $_.Name -like $reportName } |
            Sort-Object Name)

        if ($reports.Count -eq 0) {
            Write-Host "No report in /Dynamics matches '$reportName'."
            return
        }

        Write-Host "Reports matching '$reportName':"
        $reports | ForEach-Object { Write-Host "  $($_.Path)" }

        # Delete only inside this branch: if the prompt fails (an unattended session), nothing is deleted
        if ($PSCmdlet.ShouldContinue("Delete these $($reports.Count) report(s) from SSRS?", 'Delete reports')) {
            $reports | ForEach-Object { Remove-RsCatalogItem -Path $_.Path -Confirm:$false }
        }
        return
    }

    # Define the report path
    $reportPath = "/Dynamics/$reportName"

    # Delete the report
    Remove-RsCatalogItem -Path $reportPath -Confirm:$false
}

Import-ReportingServicesTools
Remove-SSRSReport -reportName $reportName