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
        Requires the ReportingServicesTools module.

    .LINK
        https://github.com/juliomutley/D365DevGoodies/blob/main/docs/Remove-D365SSRSReport.md
#>

param (
    [Parameter(Mandatory = $true)]
    [ValidatePattern('\S')]
    [string]$reportName
)

function Remove-SSRSReport {
    [CmdletBinding()]
    param (
        [string]$reportName,
        [bool]$ServicePSModule = $false
    )

    # Ensure the ReportingServicesTools module is installed and imported
    if ($ServicePSModule) {
        $Module2Service = $("ReportingServicesTools")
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
    }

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

# Example usage:
Remove-SSRSReport -reportName $reportName