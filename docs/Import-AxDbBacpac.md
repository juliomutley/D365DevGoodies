# Import-AxDbBacpac.ps1

Imports a BACPAC file as `AxDB_Newest`, next to the live `AxDb`.

## Description

1. Checks that the target name is free. `AxDb`, `AxDb_old` and the system databases are always refused, even with `-Force`.
2. Compares the uncompressed size of the table data in the file with the free space on the default data drive. That is only a minimum, since indexes come on top, so it warns when there is less than 1.5 times that size.
3. Downloads the latest SqlPackage.exe with d365fo.tools. If that fails, it uses the version already installed.
4. Stops the D365 services with [Disable-D365Service.ps1](Disable-D365Service.md).
5. Sets the instance MAXDOP to 0 and raises SQL Server max memory to 40% of RAM, unless it is already higher.
6. With `-Force`, drops the existing database.
7. Imports the file, writing diagnostics to `<file>.importlog` beside it.
8. Puts max memory and MAXDOP back to their original values, and starts the D365 services again if they were running. This also happens when the import fails.

A failed import can leave an incomplete database behind; run the script again with `-Force` to replace it.

To make the imported database live, run [Rename-AxDbNewest.ps1](Rename-AxDbNewest.md). For a `.bak` file, use [Restore-AxDbBackup.ps1](Restore-AxDbBackup.md), which is much faster.

## Parameters

### -Path

`string`, required

The `.bacpac` file.

### -DatabaseName

`string`, optional, default `'AxDB_Newest'`

Name of the new database.

### -Force

`switch`, optional

Drops the database first if it already exists. Its contents are lost, even if the import then fails.

## Examples

```powershell
.\Import-AxDbBacpac.ps1 -Path "J:\temp\PreProd.bacpac" -WhatIf
```

Runs the checks without importing anything.

```powershell
.\Import-AxDbBacpac.ps1 -Path "J:\temp\PreProd.bacpac"
```

Imports the file as `AxDB_Newest`.

## Notes

- Run it elevated in Windows PowerShell 5.1; see [Running the scripts](README.md#running-the-scripts).
- Requires d365fo.tools and dbatools.

## Links

- [SqlPackage.exe](https://learn.microsoft.com/sql/tools/sqlpackage/sqlpackage)
- [dbatools](https://dbatools.io/)
