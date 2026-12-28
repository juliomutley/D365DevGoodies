<#
    .SYNOPSIS
        Tab-completion source for database-name parameters. Not meant to be run by hand.

    .DESCRIPTION
        Suggests the databases on the instance. Returns nothing instead of failing.
        Wire it up above the parameter:

            [ArgumentCompleter({ param($c, $p, $w, $a, $f) & "$PSScriptRoot\Get-DbNameCompletion.ps1" -WordToComplete $w -BoundParameters $f })]

    .PARAMETER WordToComplete
        What has been typed so far; matched as a prefix.

    .PARAMETER BoundParameters
        The caller's bound parameters; a typed -SqlInstance is used from here.

    .PARAMETER SqlInstance
        Instance to query otherwise. Default: '.'.

    .PARAMETER IncludeSystem
        Also offers the system databases.

    .EXAMPLE
        PS C:\> .\Get-DbNameCompletion.ps1 -WordToComplete "Ax"

        Returns the suggestions for "Ax", to test the completion.

    .LINK
        https://github.com/juliomutley/D365DevGoodies/blob/main/docs/Get-DbNameCompletion.md
#>
param(
    [string]$WordToComplete = '',
    [System.Collections.IDictionary]$BoundParameters,
    [string]$SqlInstance = '.',
    [switch]$IncludeSystem
)

try {
    if ($BoundParameters -and $BoundParameters['SqlInstance']) {
        $SqlInstance = [string]$BoundParameters['SqlInstance']
    }

    # Tab was pressed after an opening quote: match on the bare text.
    $prefix = $WordToComplete.Trim('"', "'")

    # Completion must stay silent, so every dbatools stream is muted.
    $ErrorActionPreference = 'Stop'
    $WarningPreference = 'SilentlyContinue'
    $ProgressPreference = 'SilentlyContinue'

    if (-not (Get-Command Get-DbaDatabase -ErrorAction SilentlyContinue)) {
        Import-Module dbatools -ErrorAction Stop
    }

    # A fresh dev box has no trusted cert for the engine; without this the first Tab fails.
    Set-DbatoolsConfig -FullName 'sql.connection.trustcert' -Value $true

    $databases = if ($IncludeSystem) {
        Get-DbaDatabase -SqlInstance $SqlInstance -EnableException
    }
    else {
        Get-DbaDatabase -SqlInstance $SqlInstance -ExcludeSystem -EnableException
    }

    $databases.Name |
        Where-Object { $_ -like ([WildcardPattern]::Escape($prefix) + '*') } |
        Sort-Object |
        ForEach-Object {
            # Quote names with spaces or special characters so they paste back as one argument.
            $text = if ($_ -match '^[\w.]+$') { $_ } else { "'" + ($_ -replace "'", "''") + "'" }
            [System.Management.Automation.CompletionResult]::new($text, $_, 'ParameterValue', $_)
        }
}
catch {
    # Deliberately empty - see .DESCRIPTION.
}
