# Add-TlsCipherSuite.ps1

Adds the TLS cipher suites that Windows Update and PSGallery need.

## Description

Fixes Windows Update error `0x80072efe` and PowerShell modules that can no longer be installed. Adds these suites to the SSL cipher policy in the registry, if missing:

- `TLS_ECDHE_ECDSA_WITH_AES_256_GCM_SHA384`
- `TLS_ECDHE_ECDSA_WITH_AES_256_GCM_SHA256`

Original script by @batetech. See the [Microsoft article](https://learn.microsoft.com/en-us/troubleshoot/windows-client/installing-updates-features-roles/troubleshoot-windows-update-error-0x80072efe-with-cipher-suite-configuration), the [d365fo.tools issue](https://github.com/d365collaborative/d365fo.tools/issues/874) and the [gist](https://gist.github.com/FH-Inway/193a2819c2682e203496ae7d44baecdb).

## Examples

```powershell
.\Add-TlsCipherSuite.ps1
```

Adds the missing cipher suites.

## Notes

Run it elevated in Windows PowerShell 5.1 (see [Running the scripts](README.md#running-the-scripts)).
