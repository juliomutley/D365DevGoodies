<#
    .SYNOPSIS
        Functions that stop and start IIS Express and the AOSService app pool.

    .DESCRIPTION
        Dot-source it: . "$PSScriptRoot\D365WebHost.ps1"
        Every function does nothing when its host is not running. The app pool calls need elevation.

    .EXAMPLE
        PS C:\> . .\D365WebHost.ps1; Stop-D365WebHost

        Loads the functions, then stops IIS Express and the AOS app pool.

    .LINK
        https://github.com/juliomutley/D365DevGoodies/blob/main/docs/D365WebHost.md
#>

#Requires -PSEdition Desktop

$script:AppCmdPath = Join-Path $env:windir 'System32\inetsrv\appcmd.exe'
$script:AosAppPoolName = 'AOSService'

function Stop-D365IISExpress {
    $IISExpressProcesses = @(Get-Process -Name iisexpress -ErrorAction Ignore)

    if ($IISExpressProcesses.Count -gt 0) {
        Write-Host "Stopping IIS Express (process $($IISExpressProcesses.Id -join ', '))..."
        $IISExpressProcesses | Stop-Process -Force -ErrorAction Ignore
        $IISExpressProcesses | Wait-Process -Timeout 30 -ErrorAction Ignore
    }
}

function Stop-D365AosAppPool {
    # appcmd needs the Windows Process Activation Service; with it stopped there is no w3wp to end
    $IsAppPoolHostRunning = (Get-Service -Name WAS -ErrorAction Ignore).Status -eq 'Running'

    if ($IsAppPoolHostRunning) {
        Write-Host "Stopping app pool $script:AosAppPoolName..."
        & $script:AppCmdPath stop apppool "/apppool.name:$script:AosAppPoolName" | Out-Null
    }
}

function Start-D365AosAppPool {
    $IsAppPoolHostRunning = (Get-Service -Name WAS -ErrorAction Ignore).Status -eq 'Running'

    if ($IsAppPoolHostRunning) {
        Write-Host "Starting app pool $script:AosAppPoolName..."
        & $script:AppCmdPath start apppool "/apppool.name:$script:AosAppPoolName" | Out-Null
    }
}

function Stop-D365WebHost {
    Stop-D365IISExpress
    Stop-D365AosAppPool
}

function Start-D365WebHost {
    Start-D365AosAppPool
}
