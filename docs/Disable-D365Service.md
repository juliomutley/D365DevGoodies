# Disable-D365Service.ps1

Stops the D365 services and web hosts, and disables the services.

## Description

Stops IIS Express and the AOSService app pool (see [D365WebHost.ps1](D365WebHost.md)), then sets `DynamicsAxBatch`, the DMF SSIS helper service, `MR2012ProcessService` and `W3SVC` to Disabled and stops them.

This is the single list of services to stop: the other scripts call this one, so add a service here only.

## Examples

```powershell
.\Disable-D365Service.ps1
```

Stops and disables the services.

## Notes

Run it elevated in Windows PowerShell 5.1 (see [Running the scripts](README.md#running-the-scripts)).
