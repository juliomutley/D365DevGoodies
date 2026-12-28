# updateApps.ps1

Updates installed apps, Visual Studio, its extensions and Windows.

## Description

1. Upgrades every Chocolatey package.
2. Ends Visual Studio and updates it with the `dotnet-vs` tool.
3. Runs [InstallVsExtension.ps1](InstallVsExtension.md) by relative path, so start it from the repository folder.
4. Installs Windows and Microsoft updates with `-AutoReboot`.

`dailyRunAll.ps1` runs this script as its last step, so a nightly refresh can restart the computer.

## Examples

```powershell
.\updateApps.ps1
```

Updates everything.

## Notes

Run it elevated, from the repository folder. Requires Chocolatey and the .NET SDK.
