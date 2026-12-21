# SPDX-License-Identifier: MIT
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory)][ValidatePattern('^v[0-9]+\.[0-9]+\.[0-9]+$')][string]$Version,
    [Parameter(Mandatory)][ValidatePattern('^[a-fA-F0-9]{40}$')][string]$SignerThumbprint,
    [switch]$Install
)
$ErrorActionPreference = 'Stop'
$asset = 'MessyBun-Setup.exe'
$baseUrl = "https://github.com/AhmaadKaleeem/messy-bun-releases/releases/download/$Version"
$staging = Join-Path ([IO.Path]::GetTempPath()) ("messy-bun-" + [guid]::NewGuid())
New-Item -ItemType Directory -Path $staging | Out-Null
$installer = Join-Path $staging $asset
$checksum = Join-Path $staging "$asset.sha256"
Invoke-WebRequest -Uri "$baseUrl/$asset" -OutFile $installer
Invoke-WebRequest -Uri "$baseUrl/$asset.sha256" -OutFile $checksum
$expected = (Get-Content -LiteralPath $checksum -Raw).Trim()
if ($expected -notmatch '^[a-fA-F0-9]{64}$' -or (Get-FileHash -Algorithm SHA256 -LiteralPath $installer).Hash -ne $expected) {
    throw 'Installer checksum verification failed.'
}
$signature = Get-AuthenticodeSignature -LiteralPath $installer
if ($signature.Status -ne 'Valid' -or $signature.SignerCertificate.Thumbprint -ne $SignerThumbprint) {
    throw 'Installer signature or signer verification failed.'
}
if ($Install -and $PSCmdlet.ShouldProcess($installer, 'Run verified installer')) {
    $process = Start-Process -FilePath $installer -Wait -PassThru
    if ($process.ExitCode -ne 0) { throw "Installer exited with code $($process.ExitCode)." }
}
$installer
