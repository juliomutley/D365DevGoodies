# get-VMShutdownStatus.ps1

Lists the Azure VMs that have no auto-shutdown schedule.

## Description

Installs and imports `AzureAd`, `Az.Compute`, `Az.Resources` and `Az.Accounts`, signs in with `Connect-AzAccount`, and prints each VM without a matching `Microsoft.DevTestLab/schedules` resource.

A VM whose schedule exists but is disabled is not listed.

## Examples

```powershell
.\get-VMShutdownStatus.ps1
```

Lists the VMs in the current subscription.

## Notes

Run it in Windows PowerShell 5.1 (see [Running the scripts](README.md#running-the-scripts)).
