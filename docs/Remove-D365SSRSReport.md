# Remove-D365SSRSReport.ps1

Deletes D365 reports from the local SSRS server.

## Description

Deletes `/Dynamics/<reportName>` with `Remove-RsCatalogItem`. A single report is deleted without asking.

A name containing `*` or `?` is matched against the reports in `/Dynamics`. The matches are listed, and nothing is deleted until you confirm; in an unattended session, where nobody can answer, nothing is deleted. `*` on its own matches every report.

The name is required, because an empty one would target the `/Dynamics/` folder itself.

The `ReportingServicesTools` module is installed from the PowerShell Gallery without prompting if it is missing: for all users in an elevated session, otherwise for the current user. If it cannot be installed or loaded, the script stops before deleting anything.

## Parameters

### -reportName

`string`, required

Report name as shown under /Dynamics, for example MyReport.Report. Accepts `*` and `?`.

## Examples

```powershell
.\Remove-D365SSRSReport.ps1 -reportName "MyReport.Report"
```

Deletes /Dynamics/MyReport.Report.

```powershell
.\Remove-D365SSRSReport.ps1 -reportName "MyReport.*"
```

Lists every design of MyReport and, after confirmation, deletes them.

## Notes

Run it in Windows PowerShell 5.1 (see [Running the scripts](README.md#running-the-scripts)).
