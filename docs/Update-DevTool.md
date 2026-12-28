# Update-DevTool.ps1

Updates installed apps, Visual Studio, its extensions and Windows.

## Description

1. Upgrades every Chocolatey package.
2. Ends Visual Studio and updates it with the `dotnet-vs` tool.
3. Runs [Install-VSExtension.ps1](Install-VSExtension.md) by relative path, so start it from the repository folder.
4. Installs Windows and Microsoft updates, restarting the computer if one needs it. With `-NoReboot` it does not restart.

`Invoke-D365DailyRefresh.ps1` runs this script as its last step, so a nightly refresh can restart the computer.

## Parameters

### -NoReboot

`switch`, optional

Installs the updates without restarting the computer. Updates that need a restart are only finished once you restart it yourself.

## Examples

```powershell
.\Update-DevTool.ps1
```

Updates everything, and restarts if needed.

```powershell
.\Update-DevTool.ps1 -NoReboot
```

Updates everything without restarting.

## Notes

Run it elevated, from the repository folder. Requires Chocolatey and the .NET SDK.
