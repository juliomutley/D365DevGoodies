# Restore-AxDbBackup.ps1

Restores a SQL Server backup as `AxDB_Newest`, next to the live `AxDb`.

## Description

1. Checks that the target name is free. `AxDb`, `AxDb_old` and the system databases are always refused, even with `-Force`.
2. Reads the file sizes from the backup and compares them with the free disk space. A restored database takes the size it had when it was backed up, which can be several times the size of the `.bak` file.
3. Restores the database and checks that it is online.

`AxDb` and the D365 services are not touched, so you can keep working. To make the restored database live, run [Rename-AxDbNewest.ps1](Rename-AxDbNewest.md). For a `.bacpac` file, use [Import-AxDbBacpac.ps1](Import-AxDbBacpac.md).

## Parameters

### -Path

`string`, required

The `.bak` file. SQL Server reads it, not PowerShell, so the SQL Server service account needs access to it.

### -DatabaseName

`string`, optional, default `'AxDB_Newest'`

Name of the restored database.

### -DataDirectory

`string`, optional

Folder for the data files. Defaults to the default data folder of the SQL Server instance.

### -LogDirectory

`string`, optional

Folder for the log files. Defaults to the default log folder of the SQL Server instance.

### -Force

`switch`, optional

Overwrites the database if it already exists. Its current contents are lost.

### -ScriptOnly

`switch`, optional

Returns the T-SQL instead of restoring. Too little disk space is then a warning, not an error.

## Examples

```powershell
.\Restore-AxDbBackup.ps1 -Path "J:\MSSQL_BACKUP\Preprod.bak"
```

Restores the backup as `AxDB_Newest`.

```powershell
.\Restore-AxDbBackup.ps1 -Path "J:\MSSQL_BACKUP\Preprod.bak" -WhatIf
```

Runs the checks, including the disk space, without restoring anything.

```powershell
.\Restore-AxDbBackup.ps1 -Path "J:\MSSQL_BACKUP\Preprod.bak" -ScriptOnly
```

Returns the T-SQL without restoring anything.

## Notes

Requires dbatools.
