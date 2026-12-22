# SPDX-License-Identifier: MIT
#Requires -PSEdition Desktop
# Checks that install.ps1 refuses a bad release. A fake GitHub answers, so this test needs no network and installs nothing.
[Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSAvoidOverwritingBuiltInCmdlets', '', Justification = 'The fake GitHub replaces the web cmdlets.')]
param()
$ErrorActionPreference = 'Stop'
# Windows PowerShell cannot find these modules by name when PowerShell 7 starts it.
foreach ($module in 'Microsoft.PowerShell.Utility', 'Microsoft.PowerShell.Security') {
    Import-Module (Join-Path $PSHOME "Modules/$module")
}
$Failed = $false
$install = Join-Path $PSScriptRoot 'install.ps1'
$work = Join-Path $env:TEMP "install-test-$PID"
$target = Join-Path $work 'target'
New-Item -ItemType Directory -Path $work | Out-Null

# These functions replace the web cmdlets while install.ps1 runs.
function Invoke-RestMethod { $FakeRelease }
function Invoke-WebRequest($Uri, $OutFile, [switch]$UseBasicParsing) { Copy-Item -LiteralPath $FakeFiles[$Uri] -Destination $OutFile }

function Test-Install($Name, $InstallerFile, $ChecksumText, $Digest, $ExpectedError, [switch]$NoInstaller) {
    Set-Content -LiteralPath "$work\checksum" -Value $ChecksumText
    $script:FakeFiles = @{ 'fake:exe' = $InstallerFile; 'fake:sha' = "$work\checksum" }
    $assets = @([pscustomobject]@{ name = 'MessyBun-Setup.exe.sha256'; browser_download_url = 'fake:sha'; digest = 'sha256:0' })
    if (-not $NoInstaller) {
        $assets += [pscustomobject]@{ name = 'MessyBun-Setup.exe'; browser_download_url = 'fake:exe'; digest = $Digest }
    }
    $script:FakeRelease = [pscustomobject]@{ tag_name = 'v9.9.9'; assets = $assets }
    $message = ''
    try { & $install -Directory $target -DownloadOnly 3>$null | Out-Null } catch { $message = "$_" }
    $isSaved = Test-Path -LiteralPath "$target\MessyBun-Setup.exe"
    $isCorrect = if ($ExpectedError) { $message -match $ExpectedError -and -not $isSaved } else { -not $message -and $isSaved }
    if ($isCorrect) { Write-Output "ok: $Name" }
    else { Write-Output "FAILED: $Name. Error: '$message'. Installer kept: $isSaved"; $script:Failed = $true }
    Remove-Item -LiteralPath $target -Recurse -Force -ErrorAction SilentlyContinue
}

try {
    $plain = "$work\plain.exe"
    # Windows reports NotSigned only for a real program, so make a small one.
    Add-Type -TypeDefinition 'class Program { static void Main() { } }' -OutputAssembly $plain -OutputType ConsoleApplication
    $hash = (Get-FileHash -LiteralPath $plain -Algorithm SHA256).Hash.ToLower()
    $wrong = 'a' * 64
    Test-Install 'accepts a file with the published hash' $plain $hash "sha256:$hash"
    Test-Install 'accepts a hash line that also has a file name' $plain "$hash *MessyBun-Setup.exe" "sha256:$hash"
    Test-Install 'refuses a file when the checksum file does not match' $plain $wrong "sha256:$hash" 'hash is wrong'
    Test-Install 'refuses a file when the GitHub digest does not match' $plain $hash "sha256:$wrong" 'hash is wrong'
    Test-Install 'refuses a checksum file that is not a hash' $plain '<html>not found</html>' "sha256:$hash" 'no SHA-256 hash'
    Test-Install 'refuses a release that has no installer' $plain $hash "sha256:$hash" 'has no MessyBun-Setup.exe' -NoInstaller

    # Change one byte of a signed program. Its hash can be "published", but its signature is now broken.
    $signed = (Get-Command dotnet, gh, node -CommandType Application -ErrorAction SilentlyContinue |
        Where-Object { (Get-AuthenticodeSignature -LiteralPath $_.Source).Status -eq 'Valid' } | Select-Object -First 1).Source
    if (-not $signed) { throw 'This test needs one signed program: dotnet, gh or node.' }
    $bytes = [IO.File]::ReadAllBytes($signed)
    $middle = [int]($bytes.Length / 2)
    $bytes[$middle] = $bytes[$middle] -bxor 0xFF
    [IO.File]::WriteAllBytes("$work\tampered.exe", $bytes)
    $hash = (Get-FileHash -LiteralPath "$work\tampered.exe" -Algorithm SHA256).Hash
    Test-Install 'refuses a file with a broken signature' "$work\tampered.exe" $hash "sha256:$hash" 'signature is not valid'
} finally {
    Remove-Item -LiteralPath $work -Recurse -Force
}
if ($Failed) { exit 1 }
