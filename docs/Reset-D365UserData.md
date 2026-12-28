# Reset-D365UserData.ps1

Truncates the disposable user-data tables in a D365 F&O database.

## Description

Single source of truth for the "disposable user data" table list. Update-D365DevEnvironment.ps1,
Invoke-D365DailyRefresh.ps1 and Invoke-D365ModelCompile.ps1 all call this script for their -ResetUserData
switch, so a table is added once here and every caller picks it up.

The four tables hold per-user state that is derived from metadata rather than being business
data, and that can be left stale or outright invalid by a metadata change:

| Table | Holds |
| --- | --- |
| `formRunConfiguration` | Saved form setups, keyed on controls that may no longer exist |
| `SysLastValue` | Last-value / "remember my choice" data for dialogs and reports |
| `SysUserLog` | The user session log, which grows without bound on a dev box |
| `sysPersonalization` | Per-user form personalisations, the usual cause of a form that renders broken only for one user after a build |

D365 recreates all four on demand, so losing them costs a developer their saved filters and
personalisations and nothing more.

WARNING: this uses 'truncate table', which is not logged per row and cannot be rolled back or
recovered from. Point it at a development database only.

## Parameters

### -SqlInstance

`string`, optional, default `'.'`

SQL Server instance to connect to. Defaults to '.', the local default instance.

### -DatabaseName

`string`, optional, default `'AxDb'`

Database to purge. Defaults to 'AxDb', the local D365 development database.

## Examples

```powershell
.\Reset-D365UserData.ps1
```

Purges the four tables in AxDb on the local instance.

```powershell
.\Reset-D365UserData.ps1 -DatabaseName 'AxDb_Newest'
```

Same, against a restored copy that has not yet been promoted to AxDb.

## Notes

- Runs in Windows PowerShell 5.1 only; see [Running the scripts](README.md#running-the-scripts).

Requires: dbatools. The orchestrator scripts install it -Scope AllUsers, so it is normally
already present.

Needs a login with rights to truncate in the target database (ALTER on each table); sysadmin
on a local dev instance covers this.

Does not stop or start D365 services. Truncating while the AOS is running is safe for these
tables, but a user with a session open may see their personalisations vanish mid-use.
