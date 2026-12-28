# runWindowsUpdate.ps1

Installs all available Windows and Microsoft updates.

## Description

Installs or updates the `PSWindowsUpdate` module, then runs `Install-WindowsUpdate -MicrosoftUpdate -AcceptAll`. It does not pass `-AutoReboot`, unlike [updateApps.ps1](updateApps.md).

## Examples

```powershell
.\runWindowsUpdate.ps1
```

Installs the updates.

## Notes

Run it elevated.
