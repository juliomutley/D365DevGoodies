# Restore-DbSnapshot.ps1

Restores AxDB from its database snapshot.

## Description

Reverts `AxDB` on the local instance with `Restore-DbaDbSnapshot -Force`. Create the snapshot first with [New-DbSnapshot.ps1](New-DbSnapshot.md).

## Examples

```powershell
.\Restore-DbSnapshot.ps1
```

Reverts AxDB to its snapshot.

## Notes

Requires dbatools.
