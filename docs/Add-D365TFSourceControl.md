# Add-D365TFSourceControl.ps1

Adds missing XML files in the specified Dynamics 365 model directory to Azure DevOps using TFS version control.

## Description

This script automates the process of adding missing XML files in a Dynamics 365 model directory to Azure DevOps using TFS (Team Foundation Server) version control. It retrieves the current Dynamics 365 environment settings, navigates to the specified model's directory, locates the TF.exe executable from the latest Visual Studio installation, and executes the TFS "add" command to include all XML files recursively.

## Parameters

### -Model

`string`, required

The name of the Dynamics 365 model whose files need to be added to TFS version control. This parameter is mandatory.

## Examples

```powershell
.\Add-D365TFSourceControl.ps1 -Model "MyModel"
```

This example adds all missing XML files in the "MyModel" directory to Azure DevOps using TFS version control.

## Notes

- Runs in Windows PowerShell 5.1 only; see [Running the scripts](README.md#running-the-scripts).
- Ensure that the Dynamics 365 environment settings are properly configured and accessible.
- The script requires Visual Studio with TFS components installed to locate the TF.exe executable.
- The script uses the `Get-VSSetupInstance` and `Select-VSSetupInstance` cmdlets to find the latest Visual Studio installation.
