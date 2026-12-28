# Invoke-D365RefreshEntities.ps1

Triggers the Dynamics 365 Finance & Operations data entity list refresh by running the VFFDevEntityListRefresh class through SysClassRunner.

## Description

Opens `<D365 URL>/?mi=SysClassRunner&cls=VFFDevEntityListRefresh` in the default browser. The class
(VFFDevTools model) does the same work as the "Refresh entity list" button on the Data management
framework parameters form, but synchronously in that browser session. The script returns as soon as
the browser is launched; keep the tab open until the page reports completion.

Requires an interactive, signed-in browser session to the environment, and the VFFDevTools model
to be deployed and built.

## Parameters

### -ClassName

`string`, optional, default `'VFFDevEntityListRefresh'`

Name of the class to run. It needs a `main(Args)` method. Defaults to VFFDevEntityListRefresh.

### -Url

`string`, optional

Base URL of the D365 environment. Defaults to the local environment's URL from `Get-D365Url`
(d365fo.tools).

## Examples

```powershell
.\Invoke-D365RefreshEntities.ps1
```

```powershell
.\Invoke-D365RefreshEntities.ps1 -Url 'https://myenv.cloud.onebox.dynamics.com'
```

## Notes

- Runs in Windows PowerShell 5.1 only; see [Running the scripts](README.md#running-the-scripts).
