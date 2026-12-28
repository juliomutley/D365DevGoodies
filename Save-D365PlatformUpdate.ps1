<#
    .SYNOPSIS
        Downloads a platform update package and extracts it to D:\.

    .DESCRIPTION
        Takes no parameters: set $SASLink and $DestinationFileName in the script first.

    .EXAMPLE
        PS C:\> .\Save-D365PlatformUpdate.ps1

        Downloads and extracts the package.

    .NOTES
        Run it in Windows PowerShell 5.1. Requires d365fo.tools.

    .LINK
        https://github.com/juliomutley/D365DevGoodies/blob/main/docs/Save-D365PlatformUpdate.md
#>

#Requires -PSEdition Desktop

$SASLink = 'sashyperlink'
$DestinationFileName = 'PUXX'

Write-Host 'Installing AzCopy...'
Invoke-D365InstallAzCopy
Write-Host 'Downloading...'
Invoke-D365AzCopyTransfer -SourceUri $SASLink -DestinationUri "D:\$DestinationFileName.zip"
Write-Host 'Extracting file'
Expand-Archive -LiteralPath "D:\$DestinationFileName.zip" -DestinationPath "D:\$DestinationFileName"