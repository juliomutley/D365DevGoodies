# RestartServices.ps1

Restarts SQL Server, IIS and the D365 services.

## Description

1. Stops the web hosts and D365 services with [disableServices.ps1](disableServices.md).
2. Ends any leftover `Batch` process.
3. Restarts SQL Server (`MSSQLSERVER`).
4. Starts everything again with [enableServices.ps1](enableServices.md).
5. Runs `iisreset`.

## Examples

```powershell
.\RestartServices.ps1
```

Restarts everything.

## Notes

Run it elevated in Windows PowerShell 5.1 (see [Running the scripts](README.md#running-the-scripts)).
