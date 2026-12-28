# ReadXppProject.ps1

Moves the files of an X++ project to another folder.

## Description

Reads the `Content` entries of the project file and moves each file to `$destinationDirectory`. That variable is never defined, so the script does not work until you set it.

The new paths are updated in memory only: the project file itself is not saved.

## Parameters

### -ProjectFile

`string`, required

Path of the project file.

## Examples

```powershell
.\ReadXppProject.ps1 -ProjectFile "D:\MyProject\MyProject.rnrproj"
```

Moves the files listed in the project.
