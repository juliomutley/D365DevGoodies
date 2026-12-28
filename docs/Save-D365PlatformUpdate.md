# Save-D365PlatformUpdate.ps1

Downloads a platform update package and extracts it to D:\.

## Description

Installs AzCopy, downloads `$SASLink` to `D:\<DestinationFileName>.zip` and extracts it to `D:\<DestinationFileName>`. Both variables hold placeholders. The SAS link grants access to the file, so do not commit it.

## Examples

```powershell
.\Save-D365PlatformUpdate.ps1
```

Downloads and extracts the package.

## Notes

Run it in Windows PowerShell 5.1 (see [Running the scripts](README.md#running-the-scripts)). Requires d365fo.tools.
