# RestoreSnapshot.ps1

Restores AxDB from its database snapshot.

## Description

Reverts `AxDB` on the local instance with `Restore-DbaDbSnapshot -Force`. Create the snapshot first with [takeSnapshot.ps1](takeSnapshot.md).

## Examples

```powershell
.\RestoreSnapshot.ps1
```

Reverts AxDB to its snapshot.

## Notes

Requires dbatools.
