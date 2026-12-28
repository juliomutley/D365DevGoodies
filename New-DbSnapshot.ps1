<#
    .SYNOPSIS
        Creates a database snapshot of AxDB.

    .DESCRIPTION
        Run Restore-DbSnapshot.ps1 to go back to it.

    .EXAMPLE
        PS C:\> .\New-DbSnapshot.ps1

        Creates the snapshot.

    .NOTES
        Requires dbatools.

    .LINK
        https://github.com/juliomutley/D365DevGoodies/blob/main/docs/New-DbSnapshot.md
#>

Set-DbatoolsConfig -FullName 'sql.connection.trustcert' -Value $true -Register
New-DbaDbSnapshot -SqlInstance . -Database AxDB