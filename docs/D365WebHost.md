# D365WebHost.ps1

Functions that stop and start the web hosts of a D365 F&O development box: IIS Express and the AOSService app pool (the w3wp worker process).

## Description

Meant to be dot-sourced, so the callers share one copy of these steps:

```powershell
. "$PSScriptRoot\D365WebHost.ps1"
```

Both hosts keep the built assemblies and metadata of the models loaded, which locks the files a build
clears and leaves them serving the old build. Callers stop them first and, for the app pool, start it
again afterwards.

| Function | What it does |
| --- | --- |
| `Stop-D365IISExpress` | Stops IIS Express (the Dynamics365 app pool Visual Studio starts). There is no matching start: Visual Studio launches it again the next time the web application is run or debugged. |
| `Stop-D365AosAppPool` | Stops the AOSService app pool in IIS (ends its w3wp process). |
| `Start-D365AosAppPool` | Starts the AOSService app pool again. |
| `Stop-D365WebHost` | Both stops: IIS Express, then the AOS app pool. |
| `Start-D365WebHost` | Starts the AOS app pool only. |

Every function does nothing when its host is not running, so callers need no checks of their own, and
stopping twice is harmless.

## Examples

```powershell
. .\D365WebHost.ps1; Stop-D365WebHost
```

Loads the functions, then stops IIS Express and the AOS app pool.

## Notes

- Runs in Windows PowerShell 5.1 only; see [Running the scripts](README.md#running-the-scripts).

Needs administrator rights for the app pool calls (`appcmd.exe`). Defines functions only; dot-sourcing it
changes nothing.
