# Get-ModelConfig.ps1

Loads the list of D365 packages to compile and to undo, from models.json.

## Description

Single source of truth for the model lists the orchestrator scripts (Invoke-D365DailyRefresh.ps1,
Update-D365DevEnvironment.ps1) used to hardcode individually. Returns an object with two string arrays,
`ModelsToBuild` and `ModelsToUndoChanges`.

The names are package/module FOLDER names under the packages local directory -- the value the
callers `Test-Path` and `Set-Location` against -- not the inner model names from the descriptor.

`models.json` is gitignored so environment-specific model names never reach the repository. When it
is absent this script seeds one from `models.template.json` and then throws: the template holds
placeholder names, and continuing would send a multi-hour compile at models that do not exist.
Either edit the seeded file or run Export-ModelConfig.ps1 to generate it from disk.

This is a script rather than a dot-sourced function so callers get the value back without the
script leaking names into their scope:

```powershell
$ModelConfig = & "$PSScriptRoot\Get-ModelConfig.ps1"
```

## Parameters

### -Path

`string`, optional, default `(Join-Path $PSScriptRoot 'models.json')`

Config file to read. Defaults to `models.json` beside this script.

## Examples

```powershell
$ModelConfig = & "$PSScriptRoot\Get-ModelConfig.ps1"
$Models2Compile = $ModelConfig.ModelsToBuild
```

```powershell
(& .\Get-ModelConfig.ps1).ModelsToUndoChanges
```

## Notes

- No external module dependencies; targets Windows PowerShell 5.1 (no ConvertFrom-Json -AsHashtable).
- Unknown keys in the JSON (such as `_comment`) are ignored.
- Companion: Export-ModelConfig.ps1 generates/refreshes models.json from PackagesLocalDirectory.
