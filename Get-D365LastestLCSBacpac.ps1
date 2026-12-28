<#
    .SYNOPSIS
        Downloads the latest LCS database backup to D:\BacPac.

    .DESCRIPTION
        Copies it through the Azure storage account configured in d365fo.tools.

    .EXAMPLE
        PS C:\> .\Get-D365LastestLCSBacpac.ps1

        Downloads the latest backup.

    .NOTES
        Run it in Windows PowerShell 5.1. Requires d365fo.tools.

    .LINK
        https://github.com/juliomutley/D365DevGoodies/blob/main/docs/Get-D365LastestLCSBacpac.md
#>

#Requires -PSEdition Desktop

# Ensure the folder exists
$DestinationFolder = "D:\BacPac"
if (!(Test-Path -Path $DestinationFolder)) {
       New-Item -ItemType Directory -Path $DestinationFolder
}

$DestinationParms = Get-D365AzureStorageUrl -OutputAsHashtable
$BlobFileDetails = Get-D365LcsDatabaseBackups -Latest | Invoke-D365AzCopyTransfer @DestinationParms
$BlobFileDetails | Invoke-D365AzCopyTransfer -DestinationUri $DestinationFolder