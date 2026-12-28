# Rename-AxDbNewest.ps1

Promotes a restored database to AxDb on a D365 F&O dev box.

## Description

Makes a restored copy (by default 'AxDbNewest') the live 'AxDb', keeping the
previous AxDb as 'AxDb_old' for a manual rollback.

Sequence:
  1. Checks the shell is elevated and that the source database exists. A
     misspelled name stops here, with the real database names listed, while the
     environment is still untouched.
  2. Stops the D365 services (Disable-D365Service.ps1), IIS, IIS Express and
     the leftover Batch processes.
  3. Stops and starts SQL Server. Bouncing the engine drops every pending
     connection to AxDb, which is the usual reason a rename fails.
  4. Drops the old AxDb_old, renames AxDb to AxDb_old, renames the source to
     AxDb. Each rename is verified before the next step runs.
  5. Starts the D365 services and IIS.

Destructive: it permanently drops the previous AxDb_old. Dev boxes only.

## Parameters

### -AxDBNewest

`string`, optional, default `"AxDbNewest"`

Database to promote to AxDb. Defaults to 'AxDbNewest'.

## Examples

```powershell
.\Rename-AxDbNewest.ps1
```

```powershell
.\Rename-AxDbNewest.ps1 -AxDBNewest 'AxDb_Restored_20260728'
```

## Notes

Requires dbatools and an elevated session (it stops and starts services).
Rollback is manual: stop the services, drop AxDb, then rename AxDb_old back
with 'Rename-DbaDatabase -Move'.
