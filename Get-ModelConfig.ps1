<#
    .SYNOPSIS
        Reads the model lists from models.json.

    .DESCRIPTION
        Returns ModelsToBuild and ModelsToUndoChanges. If the file is missing, creates it from the template and
        throws, so that you fill in real names first.

    .PARAMETER Path
        File to read. Default: models.json beside this script.

    .EXAMPLE
        PS C:\> (& .\Get-ModelConfig.ps1).ModelsToBuild

        Returns the packages to compile.

    .LINK
        https://github.com/juliomutley/D365DevGoodies/blob/main/docs/Get-ModelConfig.md
#>

[CmdletBinding()]
param(
    [Parameter(Mandatory = $false)]
    [string] $Path = (Join-Path $PSScriptRoot 'models.json')
)

$TemplatePath = Join-Path $PSScriptRoot 'models.template.json'

if (-not (Test-Path -LiteralPath $Path)) {
    if (-not (Test-Path -LiteralPath $TemplatePath)) {
        throw "Model config '$Path' not found, and no template to seed it from at '$TemplatePath'."
    }

    Copy-Item -LiteralPath $TemplatePath -Destination $Path
    throw ("Model config '$Path' was missing, so it has been seeded from the template. " +
        "It still holds placeholder model names -- edit it, or run Export-ModelConfig.ps1 to " +
        "generate it from the packages local directory, then re-run.")
}

try {
    $Config = Get-Content -LiteralPath $Path -Raw -ErrorAction Stop | ConvertFrom-Json -ErrorAction Stop
}
catch {
    throw "Model config '$Path' is not valid JSON: $($_.Exception.Message)"
}

if ($null -eq $Config) {
    throw "Model config '$Path' is empty."
}

# Validate both keys up front so a typo surfaces here rather than as an empty loop three hours in.
$Validated = @{}
foreach ($Key in 'ModelsToBuild', 'ModelsToUndoChanges') {
    if ($null -eq $Config.PSObject.Properties[$Key]) {
        throw "Model config '$Path' is missing the required key '$Key'."
    }

    # @() keeps a single-element JSON array an array; without it the value unrolls to a bare
    # string and the callers' ForEach-Object would iterate its characters.
    $Values = @($Config.$Key)

    if ($Values.Count -eq 0) {
        throw "Model config '$Path' has an empty '$Key'. List at least one package folder name."
    }

    if ($Values | Where-Object { [string]::IsNullOrWhiteSpace($_) }) {
        throw "Model config '$Path' has a blank entry in '$Key'."
    }

    $Validated[$Key] = [string[]] $Values
}

[pscustomobject] @{
    ModelsToBuild       = $Validated['ModelsToBuild']
    ModelsToUndoChanges = $Validated['ModelsToUndoChanges']
}
