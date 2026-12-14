# install.ps1 - One-line installer for bsdtar-win64-precompiled (Windows x64)
#
# Usage (PowerShell 5.1+ / PowerShell 7):
#   irm https://raw.githubusercontent.com/kulkutie/bsdtar-win64-precompiled/main/install.ps1 | iex
#
# Installs the latest GitHub Release (or -Tag 3.8.11.0), verifies SHA256,
# extracts to %LOCALAPPDATA%\Programs\bsdtar (user-level, no admin), and adds
# that directory to the user PATH.

param(
    [string]$Tag = "",
    [string]$InstallDir = (Join-Path $env:LOCALAPPDATA "Programs\bsdtar")
)

$ErrorActionPreference = "Stop"
$ProgressPreference    = "SilentlyContinue"
[Net.ServicePointManager]::SecurityProtocol =
    [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12

$Repo     = "kulkutie/bsdtar-win64-precompiled"
$ApiBase  = "https://api.github.com/repos/$Repo"
$Headers  = @{ "User-Agent" = "bsdtar-installer" }

function Fail([string]$Message) { throw $Message }

# 1) Resolve the release (latest by default, or an explicit tag).
if ($Tag) {
    $release = Invoke-RestMethod -Uri "$ApiBase/releases/tags/$Tag" -Headers $Headers
} else {
    $release = Invoke-RestMethod -Uri "$ApiBase/releases/latest" -Headers $Headers
}
$Tag = $release.tag_name
Write-Host "==> Release: $Tag ($($release.name))"

# 2) Locate the Windows x64 zip and its SHA256SUMS.txt.
$zipAsset  = $release.assets | Where-Object { $_.name -match '^bsdtar-.*-win64\.zip$' } | Select-Object -First 1
$sumsAsset = $release.assets | Where-Object { $_.name -eq 'SHA256SUMS.txt' } | Select-Object -First 1
if (-not $zipAsset)  { Fail "No bsdtar-*-win64.zip asset found in release $Tag." }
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

    # 4) Extract and move the top-level folder into the install directory.
    $extractDir = Join-Path $work "extract"
    Expand-Archive -Path $zipPath -DestinationPath $extractDir -Force
    $top = Get-ChildItem -Directory $extractDir | Select-Object -First 1
    if (-not $top) { Fail "Archive does not contain a top-level folder." }

    $parent = Split-Path $InstallDir -Parent
    if ($parent -and -not (Test-Path $parent)) {
        New-Item -ItemType Directory -Force -Path $parent | Out-Null
    }
    if (Test-Path $InstallDir) { Remove-Item -Recurse -Force $InstallDir }
    Move-Item -Path $top.FullName -Destination $InstallDir

    # 5) Add the install directory to the user PATH (idempotent).
    $userPath = [Environment]::GetEnvironmentVariable("Path", "User")
    $parts = @($userPath -split ';' | Where-Object { $_ -ne '' })
    if ($parts -notcontains $InstallDir) {
        [Environment]::SetEnvironmentVariable("Path", (($parts + $InstallDir) -join ';'), "User")
        Write-Host "==> Added to user PATH: $InstallDir"
    } else {
        Write-Host "==> Already in user PATH: $InstallDir"
    }
    $env:Path = "$InstallDir;$env:Path"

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
