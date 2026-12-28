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
| [D365WebHost.ps1](D365WebHost.md) | Functions that stop and start IIS Express and the AOSService app pool. |
| [dailyRunAll.ps1](dailyRunAll.md) | Unattended full refresh: get latest, compile all models, sync the database, refresh entities. |
| [Enable-DbaDisabledIndex.ps1](Enable-DbaDisabledIndex.md) | Re-enables the disabled indexes in one database on the local SQL Server. |
| [Export-ModelConfig.ps1](Export-ModelConfig.md) | Generates or refreshes models.json from the packages on disk. |
| [Get-DbNameCompletion.ps1](Get-DbNameCompletion.md) | Tab-completion source for database-name parameters. Not meant to be run by hand. |
| [Get-ModelConfig.ps1](Get-ModelConfig.md) | Reads the model lists from models.json. |
| [Get-ModelNameCompletion.ps1](Get-ModelNameCompletion.md) | Tab-completion source for model-name parameters. Not meant to be run by hand. |
| [importBacPac.ps1](importBacPac.md) | Imports a BACPAC file into AxDB_Newest on the local SQL Server. |
| [Invoke-D365ModelCompile.ps1](Invoke-D365ModelCompile.md) | Cleans, generates labels for, compiles and best-practice-checks a single D365 F&O model. |
| [Invoke-D365RefreshEntities.ps1](Invoke-D365RefreshEntities.md) | Refreshes the data entity list by running its class through SysClassRunner in the browser. |
| [Invoke-D365ReportCompile.ps1](Invoke-D365ReportCompile.md) | Builds a model's SSRS reports and publishes them, without Visual Studio. |
| [Prepare-D365DevelopmentDatabaseUpdate.ps1](Prepare-D365DevelopmentDatabaseUpdate.md) | Purges and reconfigures a D365 development database before an environment update. |
| [Remove-ADOWorkitem.ps1](Remove-ADOWorkitem.md) | Sets an Azure DevOps work item to "Closed" with closed status "Removed". |
| [Remove-WindowsApp.ps1](Remove-WindowsApp.md) | Finds an MSI-installed application by name and uninstalls it after confirmation. |
| [Rename-AxDbNewest.ps1](Rename-AxDbNewest.md) | Promotes a restored database to AxDb, keeping the current one as AxDb_old. |
| [Reset-D365UserData.ps1](Reset-D365UserData.md) | Truncates saved form setups, last values, personalisations and the user log. |
| [syncDB.ps1](syncDB.md) | Runs a full database sync with SQL Server and Defender tuned for speed. |
| [UpdateDevAll.ps1](UpdateDevAll.md) | Refreshes the dev environment: TF undo and get latest, compile all models, sync the database. |

## Running the scripts

Scripts marked `#Requires -PSEdition Desktop` need Windows PowerShell 5.1 (`powershell.exe`). d365fo.tools loads .NET Framework assemblies, so under PowerShell 7 (`pwsh`) it cannot resolve the D365 paths and fails with misleading errors. The `#Requires` line makes `pwsh` refuse to start the script instead.

From a `pwsh` or VS Code terminal:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "& '.\Invoke-D365ModelCompile.ps1' -Model VFF"
```
