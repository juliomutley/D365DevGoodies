<#
    .SYNOPSIS
        Sets an Azure DevOps work item to "Closed" with closed status "Removed".

    .PARAMETER WorkItemId
        ID of the work item.

    .PARAMETER Organization
        Azure DevOps organization name, not its URL.

    .EXAMPLE
        PS C:\> .\Remove-ADOWorkitem.ps1 -WorkItemId 53500

        Closes work item 53500.

    .NOTES
        Requires the Azure CLI.

    .LINK
        https://github.com/juliomutley/D365DevGoodies/blob/main/docs/Remove-ADOWorkitem.md
#>

param (
    [Parameter(Mandatory = $true)]
    [int]$WorkItemId,

    [Parameter(Mandatory = $false)]
    [string]$Organization = "MyOrganization"  # Default organization name; replace with your actual organization name if needed 
)

$OrganizationUrl = "https://dev.azure.com/$Organization/"
write-host "Logging into Azure..."
az login --output none --allow-no-subscriptions
write-host "Configuring Azure DevOps organization..."
az DevOps configure --defaults organization=$OrganizationUrl --output none
write-host "Updating work item with ID $WorkItemId to Closed..."
az boards work-item update --id $WorkItemId --state "Closed" --fields "Microsoft.VSTS.CodeReview.ClosedStatus=Removed" --output none
write-host "Work item with ID $WorkItemId has been updated to Closed."