# D365DevGoodies

PowerShell scripts that automate the care and feeding of a **Dynamics 365 Finance & Operations** developer VM: refresh the environment, pull the latest source from TFVC, compile your models, synchronise the database, and bring services back up.

## Prerequisites

- A D365 F&O one-box / cloud-hosted developer VM (Windows Server, elevated PowerShell)
- **Windows PowerShell 5.1** for the scripts that load d365fo.tools (`#Requires -PSEdition Desktop`); do not run those under `pwsh`
- PowerShell modules (the daily scripts install/update them): [`d365fo.tools`](https://github.com/d365collaborative/d365fo.tools), [`dbatools`](https://dbatools.io), `VSSetup`
- Visual Studio 2022 (used to locate `TF.exe` for TFVC operations)
- Local SQL Server (`.`) hosting `AxDb`

## Quick start

```powershell
# 1. Tell the scripts which models are yours
.\Export-ModelConfig.ps1 -WhatIf     # preview what would be discovered
.\Export-ModelConfig.ps1             # write/merge models.json
.\Get-ModelConfig.ps1                # confirm the resolved lists

# 2. Refresh the environment
.\Update-D365DevEnvironment.ps1                   # TF undo/get-latest + compile + DB sync
.\Update-D365DevEnvironment.ps1 -NoSync           # compile only (fast; good for smoke tests)
.\Invoke-D365DailyRefresh.ps1                    # the full unattended nightly refresh

# 3. Or just rebuild one model
.\Invoke-D365ModelCompile.ps1 -Model "MyModel"
```

Each script has short built-in help (`Get-Help .\Sync-D365Database.ps1`); the details are in [`docs/`](docs/README.md), which `Get-Help .\Sync-D365Database.ps1 -Online` opens.

## Configuring models

The packages to compile and to TF-undo live in **`models.json`** at the repo root. Both keys are arrays of package **folder** names under `PackagesLocalDirectory` (not the inner model names from the descriptor):

| Key | Meaning |
| --- | --- |
| `ModelsToBuild` | Compiled, and TF-get-latest'd |
| `ModelsToUndoChanges` | TF-undo'd before get-latest; may differ from `ModelsToBuild` (an ISV package can be undo-only) |

- `models.json` is **gitignored** — environment-specific names are never committed. [`models.template.json`](models.template.json) shows the shape.
- If `models.json` is missing, `Get-ModelConfig.ps1` seeds it from the template and **throws**, so a multi-hour compile never starts against placeholder names.
- `Export-ModelConfig.ps1` builds the file by scanning package descriptors for `Customization = Allow` and a non-Microsoft publisher. It merges non-destructively: existing placement is kept, new packages are added and reported, missing ones are warned about. Supports `-WhatIf` and `-Force`.
- Adding an ISV model is an edit to `models.json` only — never to the scripts.

## Orchestrators

| Script | What it does |
| --- | --- |
| [`Invoke-D365DailyRefresh.ps1`](docs/Invoke-D365DailyRefresh.md) | Full refresh: update PS modules → stop VS/IIS → purge disposable tables → TF undo → get latest → compile all → DB sync → start services → open browser. Logs a transcript to `D:\temp\`, and can refresh OData/DMF entities (`-tenantId`/`-clientId`/`-secretKey`). Built to run unattended. |
| [`Update-D365DevEnvironment.ps1`](docs/Update-D365DevEnvironment.md) | The same TF + compile + sync path without the transcript or entity refresh. `-NoSync` skips TF and the sync (clean + compile only); `-ResetUserData` truncates the user-data tables first. |
| [`Invoke-D365ModelCompile.ps1`](docs/Invoke-D365ModelCompile.md) | Single-model compile (clean → labels → X++ with XRef → best practices). Ignores `models.json`. Throws on failure. |

Switches on `Invoke-D365ModelCompile.ps1` — note the defaults:

| Switch | Default | Effect |
| --- | --- | --- |
| `-DisableDefender` | on | Pauses Defender real-time monitoring for the build and restores it only if it was on |
| `-ShowElapsedTime` | on | Prints elapsed-time lines |
| `-RestartWebHost` | on | Stops IIS Express/AOS app pool before clean-up, restarts the app pool after |
| `-ResetUserData` | off | Truncates disposable user-data tables first |
| `-SkipBestPractice` | off | Skips the best-practice check |

Compilation errors open VS Code on the `.err.xml` file and play a system sound.

## Script catalogue

Every script in the repo, grouped by purpose. **PS 5.1** = needs Windows PowerShell 5.1 (`#Requires -PSEdition Desktop`); **Admin** = needs an elevated session. Scripts marked **hardcoded** carry machine-specific values at the top (paths, drives, URLs) that you should edit before running.

### Orchestrators and build

| Script | Purpose | Notes |
| --- | --- | --- |
| [`Invoke-D365DailyRefresh.ps1`](docs/Invoke-D365DailyRefresh.md) | Full unattended refresh (see above) | `-ResetUserData`, `-tenantId/-clientId/-secretKey` |
| [`Update-D365DevEnvironment.ps1`](docs/Update-D365DevEnvironment.md) | TF undo/get-latest + compile + sync | `-NoSync`, `-ResetUserData` |
| [`Invoke-D365ModelCompile.ps1`](docs/Invoke-D365ModelCompile.md) | Compile one model: clean → labels → X++ (XRef) → best practices | `-Model` (required), `-ResetUserData`, `-SkipBestPractice`, `-DisableDefender`, `-ShowElapsedTime`, `-RestartWebHost` |
| [`Invoke-D365ReportCompile.ps1`](docs/Invoke-D365ReportCompile.md) | Generate RDL with `reportsc.exe` and publish to SSRS without opening Visual Studio | `-Model` (required), `-ReportName` (default `*`), `-SkipPublish`. Run the model compile first — it reads `<Model>\bin` |
| [`Sync-D365Database.ps1`](docs/Sync-D365Database.md) | Database sync with SQL memory/MAXDOP and Defender tuned, restored in `finally` | `-DbName` (MAXDOP scope only), `-LogPath` (wiped each run) |
| [`Update-D365EntityList.ps1`](docs/Update-D365EntityList.md) | Runs the `VFFDevEntityListRefresh` class through SysClassRunner in a browser to refresh the data entity list | PS 5.1. `-ClassName`, `-Url`. Needs the VFFDevTools model deployed and an interactive signed-in browser |

### Model configuration

| Script | Purpose | Notes |
| --- | --- | --- |
| [`Get-ModelConfig.ps1`](docs/Get-ModelConfig.md) | Loads and validates `models.json`; returns `ModelsToBuild` / `ModelsToUndoChanges` | Seeds from the template and throws if the file is absent |
| [`Export-ModelConfig.ps1`](docs/Export-ModelConfig.md) | Generates/merges `models.json` from package descriptors | `-WhatIf`, `-Force`, `-Path`, `-PackagesLocalDirectory` |
| [`Get-D365CustomModel.ps1`](docs/Get-D365CustomModel.md) | Lists customizable non-Microsoft models | **hardcoded** `K:\AosService\PackagesLocalDirectory` |
| `models.template.json` | Committed placeholder for `models.json` | |

### Source control (TFVC)

| Script | Purpose | Notes |
| --- | --- | --- |
| [`Add-D365SourceControl.ps1`](docs/Add-D365SourceControl.md) | `tf add` untracked XML files for each model (default: `ModelsToBuild`) — typically labels/metadata a compile just produced | `-Models`, `-PackagesLocalDirectory`, `-TfExePath` (pass it in to skip a slow `TF.exe` scan). Skips models with no descriptor |
| [`Add-D365TFSourceControl.ps1`](docs/Add-D365TFSourceControl.md) | The same idea for a single model, located via the latest VS installation | `-Model` (required) |
| [`Remove-ADOWorkitem.ps1`](docs/Remove-ADOWorkitem.md) | Closes an Azure DevOps work item with `ClosedStatus = Removed` via the `az` CLI | `-WorkItemId` (required), `-Organization` (**hardcoded** default `MyOrganization`). Runs `az login` |

### Database

| Script | Purpose | Notes |
| --- | --- | --- |
| [`Reset-D365UserData.ps1`](docs/Reset-D365UserData.md) | Truncates the four disposable user-data tables (`formRunConfiguration`, `SysLastValue`, `SysUserLog`, `sysPersonalization`) | PS 5.1. `-SqlInstance` (`.`), `-DatabaseName` (`AxDb`). `truncate` is unrecoverable — dev only |
| [`Initialize-D365DatabaseUpdate.ps1`](docs/Initialize-D365DatabaseUpdate.md) | Pre-update maintenance: installs modules, deploys Ola Hallengren maintenance, sets Simple recovery/change tracking, repoints batch config, purges batch/staging/temp data, truncates the log | Admin + sysadmin. `-DatabaseName` (`axdb`), `-ShrinkData` (slow). Destructive |
| [`Import-AxDbBacpac.ps1`](docs/Import-AxDbBacpac.md) | Imports a `.bacpac` as `AxDB_Newest` with SqlPackage, tuning SQL memory and MAXDOP during the import and restoring them after | PS 5.1, Admin. `-Path` (required), `-DatabaseName`, `-Force` (drop existing). Supports `-WhatIf`. Stops the D365 services meanwhile |
| [`Get-D365LatestLcsBacpac.ps1`](docs/Get-D365LatestLcsBacpac.md) | Downloads the latest LCS database backup to `D:\BacPac` via AzCopy | PS 5.1, **hardcoded** destination |
| [`Restore-AxDbBackup.ps1`](docs/Restore-AxDbBackup.md) | Restores a `.bak` as `AxDB_Newest`, after checking the disk space | `-Path` (required), `-DatabaseName`, `-DataDirectory`, `-LogDirectory`, `-Force` (overwrite), `-ScriptOnly`. Supports `-WhatIf` |
| [`Rename-AxDbNewest.ps1`](docs/Rename-AxDbNewest.md) | Promotes a restored database to `AxDb`, keeping the old one as `AxDb_old` (dropping any earlier `AxDb_old`) | Admin. `-AxDBNewest` (`AxDB_Newest`), `-Rollback`. Asks first; supports `-WhatIf`. Stops services, bounces SQL Server |
| [`Move-DbFile.ps1`](docs/Move-DbFile.md) | Shrinks the log, then moves the data and log files to other drives | `-dbName` (`AxDb`). **hardcoded** `G:` data and `H:` log drives |
| [`Set-TempDbConfig.ps1`](docs/Set-TempDbConfig.md) | Sizes TempDB: one data file per core, total 20% of `AxDb` used space, growth disabled | |
| [`Enable-DbaDisabledIndex.ps1`](docs/Enable-DbaDisabledIndex.md) | Rebuilds tables that have disabled indexes (`ALTER INDEX ALL … REBUILD`) | `-Database` (required), `-SqlInstance` (`localhost`), supports `-WhatIf` |
| [`New-DbSnapshot.ps1`](docs/New-DbSnapshot.md) / [`Restore-DbSnapshot.ps1`](docs/Restore-DbSnapshot.md) | Create / restore a database snapshot of `AxDB` (one-liners over dbatools; restore uses `-Force`) | |
| [`Get-BacpacModelHash.ps1`](docs/Get-BacpacModelHash.md) | Defines `Get-BacpacModelHash`: SHA-256 of a bacpac `model.xml` | `-modelXmlPath`. Dot-source it; the file holds only the function |
| [`Get-DbNameCompletion.ps1`](docs/Get-DbNameCompletion.md) | Powers Tab-completion of database-name parameters | Not run directly |
| [`Get-ModelNameCompletion.ps1`](docs/Get-ModelNameCompletion.md) | Powers Tab-completion of `-Model` on `Invoke-D365ModelCompile.ps1` | Not run directly |
| [`DatabaseLite/Invoke-D365ImpersonateEmail.ps1`](docs/Invoke-D365ImpersonateEmail.md) | Replaces every email column value with one address, for anonymising sandboxes | **hardcoded** server, database and credentials (masked placeholders) plus the impersonation address. Destructive |

### Services and web host

| Script | Purpose | Notes |
| --- | --- | --- |
| [`D365WebHost.ps1`](docs/D365WebHost.md) | Dot-sourced library: `Stop-D365IISExpress`, `Stop/Start-D365AosAppPool`, `Stop/Start-D365WebHost` | No-ops when the host isn't running; the app-pool functions need Admin |
| [`Disable-D365Service.ps1`](docs/Disable-D365Service.md) | Stops the web hosts and the D365 services and sets them to Disabled | PS 5.1 |
| [`Enable-D365Service.ps1`](docs/Enable-D365Service.md) | Sets the services to Automatic, starts them plus SSRS and the AOS app pool | PS 5.1. IIS Express is left for Visual Studio to start |
| [`Stop-D365Service.ps1`](docs/Stop-D365Service.md) | `Disable-D365Service.ps1` + kill `Batch`/`xppcAgent` + `iisreset /stop` | |
| [`Start-D365Service.ps1`](docs/Start-D365Service.md) | Thin wrapper over `Enable-D365Service.ps1` | |
| [`Restart-D365Service.ps1`](docs/Restart-D365Service.md) | Disable services → kill `Batch` → restart SQL Server → enable services → `iisreset` | |

### Windows, Visual Studio and VM upkeep

| Script | Purpose | Notes |
| --- | --- | --- |
| [`Update-DevMachine.ps1`](docs/Update-DevMachine.md) | `choco upgrade all`, updates Visual Studio (`dotnet-vs`), runs `Install-VSExtension.ps1`, then Windows Update | **Reboots** if an update needs it, unless `-NoReboot`. Supports `-WhatIf`. Admin. Called by `Invoke-D365DailyRefresh.ps1` |
| [`Install-VSExtension.ps1`](docs/Install-VSExtension.md) | Downloads and installs VS extensions into the latest VS (or all VS 2022+ instances) | `-AllVersions` |
| [`Clear-WindowsUpdateCache.ps1`](docs/Clear-WindowsUpdateCache.md) | Empties `SoftwareDistribution\Download` and reports GB freed | Admin |
| [`Add-TlsCipherSuite.ps1`](docs/Add-TlsCipherSuite.md) | Adds the TLS ECDHE cipher suites needed to fix Windows Update error `0x80072efe` and PowerShell module installs | PS 5.1, Admin. **Restarts the computer** if it changes anything |
| [`Remove-WindowsApp.ps1`](docs/Remove-WindowsApp.md) | Uninstalls an MSI application by name match, with confirmation | `-SoftwareName` (required). Uses `Win32_Product` |
| [`Save-D365PlatformUpdate.ps1`](docs/Save-D365PlatformUpdate.md) | Downloads a platform-update zip via AzCopy and extracts it to `D:\` | PS 5.1. **hardcoded** `$SASLink` and `$DestinationFileName` placeholders |
| [`Get-VMShutdownStatus.ps1`](docs/Get-VMShutdownStatus.md) | Connects to Azure and lists VMs without an auto-shutdown schedule | PS 5.1. Installs Az modules; prompts to sign in |
| `UpdateDevEnvWindowsTaskScheduler.xml` | Task Scheduler definition: runs `Invoke-D365DailyRefresh.ps1 -verbose` weekly at 11:00, highest privileges | Import it, then fix the **hardcoded** `K:\git\D365DevGoodies` path and the schedule |

### SSRS and web config

| Script | Purpose | Notes |
| --- | --- | --- |
| [`Enable-D365RDLSandboxing.ps1`](docs/Enable-D365RDLSandboxing.md) | Adds an `RDLSandboxing` block to `RSReportServer.config` and restarts SSRS | Admin. Idempotent |
| [`Remove-D365SSRSReport.ps1`](docs/Remove-D365SSRSReport.md) | Deletes `/Dynamics/<report>` from SSRS with `Remove-RsCatalogItem` | `-reportName` (required). A wildcard lists the matches and asks first. PS 5.1. Installs the `ReportingServicesTools` module if missing |
| [`Set-D365WebConfig.ps1`](docs/Set-D365WebConfig.md) | Rewrites the DB server/name and SQL credentials in the AOS `web.config` (backs it up once as `web___DEV___.config`) | `-DBServerDBName` as `server\db`, `-UserName`, `-Password` (all required). **hardcoded** `K:\AosService\WebRoot`. Password is written in plain text |

### `DatabaseLite/`

| Script | Purpose | Notes |
| --- | --- | --- |
| [`Import-AzKeyVaultSecret.ps1`](docs/Import-AzKeyVaultSecret.md) | Reads one `;`-delimited CSV per Key Vault (file name = vault name; columns `Name`, `Secret`) and imports each secret | PS 5.1. `-directoryPath` (required); prompts for Azure sign-in. The CSV files are plain text: never commit them |
| `Invoke-D365ImpersonateEmail.ps1` | See *Database* above | |

## Design notes

- **One definition per concern.** The compile recipe, the user-data table list, the service list, the web-host steps and the model lists each live in exactly one script; callers delegate rather than copy.
- **Failure is a `throw`, not an `exit`**, so an orchestrator can't run on into the sync after a failed build.
- **Defaults are conservative about data loss:** `truncate table` is opt-in (`-ResetUserData`).
- **Cleanup always runs.** Defender, SQL memory/MAXDOP and the AOS app pool are restored in `finally` blocks.

## Warnings

These scripts stop services, kill Visual Studio and IIS, undo TFVC changes, and can truncate tables. Run them on a **development VM only**, and check in or shelve work first.

## License

See [LICENSE](LICENSE).
