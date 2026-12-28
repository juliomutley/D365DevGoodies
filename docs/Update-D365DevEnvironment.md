# Update-D365DevEnvironment.ps1

Refreshes a D365 F&O development environment: undo ISV changes, get latest, compile every model in models.json, sync the database, restart services.

## Description

The full-refresh orchestrator. In its default form it:

  1. Updates the dbatools / d365fo.tools PowerShell modules.
  2. Kills Visual Studio and stops the D365 environment and IIS Express.
  3. Undoes ISV changes and gets latest from TFVC for every configured model.
  4. Generates labels and compiles each model, with cross-reference generation and a
     best-practice check, via Invoke-D365ModelCompile.ps1.
  5. Starts the D365 services back up.
  6. Runs a full database synchronisation via Sync-D365Database.ps1, which raises SQL Server max memory
     to 70% of RAM and MAXDOP to 0 for the duration and puts them back afterwards.
  7. Opens the environment on the Feature Management page.

Model lists come from models.json via Get-ModelConfig.ps1 -- never hardcode them here.
Windows Defender real-time monitoring is disabled for the run, since on-access scanning slows
compilation considerably. Note that Sync-D365Database.ps1 re-enables it in its own finally block, so the
tail of a full run (opening the browser) proceeds with monitoring on -- harmless, as
compilation is long finished by then.

## Parameters

### -NoSync

`switch`, optional

Skips the entire TFVC section (both the undo of ISV changes and the get-latest) and the
database synchronisation, leaving a clean-and-compile of the configured models. Services are
still stopped and restarted, so the result is a usable environment.

Defaults off because the normal use of this script is the full refresh; -NoSync is the cheap
path for recompiling a local change you have not checked in, and it supersedes the old
UpdateDevNoSync.ps1. Note that ModelsToUndoChanges is unused in this mode.

### -ResetUserData

`switch`, optional

Truncates the disposable user-data tables in the local AxDb before compiling, via
Reset-D365UserData.ps1, clearing stale personalisation and last-value data that can survive a
metadata change.

Defaults off because 'truncate table' is unrecoverable; ask for it when a form starts
rendering oddly after a build.

## Examples

```powershell
.\Update-D365DevEnvironment.ps1
```

Full refresh: TF undo, get latest, compile all, sync the database.

```powershell
.\Update-D365DevEnvironment.ps1 -NoSync
```

Compile the configured models only -- no source control, no database sync.

```powershell
.\Update-D365DevEnvironment.ps1 -NoSync -ResetUserData
```

Same, but purge saved form setups and personalisations first.

## Notes

- Runs in Windows PowerShell 5.1 only; see [Running the scripts](README.md#running-the-scripts).

Requires: d365fo.tools, dbatools, VSSetup (installed on demand); 'code' on PATH for the
compiler error log, and TF.exe from a VS2022 installation unless -NoSync is used.

Must run elevated -- Set-MpPreference and the SQL Server instance settings both need it.

Long-running: a full compile of several models plus a database sync is measured in hours.
Compilation or label errors stop the script and wait for a keypress; the error log opens in
VS Code.

The compile and the sync are delegated to Invoke-D365ModelCompile.ps1 and Sync-D365Database.ps1 -- change
the recipe there, not here.
