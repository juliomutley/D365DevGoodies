<#
    .SYNOPSIS
        Imports secrets from CSV files into Azure Key Vault.

    .DESCRIPTION
        Reads one CSV per vault, named after the vault. Overwrites secrets that already exist.

    .PARAMETER directoryPath
        Folder with the CSV files. Default: a DatabaseLite folder beside the script.

    .EXAMPLE
        PS C:\> .\Import-AzKeyVaultSecret.ps1 -directoryPath "D:\Secrets"

        Imports every CSV in D:\Secrets.

    .NOTES
        Run it in Windows PowerShell 5.1. Requires the Az.Accounts and Az.KeyVault modules.

    .LINK
        https://github.com/juliomutley/D365DevGoodies/blob/main/docs/Import-AzKeyVaultSecret.md
#>

#Requires -PSEdition Desktop

[CmdletBinding()]
Param(
    [Parameter(Mandatory = $false, ValueFromPipeline = $true)]
    # The matching folder in the d365-resources repo, cloned alongside this one
    [string] $directoryPath = "$PSScriptRoot\DatabaseLite"
)

Begin {
    # Import the Az.Accounts module if not already loaded
    if (-not (Get-Module -Name Az.Accounts -ListAvailable)) { Import-Module Az.Accounts }

    # Connect to Azure account
    try { Connect-AzAccount -ErrorAction Stop } catch { Write-Error "Failed to connect to Azure: $_"; exit }
}

Process {
    # Process each CSV file in the directory
    Get-ChildItem -Path $directoryPath -Filter *.csv | ForEach-Object { 
        $filePath = $_.FullName
        $AzureKeyVaultName = $_.BaseName
        
        # Read the CSV file content
        $csvContent = Import-Csv $filePath -Delimiter ';'
        
        # Import secrets from CSV and set them in Azure Key Vault
        try {
            $csvContent | ForEach-Object {
                Write-Host "Importing secret $($_.Name) from $filePath to $AzureKeyVaultName"
                Set-AzKeyVaultSecret -VaultName $AzureKeyVaultName -Name $_.Name -SecretValue (ConvertTo-SecureString $_.Secret -AsPlainText -Force)
            }
        }
        catch {
            Write-Error "Failed to import secrets from $filePath\: $_"
        }
    }
}

End {
    Write-Host "Processing completed."
}
