# Script documentation

One page per script, with the detail that the short help in the script leaves out. From PowerShell:

```powershell
Get-Help .\Sync-D365Database.ps1            # short help
Get-Help .\Sync-D365Database.ps1 -Online    # opens the page here
```

| Script | What it does |
| --- | --- |
| [Add-D365SourceControl.ps1](Add-D365SourceControl.md) | Adds untracked xml files of the configured models to TFVC. |
| [Add-D365TFSourceControl.ps1](Add-D365TFSourceControl.md) | Adds missing xml files of a single model to TFVC. |
| [Add-TlsCipherSuite.ps1](Add-TlsCipherSuite.md) | Adds the TLS cipher suites that Windows Update and PSGallery need. |
| [Clear-WindowsUpdateCache.ps1](Clear-WindowsUpdateCache.md) | Empties the Windows Update download cache and reports the space freed. |
| [D365WebHost.ps1](D365WebHost.md) | Functions that stop and start IIS Express and the AOSService app pool. |
| [DatabaseLite/Import-AzKeyVaultSecret.ps1](Import-AzKeyVaultSecret.md) | Imports secrets from CSV files into Azure Key Vault. |
| [DatabaseLite/Invoke-D365ImpersonateEmail.ps1](Invoke-D365ImpersonateEmail.md) | Replaces every email address in a database with a single one. |
| [Disable-D365Service.ps1](Disable-D365Service.md) | Stops the D365 services and web hosts, and disables the services. |
| [Enable-D365RDLSandboxing.ps1](Enable-D365RDLSandboxing.md) | Enables RDL sandboxing in SSRS and restarts the service. |
| [Enable-D365Service.ps1](Enable-D365Service.md) | Enables and starts the D365 services, SSRS and the AOS app pool. |
| [Enable-DbaDisabledIndex.ps1](Enable-DbaDisabledIndex.md) | Re-enables the disabled indexes in one database on the local SQL Server. |
| [Export-ModelConfig.ps1](Export-ModelConfig.md) | Generates or refreshes models.json from the packages on disk. |
| [Get-BacpacModelHash.ps1](Get-BacpacModelHash.md) | Defines a function that calculates the SHA-256 hash of a bacpac model.xml. |
| [Get-D365CustomModel.ps1](Get-D365CustomModel.md) | Lists the customizable, non-Microsoft models on disk. |
| [Get-D365LatestLcsBacpac.ps1](Get-D365LatestLcsBacpac.md) | Downloads the latest LCS database backup to D:\BacPac. |
| [Get-DbNameCompletion.ps1](Get-DbNameCompletion.md) | Tab-completion source for database-name parameters. Not meant to be run by hand. |
| [Get-ModelConfig.ps1](Get-ModelConfig.md) | Reads the model lists from models.json. |
| [Get-ModelNameCompletion.ps1](Get-ModelNameCompletion.md) | Tab-completion source for model-name parameters. Not meant to be run by hand. |
| [Get-VMShutdownStatus.ps1](Get-VMShutdownStatus.md) | Lists the Azure VMs that have no auto-shutdown schedule. |
| [Import-AxDbBacpac.ps1](Import-AxDbBacpac.md) | Imports a BACPAC file into AxDB_Newest on the local SQL Server. |
| [Initialize-D365DatabaseUpdate.ps1](Initialize-D365DatabaseUpdate.md) | Purges and reconfigures a D365 development database before an environment update. |
| [Install-VSExtension.ps1](Install-VSExtension.md) | Installs the Visual Studio extensions and D365 developer tools. |
| [Invoke-D365DailyRefresh.ps1](Invoke-D365DailyRefresh.md) | Unattended full refresh: get latest, compile all models, sync the database, refresh entities. |
| [Invoke-D365ModelCompile.ps1](Invoke-D365ModelCompile.md) | Cleans, generates labels for, compiles and best-practice-checks a single D365 F&O model. |
| [Invoke-D365ReportCompile.ps1](Invoke-D365ReportCompile.md) | Builds a model's SSRS reports and publishes them, without Visual Studio. |
| [Move-DbFile.ps1](Move-DbFile.md) | Moves the data and log files of a database to other drives. |
| [New-DbSnapshot.ps1](New-DbSnapshot.md) | Creates a database snapshot of AxDB. |
| [Remove-ADOWorkitem.ps1](Remove-ADOWorkitem.md) | Sets an Azure DevOps work item to "Closed" with closed status "Removed". |
| [Remove-D365SSRSReport.ps1](Remove-D365SSRSReport.md) | Deletes D365 reports from the local SSRS server. |
| [Remove-WindowsApp.ps1](Remove-WindowsApp.md) | Finds an MSI-installed application by name and uninstalls it after confirmation. |
| [Rename-AxDbNewest.ps1](Rename-AxDbNewest.md) | Promotes a restored database to AxDb, keeping the current one as AxDb_old. |
| [Reset-D365UserData.ps1](Reset-D365UserData.md) | Truncates saved form setups, last values, personalisations and the user log. |
| [Restart-D365Service.ps1](Restart-D365Service.md) | Restarts SQL Server, IIS and the D365 services. |
| [Restore-AxDbBackup.ps1](Restore-AxDbBackup.md) | Restores a SQL Server backup as AxDB_Newest, next to the live AxDb. |
| [Restore-DbSnapshot.ps1](Restore-DbSnapshot.md) | Restores AxDB from its database snapshot. |
| [Save-D365PlatformUpdate.ps1](Save-D365PlatformUpdate.md) | Downloads a platform update package and extracts it to D:\. |
| [Set-D365WebConfig.ps1](Set-D365WebConfig.md) | Points the local AOS at another database by editing web.config. |
| [Set-TempDbConfig.ps1](Set-TempDbConfig.md) | Sizes TempDB from the size of AxDb and the number of cores. |
| [Start-D365Service.ps1](Start-D365Service.md) | Enables and starts the D365 services. Same as Enable-D365Service.ps1. |
| [Stop-D365Service.ps1](Stop-D365Service.md) | Stops and disables the D365 services, and stops IIS. |
| [Sync-D365Database.ps1](Sync-D365Database.md) | Runs a full database sync with SQL Server and Defender tuned for speed. |
| [Update-D365DevEnvironment.ps1](Update-D365DevEnvironment.md) | Refreshes the dev environment: TF undo and get latest, compile all models, sync the database. |
| [Update-D365EntityList.ps1](Update-D365EntityList.md) | Refreshes the data entity list by running its class through SysClassRunner in the browser. |
| [Update-DevMachine.ps1](Update-DevMachine.md) | Updates installed apps, Visual Studio, its extensions and Windows. |

## Running the scripts

Scripts marked `#Requires -PSEdition Desktop` need Windows PowerShell 5.1 (`powershell.exe`). d365fo.tools loads .NET Framework assemblies, so under PowerShell 7 (`pwsh`) it cannot resolve the D365 paths and fails with misleading errors. The `#Requires` line makes `pwsh` refuse to start the script instead.

From a `pwsh` or VS Code terminal:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "& '.\Invoke-D365ModelCompile.ps1' -Model VFF"
```
