<#
    .SYNOPSIS
        Imports secrets from CSV files into Azure Key Vault.

    .DESCRIPTION
        Reads one CSV per vault, named after the vault. Overwrites secrets that already exist.

    .PARAMETER directoryPath
        Folder with the CSV files.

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
    [Parameter(Mandatory = $true, ValueFromPipeline = $true)]
    [ValidateScript({ if (Test-Path -LiteralPath $_ -PathType Container) { $true } else { throw "Folder '$_' not found." } })]
    [string] $directoryPath
)

Begin {
    $missingModules = @('Az.Accounts', 'Az.KeyVault' | Where-Object { -not (Get-Module -Name $_ -ListAvailable) })
    if ($missingModules) {
        throw "Missing PowerShell module(s): $($missingModules -join ', '). Install them with Install-Module."
    }

    $failedCount = 0

    # Connect to Azure account
    try { Connect-AzAccount -ErrorAction Stop } catch { throw "Failed to connect to Azure: $_" }
}

Process {
    # Process each CSV file in the directory
    Get-ChildItem -LiteralPath $directoryPath -Filter *.csv | ForEach-Object {
        $filePath = $_.FullName
        $AzureKeyVaultName = $_.BaseName

        # Caught per secret, so one failure does not skip the rest of the file
        foreach ($secret in Import-Csv -LiteralPath $filePath -Delimiter ';') {
            try {
                Write-Host "Importing secret $($secret.Name) from $filePath to $AzureKeyVaultName"
                $secretValue = ConvertTo-SecureString $secret.Secret -AsPlainText -Force -ErrorAction Stop
                Set-AzKeyVaultSecret -VaultName $AzureKeyVaultName -Name $secret.Name -SecretValue $secretValue -ErrorAction Stop
            }
            catch {
                $failedCount++
                Write-Error "Failed to import secret $($secret.Name) from ${filePath}: $_" -ErrorAction Continue
            }
        }
    }
}

End {
    if ($failedCount -gt 0) {
        throw "$failedCount secret(s) could not be imported; see the errors above."
    }

    Write-Host "Processing completed."
}
