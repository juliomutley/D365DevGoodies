# Invoke-D365ModelCompile.ps1

Cleans, generates labels for, compiles and best-practice-checks a single Dynamics 365 Finance & Operations model.

## Description

The compile recipe used by the orchestrators, in one place. For the model given, it:

  1. Truncates the disposable user-data tables, if -ResetUserData is given.
  2. Clears the previous build output: stale logs at the model root, built assemblies, metadata
     descriptors and X++ intermediate files under `bin`, and the generated `XppMetadata` tree.
  3. Generates labels.
  4. Compiles with cross-reference generation.
  5. Runs the best-practice check, unless -SkipBestPractice is given.

Both compilation steps are checked for errors via the non-empty error logs left in the model
directory: label errors (`.labelc.err`) print to the console, compiler errors (`.xppc.err.xml`)
open in VS Code. On either failure the script sounds an alert and throws, so a caller looping over
several models stops on the first bad one -- `exit` would only end this script and let the caller
carry on.

Windows Defender real-time monitoring is disabled for the duration by default, since on-access
scanning slows compilation considerably, and restored in a `finally` -- so a failed build does not
leave the machine unprotected. Only what this script switched off is switched back on: when monitoring is
already off on entry (a caller that toggles it once around a whole run), it is left off and not re-enabled
afterwards, so such a caller needs no opt-out.

A running IIS Express and the AOSService app pool are stopped before the clean-up and the app pool is started
again afterwards (see -RestartWebHost). Beyond that, the Defender toggle and the optional user-data reset it does nothing
environmental: no elevation check, no service stop/start, no `Set-Location`, no pause-for-keypress. Those belong to whoever
calls it.

## Parameters

### -Model

`string`, required

Name of the D365 model (the package folder name under the packages local directory). Mandatory. Tab-completes the
non-Microsoft packages on disk; any other package name can still be typed.

### -ResetUserData

`switch`, optional

Truncates the disposable user-data tables (`formRunConfiguration`, `SysLastValue`, `SysUserLog`,
`sysPersonalization`) in the local `AxDb` before compiling, clearing stale personalization and
last-value data that can survive a metadata change. Delegates to `Reset-D365UserData.ps1`, which
owns the table list.

Defaults off because `truncate table` is unrecoverable. Note it runs per model: a caller looping
over several models should call `Reset-D365UserData.ps1` once itself instead of passing this.

### -DisableDefender

`switch`, optional, default `$true`

Disables Windows Defender real-time monitoring for the duration of the compile and restores it on
the way out, including on the throw taken when compilation fails. Defaults on -- on-access scanning
costs more than the toggle.

Monitoring that is already off on entry is left alone and stays off, so a caller that disabled it around a
longer run does not have it re-enabled after the first model. Pass -DisableDefender:$false only to skip
the toggle altogether (monitoring is then left exactly as it is). Needs administrator rights when on.

### -ShowElapsedTime

`switch`, optional, default `$true`

Prints the elapsed time of the compile, the best-practice check and the model as a whole. Defaults
on. Pass -ShowElapsedTime:$false to keep the output to progress banners only.

### -SkipBestPractice

`switch`, optional

Skips the best-practice check after a successful compile. Defaults off -- the check is part of the
normal build.

### -RestartWebHost

`switch`, optional, default `$true`

Stops IIS Express and the AOSService app pool (w3wp) before the build clears the model output, and
starts the app pool again afterwards (also after a failed build). IIS Express is not restarted: Visual
Studio starts it when needed. Both keep the built assemblies loaded, so without this they lock the files
being cleared and serve the old build. Defaults on. A host that is not running is left alone. Uses the
functions in D365WebHost.ps1. Pass -RestartWebHost:$false to leave them alone, for example when a caller
stops the hosts once around a whole run (both orchestrators do). Needs administrator rights for the app pool.

## Examples

```powershell
.\Invoke-D365ModelCompile.ps1 -Model "VFF"
```

```powershell
.\Invoke-D365ModelCompile.ps1 -Model "VFF" -SkipBestPractice
```

Clean, labels and compile only.

```powershell
.\Invoke-D365ModelCompile.ps1 -Model "VFF" -ResetUserData
```

Purge saved form setups and personalisations first.

```powershell
$Models | ForEach-Object { & "$PSScriptRoot\Invoke-D365ModelCompile.ps1" -Model $_ -RestartWebHost:$false }
```

How the orchestrators call it: they stop the web hosts and toggle Defender once around the whole run, so each model finds
monitoring already off and leaves it that way. Wrap the loop in try/catch -- a label or compilation error throws.

## Notes

- Runs in Windows PowerShell 5.1 only; see [Running the scripts](README.md#running-the-scripts).
- Requires d365fo.tools, plus dbatools when -ResetUserData is used; `code` must be on PATH (VSCode)
  for the compiler error log to open.
- Must run elevated in practice, since the D365 module directories are not user-writable, and
  -DisableDefender needs administrator rights.
- Services one model only; does not stop/start D365 services or sync the database.
