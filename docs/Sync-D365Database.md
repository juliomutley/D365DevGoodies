# Sync-D365Database.ps1

Runs a full D365 F&O database synchronisation with SQL Server and Defender tuned for the job.

## Description

Wraps 'Invoke-D365DbSync' with the environment tweaks that make a sync run at a
reasonable speed on a development box, then puts everything back afterwards.

Sequence:
  1. Tell dbatools to trust the local SQL certificate (avoids connection errors).
  2. Raise SQL Server max memory to 70% of physical RAM and set MAXDOP to 0
     (unlimited parallelism) so the sync can use the whole machine.
  3. Turn off Windows Defender real-time monitoring, which otherwise scans every
     file the sync touches and slows it down considerably.
  4. Run the database synchronisation with detailed verbosity, logging to a freshly
     emptied log directory.
  5. Restore the machine for normal development use: Defender back on, and SQL Server
     max memory and the database's MAXDOP back to the values they had before step 2.
  6. Print the total elapsed time.

The original max memory and MAXDOP are read before anything changes; if either cannot
be read, the script stops without touching SQL Server or Defender.

Steps 3-5 run inside a try/finally, so the restore happens even if the sync throws
or the script is cancelled — the box is never left with Defender off and SQL Server
holding 70% of RAM.

## Parameters

### -DbName

`string`, optional, default `'AxDb'`

Database the MAXDOP settings are applied to. Defaults to 'AxDb'.
Note: this only scopes the MAXDOP calls — 'Invoke-D365DbSync' always syncs the
database configured for the local D365 environment, not this parameter.

### -LogPath

`string`, optional

Directory the sync logs are written to. Defaults to 'syncLog' under the packages
local directory of the local D365 environment.

The directory is deleted before the sync runs, so each run's logs stand alone —
do not point this at anything you want to keep.

## Examples

```powershell
.\Sync-D365Database.ps1
```

Syncs the local D365 environment, tuning MAXDOP on 'AxDb' and logging to
\<PackagesLocalDirectory>\\syncLog.

```powershell
.\Sync-D365Database.ps1 -DbName 'AxDb_Newest'
```

Same, but applies the MAXDOP changes to 'AxDb_Newest'.

```powershell
.\Sync-D365Database.ps1 -LogPath 'D:\temp\syncLog'
```

Same, but writes the sync logs to D:\\temp\\syncLog.

## Notes

- Runs in Windows PowerShell 5.1 only; see [Running the scripts](README.md#running-the-scripts).

Requires: d365fo.tools, dbatools.
Must be run elevated — it changes SQL Server instance settings and Defender
preferences.
