# Switch-AxDb.ps1

Promotes a restored database to AxDb on a D365 F&O dev box.

## Description

Makes a restored copy (by default `AxDB_Newest`) the live `AxDb`, keeping the current one as `AxDb_old`.

1. Checks the names and the state of the databases, then says what it will do and asks for confirmation. Nothing is changed until you answer.
2. Brings `AxDb_old` online if it is offline: SQL Server leaves the files on disk when it drops an offline database.
3. Stops the D365 services ([Disable-D365Service.ps1](Disable-D365Service.md)), IIS, IIS Express and the leftover Batch processes.
4. Restarts SQL Server, which drops every connection to `AxDb`, the usual reason a rename fails. Then waits for the databases to come back online.
5. Drops `AxDb_old`, renames `AxDb` to `AxDb_old`, and renames the source to `AxDb`. Each rename is verified before the next step runs, and a database that the rename left offline is brought back online.
6. Starts the D365 services and IIS.

**Destructive:** it permanently drops the previous `AxDb_old`. Dev boxes only.

`AxDb`, `AxDb_old` and the system databases are refused as the source. If a step fails after the services are stopped, they stay stopped; check the databases in SSMS first, then run [Enable-D365Service.ps1](Enable-D365Service.md) and `iisreset /start`.

### Going back

`-Rollback` swaps `AxDb` and `AxDb_old` without dropping anything, so running it again undoes it. It uses the temporary name `AxDb_swap`; if a rollback is interrupted, that is where the database that was live can be found.

## Parameters

### -AxDBNewest

`string`, optional, default `"AxDB_Newest"`

Database to promote to AxDb. The default is the name that [Restore-AxDbBackup.ps1](Restore-AxDbBackup.md) and [Import-AxDbBacpac.ps1](Import-AxDbBacpac.md) use.

### -Rollback

`switch`

Swaps `AxDb` and `AxDb_old`. Cannot be combined with `-AxDBNewest`.

## Examples

```powershell
.\Switch-AxDb.ps1 -WhatIf
```

Shows what would be promoted and dropped, without changing anything.

```powershell
.\Switch-AxDb.ps1
```

Promotes `AxDB_Newest` to `AxDb`.

```powershell
.\Switch-AxDb.ps1 -AxDBNewest 'AxDb_Restored_20260728'
```

Promotes another restored copy.

```powershell
.\Switch-AxDb.ps1 -Rollback
```

Goes back to the previous `AxDb`.

## Notes

Run it elevated in Windows PowerShell 5.1 (see [Running the scripts](README.md#running-the-scripts)). Requires dbatools. `-Confirm:$false` skips the question.
