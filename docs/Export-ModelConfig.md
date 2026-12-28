# Export-ModelConfig.ps1

Generates or refreshes models.json by discovering customizable packages in the packages local directory.

## Description

Walks every `<package>\Descriptor\*.xml` under the packages local directory and keeps the packages
whose descriptor marks them customizable and non-Microsoft (`Customization = Allow` and
`Publisher <> Microsoft Corporation`) -- the same test Detect-CustomizedModels uses. The package
FOLDER name is written, since that is what the orchestrator scripts resolve paths against.

By default the write is a merge and is never destructive:

  - packages already listed keep their exact current placement, so an undo-only entry stays
    undo-only;
  - newly discovered packages are added to both lists and reported, so you can prune the ones you
    do not want compiled;
  - entries in the file with no matching folder on disk are kept, but warned about.

Use -Force to discard that curation and rewrite both lists purely from what is on disk.

## Parameters

### -PackagesLocalDirectory

`string`, optional

Packages local directory to scan. Defaults to the D365 environment settings, falling back to
`K:\AosService\PackagesLocalDirectory`.

### -Path

`string`, optional, default `(Join-Path $PSScriptRoot 'models.json')`

Config file to write. Defaults to `models.json` beside this script.

### -Force

`switch`, optional

Rewrite both lists from discovery instead of merging, discarding any manual curation.

## Examples

```powershell
.\Export-ModelConfig.ps1 -WhatIf
```

Previews the changes without writing.

```powershell
.\Export-ModelConfig.ps1
```

Merges newly discovered packages into the existing models.json.

```powershell
.\Export-ModelConfig.ps1 -Force
```

Regenerates models.json from disk, dropping manual edits.

## Notes

- Runs in Windows PowerShell 5.1 only; see [Running the scripts](README.md#running-the-scripts).
- d365fo.tools is optional; without it the fallback packages local directory is used.
- models.json is gitignored -- environment-specific model names stay off the repository.
- Companion: Get-ModelConfig.ps1 reads the file the orchestrator scripts consume.
