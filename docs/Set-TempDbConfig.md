# Set-TempDbConfig.ps1

Sizes TempDB from the size of AxDb and the number of cores.

## Description

| Setting | Value |
| --- | --- |
| Data files | One per core |
| Total data size | 20% of the used space reported for `axdb` |
| Log size | Twice the size of one data file |
| Growth | Disabled |

With growth disabled, TempDB cannot expand beyond these sizes.

## Examples

```powershell
.\Set-TempDbConfig.ps1
```

Configures TempDB on the local instance.

## Notes

Requires dbatools. Restart SQL Server afterwards.
