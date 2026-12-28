# Script documentation

One page per script, with the detail that the short help in the script leaves out. From PowerShell:

```powershell
Get-Help .\syncDB.ps1            # short help
Get-Help .\syncDB.ps1 -Online    # opens the page here
```

| Script | What it does |
| --- | --- |
| [Add-D365SourceControl.ps1](Add-D365SourceControl.md) | Adds untracked xml files of the configured models to TFVC. |
| [Add-D365TFSourceControl.ps1](Add-D365TFSourceControl.md) | Adds missing xml files of a single model to TFVC. |
| [changeWebConfig.ps1](changeWebConfig.md) | Points the local AOS at another database by editing web.config. |
| [Clear-WindowsUpdateCache.ps1](Clear-WindowsUpdateCache.md) | Empties the Windows Update download cache and reports the space freed. |
| [D365WebHost.ps1](D365WebHost.md) | Functions that stop and start IIS Express and the AOSService app pool. |
| [dailyRunAll.ps1](dailyRunAll.md) | Unattended full refresh: get latest, compile all models, sync the database, refresh entities. |
| [DatabaseLite/Import-AzKeyVaultSecret.ps1](Import-AzKeyVaultSecret.md) | Imports secrets from CSV files into Azure Key Vault. |
| [DatabaseLite/Invoke-D365ImpersonateEmail.ps1](Invoke-D365ImpersonateEmail.md) | Replaces every email address in a database with a single one. |
| [detectCustomizedModels.ps1](detectCustomizedModels.md) | Lists the customizable, non-Microsoft models on disk. |
| [disableServices.ps1](disableServices.md) | Stops the D365 services and web hosts, and disables the services. |
| [downloadPU.ps1](downloadPU.md) | Downloads a platform update package and extracts it to D:\. |
| [Enable-D365RDLSandboxing.ps1](Enable-D365RDLSandboxing.md) | Enables RDL sandboxing in SSRS and restarts the service. |
| [Enable-DbaDisabledIndex.ps1](Enable-DbaDisabledIndex.md) | Re-enables the disabled indexes in one database on the local SQL Server. |
| [enableServices.ps1](enableServices.md) | Enables and starts the D365 services, SSRS and the AOS app pool. |
| [Export-ModelConfig.ps1](Export-ModelConfig.md) | Generates or refreshes models.json from the packages on disk. |
| [Get-BacpacModelHash.ps1](Get-BacpacModelHash.md) | Defines a function that calculates the SHA-256 hash of a bacpac model.xml. |
| [Get-D365LastestLCSBacpac.ps1](Get-D365LastestLCSBacpac.md) | Downloads the latest LCS database backup to D:\BacPac. |
| [Get-DbNameCompletion.ps1](Get-DbNameCompletion.md) | Tab-completion source for database-name parameters. Not meant to be run by hand. |
| [Get-ModelConfig.ps1](Get-ModelConfig.md) | Reads the model lists from models.json. |
| [Get-ModelNameCompletion.ps1](Get-ModelNameCompletion.md) | Tab-completion source for model-name parameters. Not meant to be run by hand. |
| [get-VMShutdownStatus.ps1](get-VMShutdownStatus.md) | Lists the Azure VMs that have no auto-shutdown schedule. |
| [importBacPac.ps1](importBacPac.md) | Imports a BACPAC file into AxDB_Newest on the local SQL Server. |
| [InstallVsExtension.ps1](InstallVsExtension.md) | Installs the Visual Studio extensions and D365 developer tools. |
| [Invoke-D365ModelCompile.ps1](Invoke-D365ModelCompile.md) | Cleans, generates labels for, compiles and best-practice-checks a single D365 F&O model. |
| [Invoke-D365RefreshEntities.ps1](Invoke-D365RefreshEntities.md) | Refreshes the data entity list by running its class through SysClassRunner in the browser. |
| [Invoke-D365ReportCompile.ps1](Invoke-D365ReportCompile.md) | Builds a model's SSRS reports and publishes them, without Visual Studio. |
| [moveDbFile.ps1](moveDbFile.md) | Moves the data and log files of a database to other drives. |
| [Prepare-D365DevelopmentDatabaseUpdate.ps1](Prepare-D365DevelopmentDatabaseUpdate.md) | Purges and reconfigures a D365 development database before an environment update. |
| [ReadXppProject.ps1](ReadXppProject.md) | Moves the files of an X++ project to another folder. |
| [Remove-ADOWorkitem.ps1](Remove-ADOWorkitem.md) | Sets an Azure DevOps work item to "Closed" with closed status "Removed". |
| [Remove-D365SSRSReport.ps1](Remove-D365SSRSReport.md) | Deletes D365 reports from the local SSRS server. |
| [Remove-WindowsApp.ps1](Remove-WindowsApp.md) | Finds an MSI-installed application by name and uninstalls it after confirmation. |
| [Rename-AxDbNewest.ps1](Rename-AxDbNewest.md) | Promotes a restored database to AxDb, keeping the current one as AxDb_old. |
| [Reset-D365UserData.ps1](Reset-D365UserData.md) | Truncates saved form setups, last values, personalisations and the user log. |
| [RestartServices.ps1](RestartServices.md) | Restarts SQL Server, IIS and the D365 services. |
| [RestoreDatabase.ps1](RestoreDatabase.md) | Generates the T-SQL that restores a backup as AxDB_Newest. |
| [RestoreSnapshot.ps1](RestoreSnapshot.md) | Restores AxDB from its database snapshot. |
| [runWindowsUpdate.ps1](runWindowsUpdate.md) | Installs all available Windows and Microsoft updates. |
| [set-Cypher.ps1](set-Cypher.md) | Adds the TLS cipher suites that Windows Update and PSGallery need. |
| [Set-TempDbConfig.ps1](Set-TempDbConfig.md) | Sizes TempDB from the size of AxDb and the number of cores. |
| [startServices.ps1](startServices.md) | Enables and starts the D365 services. Same as enableServices.ps1. |
| [stopServices.ps1](stopServices.md) | Stops and disables the D365 services, and stops IIS. |
| [syncDB.ps1](syncDB.md) | Runs a full database sync with SQL Server and Defender tuned for speed. |
| [takeSnapshot.ps1](takeSnapshot.md) | Creates a database snapshot of AxDB. |
| [updateApps.ps1](updateApps.md) | Updates installed apps, Visual Studio, its extensions and Windows. |
| [UpdateDevAll.ps1](UpdateDevAll.md) | Refreshes the dev environment: TF undo and get latest, compile all models, sync the database. |

## Running the scripts

Scripts marked `#Requires -PSEdition Desktop` need Windows PowerShell 5.1 (`powershell.exe`). d365fo.tools loads .NET Framework assemblies, so under PowerShell 7 (`pwsh`) it cannot resolve the D365 paths and fails with misleading errors. The `#Requires` line makes `pwsh` refuse to start the script instead.

From a `pwsh` or VS Code terminal:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "& '.\Invoke-D365ModelCompile.ps1' -Model VFF"
```
