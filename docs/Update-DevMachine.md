# Update-DevMachine.ps1

Updates installed apps, Visual Studio, its extensions and Windows.

## Description

1. Upgrades every Chocolatey package.
2. Ends Visual Studio and updates it with the `dotnet-vs` tool.
3. Runs [Install-VSExtension.ps1](Install-VSExtension.md).
4. Installs Windows and Microsoft updates, restarting the computer if one needs it. With `-NoReboot` it does not restart.

`Invoke-D365DailyRefresh.ps1` runs this script as its last step, so a nightly refresh can restart the computer.

`-WhatIf` lists the steps without running them, and `-Confirm` asks before each one. If `choco`, `dotnet` or `vs` fails, the script warns and carries on with the next step.

## Parameters

### -NoReboot

`switch`, optional

Installs the updates without restarting the computer. Updates that need a restart are only finished once you restart it yourself.

## Examples

```powershell
.\Update-DevMachine.ps1
```

Updates everything, and restarts if needed.

```powershell
.\Update-DevMachine.ps1 -WhatIf
```

Lists the steps without running them.

```powershell
.\Update-DevMachine.ps1 -NoReboot
```

Updates everything without restarting.

## Notes

Run it elevated; it refuses to start otherwise. Requires Chocolatey and the .NET SDK.
