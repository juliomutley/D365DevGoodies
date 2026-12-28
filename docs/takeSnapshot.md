# takeSnapshot.ps1

Creates a database snapshot of AxDB.

## Description

Runs `New-DbaDbSnapshot` for `AxDB` on the local instance. The snapshot grows as the database changes, so drop it when you no longer need it. To go back to it, use [RestoreSnapshot.ps1](RestoreSnapshot.md).

## Examples

```powershell
.\takeSnapshot.ps1
```

Creates the snapshot.

## Notes

Requires dbatools.
