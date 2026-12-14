# install.ps1 - One-line installer for bsdtar-win64-precompiled (Windows x64)
#
# Usage (PowerShell 5.1+ / PowerShell 7), run as Administrator:
#   irm https://raw.githubusercontent.com/kulkutie/bsdtar-win64-precompiled/main/install.ps1 | iex
#
# Installs the latest GitHub Release (or -Tag 3.8.11.0), verifies SHA256, then
# extracts the top-level folder's CONTENTS flat into C:\Tool\tar3 (no version
# subfolder: the 22 binaries + README.md sit directly in C:\Tool\tar3, and
# licenses\ sits one level below), and adds C:\Tool\tar3 to the system PATH.

param(
    [string]$Tag = "",
    [string]$InstallDir = "C:\Tool\tar3"
)

$ErrorActionPreference = "Stop"
$ProgressPreference    = "SilentlyContinue"
[Net.ServicePointManager]::SecurityProtocol =
    [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12

$Repo     = "kulkutie/bsdtar-win64-precompiled"
$ApiBase  = "https://api.github.com/repos/$Repo"
$Headers  = @{ "User-Agent" = "bsdtar-installer" }

function Fail([string]$Message) { throw $Message }

# 0) This layout writes to C:\Tool and the system (Machine) PATH, so elevation is required.
$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $isAdmin) {
    Fail "This installer writes to '$InstallDir' and the system (Machine) PATH, so it must run in an elevated PowerShell.`nRight-click Windows PowerShell -> 'Run as administrator', then run:`n  irm https://raw.githubusercontent.com/kulkutie/bsdtar-win64-precompiled/main/install.ps1 | iex"
}

# 1) Resolve the release (latest by default, or an explicit tag).
if ($Tag) {
    $release = Invoke-RestMethod -Uri "$ApiBase/releases/tags/$Tag" -Headers $Headers
} else {
    $release = Invoke-RestMethod -Uri "$ApiBase/releases/latest" -Headers $Headers
}
$Tag = $release.tag_name
Write-Host "==> Release: $Tag ($($release.name))"

# 2) Locate the four-part Windows x64 zip and its SHA256SUMS.txt.
$zipAsset  = $release.assets | Where-Object { $_.name -match '^bsdtar-\d+\.\d+\.\d+\.\d+-win64\.zip$' } | Select-Object -First 1
$sumsAsset = $release.assets | Where-Object { $_.name -eq 'SHA256SUMS.txt' } | Select-Object -First 1
if (-not $zipAsset)  { Fail "No four-part bsdtar-<x.x.x.x>-win64.zip asset found in release $Tag." }
if (-not $sumsAsset) { Fail "No SHA256SUMS.txt asset found in release $Tag." }

$work = Join-Path $env:TEMP ("bsdtar-install-" + [guid]::NewGuid().ToString("N"))
New-Item -ItemType Directory -Force -Path $work | Out-Null

try {
    $zipPath  = Join-Path $work $zipAsset.name
    $sumsPath = Join-Path $work "SHA256SUMS.txt"

    Write-Host "==> Downloading $($zipAsset.name) ..."
    Invoke-WebRequest -Uri $zipAsset.browser_download_url -OutFile $zipPath -Headers $Headers
    # Invoke-RestMethod returns the text as a string on both PS5.1 and PS7
    # (Invoke-WebRequest may return a byte array for text assets on PS7).
    $sumsText = Invoke-RestMethod -Uri $sumsAsset.browser_download_url -Headers $Headers
    Set-Content -Path $sumsPath -Value $sumsText -Encoding ascii

    # 3) Verify the zip against SHA256SUMS.txt.
    $expected = $null
    foreach ($line in (Get-Content $sumsPath)) {
        if ($line -match '^\s*([0-9a-fA-F]{64})\s+\*?(.+?)\s*$') {
            if ($Matches[2].Trim() -eq $zipAsset.name) {
                $expected = $Matches[1].ToLower()
            }
        }
    }
    if (-not $expected) { Fail "SHA256 for $($zipAsset.name) not found in SHA256SUMS.txt." }

    $actual = (Get-FileHash -Algorithm SHA256 -Path $zipPath).Hash.ToLower()
    if ($actual -ne $expected) {
        Fail "SHA256 mismatch.`n  expected: $expected`n  actual:   $actual"
    }
    Write-Host "==> SHA256 verified: $actual"

    # 4) Extract, then move the top-level folder's CONTENTS flat into the install dir.
    $extractDir = Join-Path $work "extract"
    Expand-Archive -Path $zipPath -DestinationPath $extractDir -Force
    $top = Get-ChildItem -Directory $extractDir | Select-Object -First 1
    if (-not $top) { Fail "Archive does not contain a top-level folder." }

    # Clean the target so a re-install cannot leave stale files or an old version shell.
    if (Test-Path $InstallDir) { Remove-Item -Recurse -Force $InstallDir }
    New-Item -ItemType Directory -Force -Path $InstallDir | Out-Null

    # Move the contents of the top-level folder (not the folder itself) into $InstallDir,
    # giving C:\Tool\tar3\bsdtar.exe ... and C:\Tool\tar3\licenses\ (no version subfolder).
    Get-ChildItem -Path $top.FullName -Force | Move-Item -Destination $InstallDir -Force

    # 5) Add the install directory to the system (Machine) PATH (idempotent).
    $machinePath = [Environment]::GetEnvironmentVariable("Path", "Machine")
    $parts = @($machinePath -split ';' | Where-Object { $_ -ne '' })
    if ($parts -notcontains $InstallDir) {
        [Environment]::SetEnvironmentVariable("Path", (($parts + $InstallDir) -join ';'), "Machine")
        Write-Host "==> Added to system PATH: $InstallDir"
    } else {
        Write-Host "==> Already in system PATH: $InstallDir"
    }
    $env:Path = [Environment]::GetEnvironmentVariable("Path", "Machine") + ';' +
                [Environment]::GetEnvironmentVariable("Path", "User")

    # 6) Verify the binary runs.
    $exe = Join-Path $InstallDir "bsdtar.exe"
    if (-not (Test-Path $exe)) { Fail "bsdtar.exe not found after install." }

    Write-Host "==> Installed version:"
    & $exe --version
    Write-Host ""
    Write-Host "Done. Open a NEW terminal and run: bsdtar --version"
}
finally {
    Remove-Item -Recurse -Force $work -ErrorAction SilentlyContinue
}
