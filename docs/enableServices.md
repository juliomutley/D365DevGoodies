# enableServices.ps1

Enables and starts the D365 services, SSRS and the AOS app pool.

## Description

Sets `DynamicsAxBatch`, the DMF SSIS helper service, `MR2012ProcessService` and `W3SVC` and `SQLServerReportingServices` to Automatic, then starts them with `Start-D365Environment` and `Start-Service`, and starts the AOSService app pool (see [D365WebHost.ps1](D365WebHost.md)).

This is the single list of services to start: the other scripts call this one, so add a service here only. `dailyRunAll.ps1` is the exception; it uses the copy in the `d365-resources` repo.

## Examples

```powershell
.\enableServices.ps1
```

Enables and starts the services.

## Notes

Run it elevated in Windows PowerShell 5.1 (see [Running the scripts](README.md#running-the-scripts)). Requires d365fo.tools.
