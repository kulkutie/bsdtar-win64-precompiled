# This bsdtar is compiled from the libarchive original source code.

Precompiled bsdtar | libarchive for Windows — ready to run on Windows 11|10|7.

A general-purpose command-line archiver built on the latest libarchive core, bundled with modern compression algorithms and shipped as a self-contained Windows x64 package. Built to GJB/Z process specifications.

---
## What it is

`bsdtar` is a full-featured tar implementation built on `libarchive`, supporting a wide range of archive formats and compression filters. This repository provides **precompiled, ready-to-use Windows binaries** — no toolchain, no build step, no dependency hunting.

- **Formats**: tar, pax, ustar, cpio, zip, 7z, iso9660, xar, rar/rar5, cab, lha, warc, mtree, ar
- **Compression filters**: gzip, bzip2, xz/lzma, zstd, lz4, lzo, compress, uuencode, b64encode
- **Compression levels**: adjustable per filter via `--options <filter>:compression-level=N`
- **Checksums / crypto**: MD5, SHA1, SHA256, SHA384, SHA512, RMD160 (via OpenSSL)

Both packing and unpacking are supported, including streamed archives, encrypted ZIP, and multi-format auto-detection on read.

## Supported systems

| OS         | Architecture | Status       |
| ---------- | ------------ | ------------ |
| Windows 11 | x64          | ✅ Tested     |
| Windows 10 | x64          | ✅ Tested     |
| Windows 7  | x64          | ✅ Compatible |

No runtime installation required. Extract the archive and run.

## Command-line install (Windows x64)

`bsdtar 3.8.11` / `libarchive 3.8.11` (MinGW-w64 GCC 14, win32 threads), SHA256-verified. Install via Scoop, or run the one-line PowerShell installer (downloads the latest release, verifies checksum, adds a user-level PATH):

```powershell
scoop bucket add kulkutie https://github.com/kulkutie/scoop-bucket
scoop install bsdtar

# or, without any package manager:
irm https://raw.githubusercontent.com/kulkutie/bsdtar-win64-precompiled/main/install.ps1 | iex
```

Open a new terminal and verify with `bsdtar --version` (expected `bsdtar 3.8.11 - libarchive 3.8.11`).

## Quick start

1. Download the latest `bsdtar-*-win64.zip` from [Releases](../../releases/latest).
2. Extract to a directory, e.g. `C:\Tool\tar3\`.
3. Add that directory to `PATH` (optional), or call `bsdtar.exe` directly.

```powershell
# Create a zstd archive with compression level 6
bsdtar -cavf backup.tar.zst --options zstd:compression-level=6 .\data\

# Extract
bsdtar -xvf backup.tar.zst

# List contents
bsdtar -tvf backup.tar.zst
```

The `-a` flag tells bsdtar to pick the compression filter from the output filename. Omitting it produces an uncompressed tar regardless of the extension.

## Build characteristics

- Architecture: x64, PE32+
- Linking: dynamic — bsdtar.exe links libarchive.dll, which links the individual compression libraries
- Crypto backend: OpenSSL (CNG backend explicitly disabled)
- XML backend: libxml2 (xar format support)
- Thread model: win32

Full dependency list and version matrix are included in each release's README.md.

## GJB/Z compliance

This build is produced following GJB/Z (Chinese national military standard — guiding technical documents) process specifications, including:

- GJB/Z 141 — Military Software Testing Guide
- GJB/Z 161 — Military Software Reliability Evaluation Guide

Build, verification, and packaging steps are carried out under a documented, repeatable process with dependency pinning, hash verification, and dependency-chain auditing. Detailed test logs and internal validation scripts are retained but not published.

> 
> GJB/Z are guidance documents under the Chinese national military standard system (GJB). Compliance here refers to adherence to the documented process recommendations; it is not a certification.

## Downloads

See Releases. Each release provides:

| Asset | Purpose |
| --- | --- |
| bsdtar-*-win64.zip | Official package (store-mode ZIP), recommended for Windows |
| bsdtar-*-win64.tar.gz | Official package, cross-platform |
| bsdtar-*-win64_*.tar.zst | Out-of-Band (OOB) emergency backup, not for general distribution |
| SHA256SUMS.txt | Checksums for all assets |

## License

bsdtar and libarchive are distributed under the BSD 2-Clause License. All bundled third-party components retain their original licenses — see the `licenses/` directory inside each release package.
