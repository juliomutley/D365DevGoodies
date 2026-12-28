<#
    .SYNOPSIS
        Defines a function that calculates the SHA-256 hash of a bacpac model.xml.

    .DESCRIPTION
        Dot-source it, then call Get-BacpacModelHash with -modelXmlPath.

    .EXAMPLE
        PS C:\> . .\Get-BacpacModelHash.ps1; Get-BacpacModelHash -modelXmlPath "D:\Temp\model.xml"

        Prints and returns the hash of the file.

    .LINK
        https://github.com/juliomutley/D365DevGoodies/blob/main/docs/Get-BacpacModelHash.md
#>


function Get-BacpacModelHash {
    param (
        [Parameter(Mandatory=$true)]
        [string]$modelXmlPath
    )

    $hasher = [System.Security.Cryptography.HashAlgorithm]::Create("System.Security.Cryptography.SHA256CryptoServiceProvider")

    $fileStream = New-Object System.IO.FileStream -ArgumentList @($modelXmlPath, [System.IO.FileMode]::Open)

    $hash = $hasher.ComputeHash($fileStream)

    $hashString = ""

    foreach ($b in $hash) { $hashString += $b.ToString("X2") }

    $fileStream.Close()

    write-host "Hash: $hashString"

    return $hashString
}