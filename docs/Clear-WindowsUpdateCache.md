# Clear-WindowsUpdateCache.ps1

Empties the Windows Update download cache and reports the space freed.

## Description

Stops the Windows Update service if it is running, deletes everything under `%windir%\SoftwareDistribution\Download`, and starts the service again (even if it was stopped before). Free space on the system drive is printed before and after.

## Examples

```powershell
.\Clear-WindowsUpdateCache.ps1
```

Clears the cache.

## Notes

Run it elevated.
