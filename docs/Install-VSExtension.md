# Install-VSExtension.ps1

Installs the Visual Studio extensions and D365 developer tools.

## Description

1. Ends every `devenv` process.
2. Downloads the marketplace extensions listed in `$vsExtensions` and installs them with `VSIXInstaller.exe`, along with the `*.17.0.vsix` packages under `K:\DeployablePackages`.
3. Downloads the latest TRUDUtilsD365 release to `C:\Temp\Addin` (emptied first) and registers that folder in `DynamicsDevConfig.xml`.
4. Installs the remaining, older `*.vsix` packages under `K:\DeployablePackages`.

A download that is not a valid VSIX is skipped with a warning. To change which extensions are installed, edit `$vsExtensions` in the script.

## Parameters

### -AllVersions

`switch`, optional

Installs into every Visual Studio 2022 or later instead.

## Examples

```powershell
.\Install-VSExtension.ps1
```

Installs into the latest Visual Studio.

```powershell
.\Install-VSExtension.ps1 -AllVersions
```

Installs into every Visual Studio 2022 or later.
