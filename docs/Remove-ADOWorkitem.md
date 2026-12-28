# Remove-ADOWorkitem.ps1

Updates the state of a specified Azure DevOps work item to "Closed".

## Description

This script logs into Azure, configures the Azure DevOps organization,
and updates the state of a specified work item to "Closed" with the
"Microsoft.VSTS.CodeReview.ClosedStatus" field set to "Removed".

## Parameters

### -WorkItemId

`int`, required

The ID of the work item to update. This parameter is mandatory.

### -Organization

`string`, optional, default `"MyOrganization"`

Name of the Azure DevOps organization, not its URL: the script builds `https://dev.azure.com/<name>/` from it. The default is a placeholder.

## Examples

```powershell
.\Remove-ADOWorkitem.ps1 -WorkItemId 53500
```

Logs into Azure, configures the Azure DevOps organization, and updates
the work item with ID 53500 to "Closed".

```powershell
.\Remove-ADOWorkitem.ps1 -WorkItemId 53500 -Organization "MyOrganization"
```

Logs into Azure, configures the specified Azure DevOps organization, and updates
the work item with ID 53500 to "Closed".

## Notes

Requires the Azure CLI with the `azure-devops` extension. The script runs `az login` itself.
