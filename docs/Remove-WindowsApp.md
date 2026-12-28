# Remove-WindowsApp.ps1

Uninstalls a specified MSI-based application from the system.

## Description

This script locates an installed application using WMI based on a partial or full name match,
prompts the user for confirmation, and then proceeds with uninstallation if approved.

## Parameters

### -SoftwareName

`string`, required

The name (or partial name) of the software to search for and uninstall.

## Examples

```powershell
.\Remove-WindowsApp.ps1 -SoftwareName "Example Software"
```

This command searches for an installed application whose name matches "Example Software"
and, after confirmation, uninstalls it.

## Notes

Use caution with Win32_Product as it can trigger reconfigurations of installed MSI apps.
