# Invoke-D365ReportCompile.ps1

Generates the RDL files of a Dynamics 365 Finance & Operations model's reports with `reportsc.exe` and publishes them to SQL Server Reporting Services, without opening Visual Studio.

## Description

What Visual Studio does at the start of a project build (its BuildTask calls the report generator in
process), as a script:

  1. Generates the RDL files with `reportsc.exe`, the standalone report compiler that ships in the
     packages local directory `bin` folder. Each design of a report becomes one file,
     `<Model>\Reports\<ReportName>.<DesignName>.rdl`. Measured on 2026-11-04 with VFFCustSalesOrderStatus:
     the output is identical to Visual Studio's, apart from one random `rd:DataSourceID` GUID.
  2. Publishes the RDL files that were just written with `Publish-D365SsrsReport` from d365fo.tools,
     unless -SkipPublish is given.

Both steps are checked: `reportsc.exe` diagnostics are read from its XML log (errors and fatal errors print
and throw), the script confirms RDL files were written, and the SSRS deployment log is read afterwards.
`Publish-D365SsrsReport` reports its own failures by logging and returning, never by throwing, so the log
is the only place its failure shows. A failure throws, so a caller looping over several models stops on the
first bad one.

Only reports are processed: no label generation, no X++ compile, no best-practice run, no database sync.
Run `Invoke-D365ModelCompile.ps1` first when the X++ changed, because `reportsc.exe` reads the compiled
model from `<Model>\bin` (-compiledILFolder).

## Parameters

### -Model

`string`, required

Name of the D365 model (the package folder name under the packages local directory). Mandatory.

### -ReportName

`string[]`, optional, default `'*'`

Report names (AxReport object names, not design names) to generate and publish. Defaults to `*`, every
report of the model. Example: `VFFCustSalesOrderStatus` produces `VFFCustSalesOrderStatus.ByCust.rdl`.

### -SkipPublish

`switch`, optional

Generates the RDL files only. Use it to check what `reportsc.exe` produces, or when publishing is done
another way (for example Visual Studio's own deploy).

## Examples

```powershell
.\Invoke-D365ReportCompile.ps1 -Model "VFF" -ReportName "VFFCustSalesOrderStatus"
```

Generate the RDL files of one report and publish them.

```powershell
.\Invoke-D365ReportCompile.ps1 -Model "VFF" -ReportName "VFFCustSalesOrderStatus", "VFFCustSalesOpenLines_NA" -SkipPublish
```

Generate two reports, publish nothing.

## Notes

- Runs in Windows PowerShell 5.1 only; see [Running the scripts](README.md#running-the-scripts).
- Fixed for the one-box dev machine: packages in `K:\AosService\PackagesLocalDirectory`, SSRS at `127.0.0.1`.
- Run elevated in practice: the packages local directory is not user-writable.
- `reportsc.exe` rewrites the RDL files of the reports it is given and nothing else. Logs are written to
  the model root: `Dynamics.AX.<Model>.reportsc.log` and `.reportsc.xml`. The deployment log is
  `C:\temp\d365fo.tools\AxReportDeployment.log`.
