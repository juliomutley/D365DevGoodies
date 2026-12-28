# Set-D365WebConfig.ps1

Points the local AOS at another database by editing web.config.

## Description

Updates the `DataAccess.*` database, server and login settings in `K:\AosService\WebRoot\web.config` (hardcoded). The original is copied to `web___DEV___.config` beside it, unless that file already exists; copy it back to undo the change.

`-DBServerDBName` is split on the backslash, so a named SQL Server instance (`server\instance`) is not supported.

## Parameters

### -DBServerDBName

`string`, required

Server and database, as "server\\database".

### -UserName

`string`, required

SQL login.

### -Password

`string`, required

Password of that login.

## Examples

```powershell
.\Set-D365WebConfig.ps1 -DBServerDBName "myserver\AxDb" -UserName "axdbadmin" -Password $password
```

Connects the local AOS to AxDb on myserver.
