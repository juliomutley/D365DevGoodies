# Prepare-D365DevelopmentDatabaseUpdate.ps1

Prepares a D365 F&O development database for an environment update.

## Description

Run against a local D365 F&O dev VM before refreshing the environment. The script:

  1. Installs/updates the dbatools and d365fo.tools modules.
  2. Verifies the shell is elevated and the caller is sysadmin on the local
     instance, aborting before anything destructive runs if either fails.
  3. Raises SQL Server max memory to 40% of RAM for the maintenance run,
     then drops it to 15% at the end so the AOS has room to work.
  4. Deploys Ola Hallengren's maintenance solution to master.
  5. Applies dev-friendly database settings: Simple recovery, AUTO_CLOSE OFF,
     AUTO_UPDATE_STATISTICS_ASYNC OFF, and CHANGE_TRACKING ON (2-day retention).
  6. Repoints batch configuration (SYSSERVERCONFIG / BATCHSERVERGROUP) at this
     machine and re-enables all users except axrunner and Guest.
  7. Purges disposable data: batch/DMF/log tables, completed batch jobs,
     \*staging and \*tmp tables, and T\<n>/DMF_\<n> leftover temp tables.
  8. Optionally shrinks data files and rebuilds fragmented indexes (-ShrinkData).
  9. Truncates the transaction log.

Destructive by design — it truncates and deletes data. Never point it at production.

## Parameters

### -DatabaseName

`string`, optional, default `'axdb'`

Database to prepare. Defaults to 'axdb'.

### -ShrinkData

`switch`, optional, default `$false`

Also shrink the data files and run IndexOptimize (offline index rebuilds).
Off by default: both are slow and I/O heavy, and shrinking re-fragments the
indexes the rebuild then has to fix. Enable it when reclaiming disk space
matters more than run time. The log shrink runs either way.

## Examples

```powershell
.\Prepare-D365DevelopmentDatabaseUpdate.ps1
```

Purge and reconfigure AxDb, skipping the shrink/rebuild pass.

```powershell
.\Prepare-D365DevelopmentDatabaseUpdate.ps1 -DatabaseName 'AxDB_Newest' -ShrinkData
```

Full pass including data file shrink and index rebuild.

## Notes

- Runs in Windows PowerShell 5.1 only; see [Running the scripts](README.md#running-the-scripts).

Requires local admin (installs modules to AllUsers) and sysadmin on the local
SQL Server instance; both are checked up front and the script throws rather
than running partially. Populate $LargeTables to also age out rows older than
two months from custom high-volume tables.
