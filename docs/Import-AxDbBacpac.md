# Import-AxDbBacpac.ps1

Imports a BACPAC file into `AxDB_Newest` on the local SQL Server.

## Description

The script takes no parameters. The file is hardcoded as `$bacpacFile` (`D:\BacPac\PreProd.bacpac`) at the top of the script; edit it there. It stops if the file does not exist.

1. Stops the D365 services with `Disable-D365Service.ps1`. They are not started again; run `Start-D365Service.ps1` afterwards.
2. Installs the latest SqlPackage.exe with d365fo.tools.
3. Sets the instance MAXDOP to 0 and SQL Server max memory to 40% of RAM.
4. Imports the file with SqlPackage.exe, writing diagnostics to `<bacpacFile>.importlog`.
5. Sets MAXDOP to 1 and max memory to 15% of RAM (fixed values, not the original ones).

Run it from the repository folder: it calls `Disable-D365Service.ps1` by relative path. It waits for a keypress at the end.

## Examples

```powershell
.\Import-AxDbBacpac.ps1
```

## Notes

- Runs in Windows PowerShell 5.1 only; see [Running the scripts](README.md#running-the-scripts).
- Requires d365fo.tools and dbatools.

## Links

- [SqlPackage.exe](https://learn.microsoft.com/sql/tools/sqlpackage/sqlpackage)
- [dbatools](https://dbatools.io/)
