# Enable-D365RDLSandboxing.ps1

Enables RDL sandboxing in SSRS and restarts the service.

## Description

Adds an `RDLSandboxing` element to `C:\Program Files\Microsoft SQL Server Reporting Services\SSRS\ReportServer\RSReportServer.config` (hardcoded) and restarts `SQLServerReportingServices`. No backup of the file is made.

| Setting | Value |
| --- | --- |
| `MaxExpressionLength` | 5000 |
| `MaxResourceSize` | 5000 |
| `MaxStringResultLength` | 3000 |
| `MaxArrayResultLength` | 250 |

## Examples

```powershell
.\Enable-D365RDLSandboxing.ps1
```

Adds the RDLSandboxing settings to RSReportServer.config.

## Notes

Run it elevated.
