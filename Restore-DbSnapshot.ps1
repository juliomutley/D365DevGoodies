<#
    .SYNOPSIS
        Restores AxDB from its database snapshot.

    .DESCRIPTION
        DESTRUCTIVE: discards every change made since the snapshot and closes open connections.

    .EXAMPLE
        PS C:\> .\Restore-DbSnapshot.ps1

        Reverts AxDB to its snapshot.

    .NOTES
        Requires dbatools.

    .LINK
        https://github.com/juliomutley/D365DevGoodies/blob/main/docs/Restore-DbSnapshot.md
#>

Set-DbatoolsConfig -FullName 'sql.connection.trustcert' -Value $true -Register
Restore-DbaDbSnapshot -SqlInstance . -Database AxDB -Force