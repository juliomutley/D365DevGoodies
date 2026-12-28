# Get-DbNameCompletion.ps1

Tab-completion source for database-name parameters.

## Description

Returns the user databases on a SQL Server instance as CompletionResult objects.
Not meant to be run by hand: other scripts attach it to a parameter so that
pressing Tab lists the real databases.

Wire it up in the consuming script's param block:

```powershell
param(
    [ArgumentCompleter({ param($c, $p, $w, $a, $f) & "$PSScriptRoot\Get-DbNameCompletion.ps1" -WordToComplete $w -BoundParameters $f })]
    [string]$DatabaseName = 'AxDb'
)
```

This is the single place that knows how to list databases - change it here, never in
a caller. Completion only suggests; it does not restrict what can be typed.

Never throws: with no dbatools or no reachable SQL Server it returns nothing, so
Tab simply falls back to file-name completion instead of printing an error mid-line.

## Parameters

### -WordToComplete

`string`, optional, default `''`

What has been typed so far. Matched as a prefix, case-insensitively.

### -BoundParameters

`IDictionary`, optional

The caller's $fakeBoundParameters. When the user has already typed -SqlInstance
that instance is queried; otherwise the local default instance ('.').

### -SqlInstance

`string`, optional, default `'.'`

Instance to query when BoundParameters carries no SqlInstance. Defaults to '.'.

### -IncludeSystem

`switch`, optional

Also offer master, model, msdb and tempdb.

## Examples

```powershell
.\Get-DbNameCompletion.ps1 -WordToComplete "Ax"
```

Returns the suggestions for "Ax", to test the completion.
