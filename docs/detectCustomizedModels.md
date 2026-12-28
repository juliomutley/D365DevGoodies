# detectCustomizedModels.ps1

Lists the customizable, non-Microsoft models on disk.

## Description

Reads every `Descriptor\*.xml` under `K:\AOSService\PackagesLocalDirectory` (hardcoded) and prints the models with `Customization = Allow` and a publisher other than "Microsoft Corporation".

It only prints. To write the result to `models.json`, use [Export-ModelConfig.ps1](Export-ModelConfig.md).

## Examples

```powershell
.\detectCustomizedModels.ps1
```

Prints the name of each customizable model.
