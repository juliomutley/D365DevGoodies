# Enable-DbaDisabledIndex.ps1

Re-enables disabled indexes in one database on the local SQL Server.

## Description

SQL Server has no ALTER INDEX ... ENABLE - REBUILD is the only enabler.
Discovery is Find-DbaDbDisabledIndex; the rebuild is one ALTER INDEX ALL per
affected table, which handles clustered-before-nonclustered ordering for us.

Note: -Database on Find-DbaDbDisabledIndex is an exact match despite what its
help says - no wildcards.

Tradeoff: ALTER INDEX ALL rebuilds every index on the table, not just the
disabled ones. Fine on a dev box, wasteful on a large production table.

Connects with Windows integrated auth (dbatools' default when no
-SqlCredential is passed).

## Parameters

### -Database

`string`, required

Database to fix. Exact name, no wildcards.

### -SqlInstance

`string`, optional, default `'localhost'`

SQL Server instance to connect to.

## Examples

```powershell
.\Enable-DbaDisabledIndex.ps1 -Database AXDB -WhatIf
```
