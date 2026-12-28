# Move-DbFile.ps1

Moves the data and log files of a database to other drives.

## Description

Creates `G:\MSSQL_DATA` and `H:\MSSQL_LOGS` if needed, truncates the free space of the log, and moves the files with `Move-DbaDbFile`. The database is offline during the move. To use other drives, change `$dataDrive` and `$LogDrive` in the script.

## Parameters

### -dbName

`string`, optional, default `'AxDb'`

Database to move. Default: 'AxDb'.

## Examples

```powershell
.\Move-DbFile.ps1
```

Moves the files of AxDb.

## Notes

Run it elevated. Requires dbatools.
