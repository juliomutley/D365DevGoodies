# DatabaseLite/Import-AzKeyVaultSecret.ps1

Imports secrets from CSV files into Azure Key Vault.

## Description

Signs in with `Connect-AzAccount`, then reads every `*.csv` file in the folder. The file name without extension is the Key Vault name. Files are semicolon-delimited with the columns `Name` and `Secret`:

```text
Name;Secret
MySecretName;MySecretValue
```

The CSV files hold secrets in plain text: keep them out of source control and delete them after the import. A secret that already exists gets a new version.

A secret that fails is reported and the rest are still imported. The script then ends with an error, so a partial import is not mistaken for a complete one.

## Parameters

### -directoryPath

`string`, required

Folder with the CSV files.

## Examples

```powershell
.\Import-AzKeyVaultSecret.ps1 -directoryPath "D:\Secrets"
```

Imports every CSV in D:\\Secrets.

## Notes

Run it in Windows PowerShell 5.1 (see [Running the scripts](README.md#running-the-scripts)). Requires the Az.Accounts and Az.KeyVault modules.
