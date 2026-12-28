# Stop-D365Service.ps1

Stops and disables the D365 services, and stops IIS.

## Description

1. Runs [Disable-D365Service.ps1](Disable-D365Service.md), which also sets the services to Disabled.
2. Ends leftover `Batch` and `xppcAgent` processes.
3. Runs `iisreset /stop`.

## Examples

```powershell
.\Stop-D365Service.ps1
```

Stops everything.

## Notes

Run it elevated in Windows PowerShell 5.1 (see [Running the scripts](README.md#running-the-scripts)).
