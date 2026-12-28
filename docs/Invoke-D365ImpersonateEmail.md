# DatabaseLite/Invoke-D365ImpersonateEmail.ps1

Replaces every email address in a database with a single one.

## Description

Finds every `nvarchar` column with "email" in its name, in base tables whose name contains neither "staging" nor "TMP". Columns that hold a value other than the impersonation address are updated; empty values are left alone. Each `UPDATE` statement is printed as it runs. There is no preview and no undo.

Set these variables at the top of the script first: `$impersonateEmail`, `$serverName`, `$databaseName`, `$username`, `$password`. Do not commit real credentials.

## Examples

```powershell
.\Invoke-D365ImpersonateEmail.ps1
```

Overwrites the email columns of the configured database.

## Notes

Requires dbatools.
