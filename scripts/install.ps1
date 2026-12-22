# SPDX-License-Identifier: MIT
#Requires -Version 5.1

<#
.SYNOPSIS
    Downloads the latest Messy Bun installer for Windows, checks it and starts it.
.DESCRIPTION
    The script asks GitHub for the latest release and downloads its installer. The installer
    starts only when its SHA-256 hash is the same as the hash in the release and the hash that
    GitHub calculated. The script needs no administrator rights. It changes no Windows
    security setting.
.PARAMETER Directory
    The folder for the download. The script creates it if it does not exist.
.PARAMETER DownloadOnly
    Downloads and checks the installer, but does not start it. The file stays in the folder.
.EXAMPLE
    powershell -ExecutionPolicy Bypass -File .\install.ps1
.EXAMPLE
    powershell -ExecutionPolicy Bypass -File .\install.ps1 -DownloadOnly
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    [ValidateNotNullOrEmpty()]
    [string]$Directory = (Join-Path $env:LOCALAPPDATA 'MessyBunSetup'),
    [switch]$DownloadOnly
)
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
# Windows PowerShell downloads large files slowly when it draws the progress bar.
$ProgressPreference = 'SilentlyContinue'
# Windows PowerShell cannot find these modules by name when PowerShell 7 starts it.
foreach ($module in 'Microsoft.PowerShell.Utility', 'Microsoft.PowerShell.Security') {
    Import-Module (Join-Path $PSHOME "Modules/$module")
}

$Repository = 'AhmaadKaleeem/messy-bun-account-switcher'
$AssetName = 'MessyBun-Setup.exe'
$ReleasePage = "https://github.com/$Repository/releases"

# 1. Check the computer.
if ($env:OS -ne 'Windows_NT' -or -not [Environment]::Is64BitOperatingSystem) {
    throw 'Messy Bun needs 64-bit Windows.'
}
if ([Environment]::OSVersion.Version.Build -lt 22000) {
    Write-Warning 'Messy Bun is made for Windows 11. It is not tested on this version of Windows.'
}

# 2. Find the latest release. GitHub leaves out drafts and prereleases.
try {
    $release = Invoke-RestMethod -Uri "https://api.github.com/repos/$Repository/releases/latest" -UseBasicParsing
} catch {
    throw "GitHub did not give the latest release: $($_.Exception.Message) Try again later, or download the installer from $ReleasePage"
}
$installerAsset = $release.assets | Where-Object { $_.name -eq $AssetName }
$checksumAsset = $release.assets | Where-Object { $_.name -eq "$AssetName.sha256" }
if (-not $installerAsset -or -not $checksumAsset) {
    throw "Release $($release.tag_name) has no $AssetName with a .sha256 file. See $ReleasePage"
}
if (-not $PSCmdlet.ShouldProcess("$AssetName $($release.tag_name)", "Download to $Directory")) {
    return
}

# 3. Download and check. If a check fails, the script deletes the file and never starts it.
New-Item -ItemType Directory -Path $Directory -Force | Out-Null
$installer = Join-Path $Directory $AssetName
$checksumFile = "$installer.sha256"
$isVerified = $false
try {
    Invoke-WebRequest -Uri $checksumAsset.browser_download_url -OutFile $checksumFile -UseBasicParsing
    if ((Get-Content -LiteralPath $checksumFile -Raw) -notmatch '^\s*([a-fA-F0-9]{64})\b') {
        throw "$AssetName.sha256 has no SHA-256 hash."
    }
    $publishedHash = $Matches[1]

    Write-Output "Downloading Messy Bun $($release.tag_name)"
    Invoke-WebRequest -Uri $installerAsset.browser_download_url -OutFile $installer -UseBasicParsing
    $actualHash = (Get-FileHash -LiteralPath $installer -Algorithm SHA256).Hash
    if ($actualHash -ne $publishedHash -or "sha256:$actualHash" -ne $installerAsset.digest) {
        throw "The SHA-256 hash is wrong. The file has $actualHash. The release has $publishedHash. GitHub has $($installerAsset.digest)."
    }
    Write-Output "SHA-256 is correct: $actualHash"

    $signature = Get-AuthenticodeSignature -LiteralPath $installer
    if ($signature.Status -eq 'NotSigned') {
        Write-Warning 'This installer is not code signed. The hash shows only that it is the file in the GitHub release.'
    } elseif ($signature.Status -ne 'Valid') {
        throw "The code signature is not valid: $($signature.Status)."
    } else {
        Write-Output "Signed by $($signature.SignerCertificate.Subject)"
    }
    $isVerified = $true
} finally {
    Remove-Item -LiteralPath $checksumFile -ErrorAction SilentlyContinue
    if (-not $isVerified) {
        Remove-Item -LiteralPath $installer -ErrorAction SilentlyContinue
    }
}

# 4. Start the installer, then delete the download.
if ($DownloadOnly) {
    Write-Output "Saved to $installer"
    return
}
$process = Start-Process -FilePath $installer -PassThru
# "Start-Process -Wait" would also wait for the app that the installer can open.
$null = $process.Handle
$process.WaitForExit()
Remove-Item -LiteralPath $installer -ErrorAction SilentlyContinue
if ($process.ExitCode -ne 0) {
    throw "The installer stopped with code $($process.ExitCode)."
}
Write-Output 'Messy Bun is installed. Open it from the Start menu.'
