<#
    .SYNOPSIS
        Finds an MSI-installed application by name and uninstalls it after confirmation.

    .PARAMETER SoftwareName
        Full or partial name.

    .EXAMPLE
        PS C:\> .\Remove-WindowsApp.ps1 -SoftwareName "Example Software"

        Finds "Example Software" and, after confirmation, uninstalls it.

    .LINK
        https://github.com/juliomutley/D365DevGoodies/blob/main/docs/Remove-WindowsApp.md
#>

param (
    [Parameter(Mandatory = $true)]
    [string]$SoftwareName
)

# Search for matching application
$app = Get-WmiObject -Class Win32_Product | Where-Object {
    $_.Name -match $SoftwareName
}

if ($app) {
    Write-Host "Found application: $($app.Name)" -ForegroundColor Green
    $confirm = Read-Host "Are you sure you want to uninstall this application? (Y/N)"
    
    if ($confirm -eq 'Y') {
        Write-Host "Uninstalling $($app.Name)..."
        $app.Uninstall()
        Write-Host "Uninstallation complete." -ForegroundColor Cyan
    } else {
        Write-Host "Uninstallation cancelled by user." -ForegroundColor Yellow
    }
} else {
    Write-Host "No application found matching '$SoftwareName'." -ForegroundColor Red
}
