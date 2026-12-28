# Get-D365LastestLCSBacpac.ps1

Downloads the latest LCS database backup to D:\BacPac.

## Description

Creates `D:\BacPac` (hardcoded) if needed. The latest backup in the LCS asset library is copied to the active Azure storage account with AzCopy, and then downloaded from there. The LCS API and the storage account must already be configured in d365fo.tools.

## Examples

```powershell
.\Get-D365LastestLCSBacpac.ps1
```

Downloads the latest backup.

## Notes

Run it in Windows PowerShell 5.1 (see [Running the scripts](README.md#running-the-scripts)). Requires d365fo.tools.
