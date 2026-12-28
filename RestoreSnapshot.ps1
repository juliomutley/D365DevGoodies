<#
    .SYNOPSIS
        Restores AxDB from its database snapshot.

    .DESCRIPTION
        DESTRUCTIVE: discards every change made since the snapshot and closes open connections.

    .EXAMPLE
        PS C:\> .\RestoreSnapshot.ps1

        Reverts AxDB to its snapshot.

    .NOTES
        Requires dbatools.

    .LINK
        https://github.com/juliomutley/D365DevGoodies/blob/main/docs/RestoreSnapshot.md
#>

Set-DbatoolsConfig -FullName 'sql.connection.trustcert' -Value $true -Register
Restore-DbaDbSnapshot -SqlInstance . -Database AxDB -Force