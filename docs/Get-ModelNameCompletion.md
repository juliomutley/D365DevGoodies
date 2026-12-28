# Get-ModelNameCompletion.ps1

Tab-completion source for model-name parameters.

## Description

Returns the non-Microsoft packages in the packages local directory as CompletionResult objects. Not meant to be run by hand; attach it to a parameter:

```powershell
param(
    [ArgumentCompleter({ param($c, $p, $w, $a, $f) & "$PSScriptRoot\Get-ModelNameCompletion.ps1" -WordToComplete $w })]
    [string]$Model
)
```

Names are package folder names. A package is listed when any of its `Descriptor\*.xml` files has a publisher that does not start with "Microsoft". Customization is deliberately not checked, unlike in `Export-ModelConfig.ps1`: a locked package of our own, such as a test model, is still something to compile.

Completion only suggests; a Microsoft package can still be typed by hand. The script never throws: when the directory cannot be found it returns nothing.

## Parameters

### -WordToComplete

`string`, optional, default `''`

What has been typed so far. Matched as a prefix, case-insensitively.

### -PackagesLocalDirectory

`string`, optional, default `'K:\AosService\PackagesLocalDirectory'`

Directory to scan. Only when it does not exist is d365fo.tools asked for the path, since loading it takes several seconds.

## Examples

```powershell
.\Get-ModelNameCompletion.ps1 -WordToComplete "VFF"
```

Returns the suggestions for "VFF", to test the completion.
