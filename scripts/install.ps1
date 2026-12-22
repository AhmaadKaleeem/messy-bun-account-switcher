# SPDX-License-Identifier: MIT
#Requires -Version 5.1

<#
.SYNOPSIS
    Downloads the Messy Bun installer for Windows, checks its SHA-256 hash and starts it.
.DESCRIPTION
    The version and the hash are fixed in this file. The installer starts only when the
    downloaded file has that hash. The script needs no administrator rights.
.PARAMETER Directory
    The folder for the installer. The script creates it if it does not exist.
.PARAMETER DownloadOnly
    Downloads and checks the installer, but does not start it.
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

# Change these two lines for each release. Take the hash from the release notes.
$Version = 'v0.1.0-beta.1'
$ExpectedHash = '54B8C2B82D3C6D67FAF81F621332A7198EC612BA9DA85D7FCBEEAE6A4F336AC0'

$AssetName = 'MessyBun-Setup.exe'
$Url = "https://github.com/AhmaadKaleeem/messy-bun-account-switcher/releases/download/$Version/$AssetName"

# 1. Check the computer.
if ($env:OS -ne 'Windows_NT' -or -not [Environment]::Is64BitOperatingSystem) {
    throw 'Messy Bun needs 64-bit Windows.'
}
if ([Environment]::OSVersion.Version.Build -lt 22000) {
    Write-Warning 'Messy Bun is made for Windows 11. It is not tested on this version of Windows.'
}
if ($ExpectedHash -notmatch '^[a-fA-F0-9]{64}$') {
    throw "Messy Bun $Version is not published yet. See https://github.com/AhmaadKaleeem/messy-bun-account-switcher/releases"
}

# 2. Download the installer.
if (-not $PSCmdlet.ShouldProcess($Url, "Download to $Directory")) {
    return
}
New-Item -ItemType Directory -Path $Directory -Force | Out-Null
$installer = Join-Path $Directory $AssetName
Invoke-WebRequest -Uri $Url -OutFile $installer -UseBasicParsing

# 3. Check the hash. A file with a different hash is deleted and never starts.
$actualHash = (Get-FileHash -LiteralPath $installer -Algorithm SHA256).Hash
if ($actualHash -ne $ExpectedHash) {
    Remove-Item -LiteralPath $installer
    throw "The SHA-256 hash is wrong. Expected $ExpectedHash but got $actualHash. The file was deleted."
}
Write-Output "SHA-256 is correct: $actualHash"

# 4. Say if the installer has no code signature. The hash does not replace a signature.
if ((Get-AuthenticodeSignature -LiteralPath $installer).Status -ne 'Valid') {
    Write-Warning 'This installer is not code signed. The hash shows that it is the released file.'
}

# 5. Start the installer.
if ($DownloadOnly) {
    Write-Output "Saved to $installer"
    return
}
$process = Start-Process -FilePath $installer -Wait -PassThru
if ($process.ExitCode -ne 0) {
    throw "The installer stopped with code $($process.ExitCode)."
}
