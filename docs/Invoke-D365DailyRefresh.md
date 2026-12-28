# Invoke-D365DailyRefresh.ps1

The nightly full refresh of a D365 F&O development environment: undo ISV changes, get latest, compile every model in models.json, sync the database, restart services and refresh entities.

## Description

The unattended sibling of Update-D365DevEnvironment.ps1. It:

  1. Starts a transcript in d:\\temp and disables Windows Defender real-time monitoring.
  2. Updates the dbatools / d365fo.tools / d365fo.integrations PowerShell modules.
  3. Kills Visual Studio and stops the D365 environment and IIS Express.
  4. Undoes ISV changes and gets latest from TFVC for every configured model.
  5. Generates labels and compiles each model, with cross-reference generation and a
     best-practice check, via Invoke-D365ModelCompile.ps1.
  6. Runs a full database synchronisation via Sync-D365Database.ps1, which raises SQL Server max memory
     to 70% of RAM and MAXDOP to 0 for the duration and puts them back afterwards.
  7. Enables the D365 Windows services and starts the environment.
  8. Opens the environment on the Feature Management page.
  9. Refreshes the OData/DMF entity list, if credentials were supplied.
 10. Runs Update-DevMachine.ps1.

Model lists come from models.json via Get-ModelConfig.ps1 -- never hardcode them here.

Unlike Update-D365DevEnvironment.ps1 this script never waits for a keypress: it is built to run scheduled
and unattended, so its 'pause' helper only prints a banner. It also does not call
Add-TlsCipherSuite.ps1, which can reboot the machine.

## Parameters

### -tenantId

`string`, optional

Microsoft Entra tenant id used for the OData/DMF entity refresh. The refresh is skipped
unless tenantId, clientId and secretKey are all supplied.

### -clientId

`string`, optional

Application (client) id of the Entra app used for the entity refresh. Its row in
SYSAADCLIENTTABLE is deleted and re-imported against the 'admin' user.

### -secretKey

`string`, optional

Client secret for the Entra app above.

### -ResetUserData

`switch`, optional

Truncates the disposable user-data tables in the local AxDb before compiling, via
Reset-D365UserData.ps1, clearing stale personalisation and last-value data that can survive a
metadata change.

Defaults off because 'truncate table' is unrecoverable; ask for it when a form starts
rendering oddly after a build.

## Examples

```powershell
.\Invoke-D365DailyRefresh.ps1
```

Full refresh: TF undo, get latest, compile all, sync the database. No entity refresh.

```powershell
.\Invoke-D365DailyRefresh.ps1 -ResetUserData
```

Same, but purge saved form setups and personalisations first.

```powershell
.\Invoke-D365DailyRefresh.ps1 -tenantId $tenant -clientId $client -secretKey $secret
```

Full refresh, then re-import the Entra application and refresh the DMF entity list.

## Notes

- Runs in Windows PowerShell 5.1 only; see [Running the scripts](README.md#running-the-scripts).

Requires: d365fo.tools, d365fo.integrations, dbatools, VSSetup (installed on demand); 'code'
on PATH for the compiler error log, and TF.exe from a VS2022 installation.

The last step, [Update-DevMachine.ps1](Update-DevMachine.md), restarts the computer if an update needs it.

Must run elevated -- Set-MpPreference and the SQL Server instance settings both need it.

Long-running: a full compile of several models plus a database sync is measured in hours.
Transcript at d:\\temp\\updateDevLog\<yyyyMMdd>.log.

Real-time monitoring is disabled for the run, since on-access scanning slows compilation
considerably. Note that Sync-D365Database.ps1 re-enables it in its own finally block, so everything after
the sync (entity refresh, Update-DevMachine.ps1) proceeds with monitoring on -- harmless, as
compilation is long finished by then.

The compile and the sync are delegated to Invoke-D365ModelCompile.ps1 and Sync-D365Database.ps1 -- change
the recipe there, not here.
