# Add-D365SourceControl.ps1

Adds untracked xml files under each configured model to TFVC source control.

## Description

For every model folder passed in (or every ModelsToBuild entry from models.json, by
default), reads the model's Descriptor\\\*.xml to find its inner model name, changes into
that model's folder, and runs 'tf add ./\*.xml /recursive' there. This picks up new or
changed xml files -- typically label or metadata files a compile has just produced or
touched -- that TFVC does not yet know about.

A model whose Descriptor\\\*.xml is not found yet (not gotten from source control, or not
built) is skipped silently -- this mirrors the behaviour of the inline loop this script
replaced in Update-D365DevEnvironment.ps1 and Invoke-D365DailyRefresh.ps1.

This is a recipe script in the same vein as Invoke-D365ModelCompile.ps1 and Sync-D365Database.ps1:
change the tf-add recipe here, not in the orchestrators that call it.

## Parameters

### -Models

`string[]`, optional

Model folder names under PackagesLocalDirectory to add. Defaults to ModelsToBuild from
models.json via Get-ModelConfig.ps1.

### -PackagesLocalDirectory

`string`, optional

Root folder containing the model folders. Defaults to the current D365 environment's
Common.BinDir via Get-D365EnvironmentSettings.

### -TfExePath

`string`, optional

Path to TF.exe. Defaults to locating it under the VS2022 installation via VSSetup,
installing that module on demand. Locating TF.exe this way means a recursive scan of the
whole VS install tree, so callers that have already resolved it (both orchestrators do,
for their own tf undo/get calls) should pass it in here rather than pay for a second scan.

## Examples

```powershell
.\Add-D365SourceControl.ps1
```

Add untracked xml files for every ModelsToBuild model in models.json.

```powershell
.\Add-D365SourceControl.ps1 -Models 'FleetManagement' -TfExePath $tfExe
```

Add untracked xml files for a single model, using an already-resolved TF.exe.

## Notes

- Runs in Windows PowerShell 5.1 only; see [Running the scripts](README.md#running-the-scripts).

Requires: TF.exe from a VS2022 installation (VSSetup module, installed on demand, to
locate it, unless -TfExePath is supplied).
