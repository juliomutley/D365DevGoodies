# Restore-AxDbNewest.ps1

Generates the T-SQL that restores a backup as AxDB_Newest.

## Description

Set these variables at the top of the script:

| Variable | Meaning |
| --- | --- |
| `$backupFile` | The `.bak` file to restore |
| `$dataDrive` | Drive for the data files (`<drive>\MSSQL_DATA`) |
| `$logDrive` | Drive for the log files (`<drive>\MSSQL_LOGS`) |
| `$databaseName` | Name of the restored database, `AxDB_Newest` by default |

Once restored, [Rename-AxDbNewest.ps1](Rename-AxDbNewest.md) promotes a database to `AxDb`.

## Examples

```powershell
.\Restore-AxDbNewest.ps1
```

Prints the restore script.

## Notes

Requires dbatools.
