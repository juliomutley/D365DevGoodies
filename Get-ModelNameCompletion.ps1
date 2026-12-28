<#
    .SYNOPSIS
        Tab-completion source for model-name parameters. Not meant to be run by hand.

    .DESCRIPTION
        Suggests the non-Microsoft package folders. Returns nothing instead of failing.
        Wire it up above the parameter:

            [ArgumentCompleter({ param($c, $p, $w, $a, $f) & "$PSScriptRoot\Get-ModelNameCompletion.ps1" -WordToComplete $w })]

    .PARAMETER WordToComplete
        What has been typed so far; matched as a prefix.

    .PARAMETER PackagesLocalDirectory
        Directory to scan. If it does not exist, d365fo.tools is asked for the path (slow).

    .EXAMPLE
        PS C:\> .\Get-ModelNameCompletion.ps1 -WordToComplete "VFF"

        Returns the suggestions for "VFF", to test the completion.

    .LINK
        https://github.com/juliomutley/D365DevGoodies/blob/main/docs/Get-ModelNameCompletion.md
#>
param(
    [string]$WordToComplete = '',
    [string]$PackagesLocalDirectory = 'K:\AosService\PackagesLocalDirectory'
)

try {
    # Completion must stay silent.
    $ErrorActionPreference = 'Stop'
    $WarningPreference = 'SilentlyContinue'
    $ProgressPreference = 'SilentlyContinue'

    # Tab was pressed after an opening quote: match on the bare text.
    $prefix = $WordToComplete.Trim('"', "'")

    if (-not (Test-Path -LiteralPath $PackagesLocalDirectory)) {
        $PackagesLocalDirectory = (Get-D365EnvironmentSettings).Common.BinDir
    }

    Get-ChildItem -LiteralPath $PackagesLocalDirectory -Directory |
        Where-Object { $_.Name -like ([WildcardPattern]::Escape($prefix) + '*') } |
        Where-Object {
            foreach ($descriptor in Get-ChildItem -Path "$($_.FullName)\Descriptor\*.xml" -File -ErrorAction Ignore) {
                # One unreadable descriptor must not cost the whole list.
                try { $xml = [xml](Get-Content -LiteralPath $descriptor.FullName -Raw) } catch { continue }
                if ($xml.AxModelInfo -and $xml.AxModelInfo.Publisher -notlike 'Microsoft*') { $true; break }
            }
        } |
        Sort-Object Name |
        ForEach-Object {
            # Quote names with spaces or special characters so they paste back as one argument.
            $name = $_.Name
            $text = if ($name -match '^[\w.]+$') { $name } else { "'" + ($name -replace "'", "''") + "'" }
            [System.Management.Automation.CompletionResult]::new($text, $name, 'ParameterValue', $name)
        }
}
catch {
    # Deliberately empty - see .DESCRIPTION.
}
