# Get-BacpacModelHash.ps1

Defines a function that calculates the SHA-256 hash of a bacpac model.xml.

## Description

The file only defines the function; running it directly does nothing. `Get-BacpacModelHash` takes one required parameter, `-modelXmlPath`, and returns the hash as an uppercase hexadecimal string. Pass a full path, since .NET resolves relative paths against the process folder.

Use it after editing `model.xml`, to update the checksum in the `Origin.xml` of the bacpac.

## Examples

```powershell
. .\Get-BacpacModelHash.ps1; Get-BacpacModelHash -modelXmlPath "D:\Temp\model.xml"
```

Prints and returns the hash of the file.
