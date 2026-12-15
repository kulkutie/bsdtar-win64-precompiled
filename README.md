#### This bsdtar is compiled from the libarchive original source code.

A **pre-built-binary** bsdtar (**tar CLI archiver**) for Windows — **ready to run on Windows 11|10|7** as a packaging-unpacking tool.

A general-purpose command-line archiver built on the latest libarchive core, bundled with modern compression algorithms and shipped as a self-contained Windows x64 package. Built to GJB/Z process specifications.

---
#### What it is

`bsdtar` is a full-featured tar implementation built on `libarchive`, supporting a wide range of archive formats and compression filters. This repository provides **precompiled, ready-to-use Windows binaries** — no toolchain, no build step, no dependency hunting.

- **Formats**: tar, pax, ustar, cpio, zip, 7z, iso9660, xar, rar/rar5, cab, lha, warc, mtree, ar
- **Compression filters**: gzip, bzip2, xz/lzma, zstd, lz4, lzo, compress, uuencode, b64encode
- **Compression levels**: adjustable per filter via `--options <filter>:compression-level=N`
- **Checksums / crypto**: MD5, SHA1, SHA256, SHA384, SHA512, RMD160 (via OpenSSL)

Both packing and unpacking are supported, including streamed archives, encrypted ZIP, and multi-format auto-detection on read.

#### Supported systems

| OS         | Architecture | Status       |
| ---------- | ------------ | ------------ |
| Windows 11 | x64          | ✅ Tested     |
| Windows 10 | x64          | ✅ Tested     |
| Windows 7  | x64          | ✅ Compatible |

#### Installation on Windows

No runtime installation is required — the package is self-contained. Pick either option below.

#### scene1: Manual extraction (no command line needed)

Use any archive tool you already have — **WinRAR**, **7-Zip**, or Windows' built-in **"Extract All..."** (right-click the `.zip` file and choose *Extract All...*).

1. Download the latest `bsdtar-*-win64.zip` from **Assets** at the bottom of [Releases](../../releases/latest).
2. Right-click the `.zip` → **Extract All...** (or open it with WinRAR / 7-Zip) and extract it to a temporary folder. The archive contains one top-level folder, `bsdtar-<version>-win64\`.
3. Create **`C:\Tool\tar3\`** if it does not exist. Open the extracted **`bsdtar-<version>-win64\`** folder, select **everything inside it** (press **Ctrl + A** — the 22 binaries, `README.md`, and the `licenses\` folder), and **copy** (**Ctrl + C**) them. Then open **`C:\Tool\tar3\`** and **paste** (**Ctrl + V**) them there.

   **Do not copy the `bsdtar-<version>-win64` folder itself** into `C:\Tool\tar3\` — after this step `C:\Tool\tar3\` must contain the files directly, with **no `bsdtar-<version>-win64\` subfolder**. The final layout is:

   ```text
   C:\Tool\tar3\                          <- level 3 (C:\ = 1, Tool = 2, tar3 = 3)
   ├── bsdtar.exe
   ├── bsdcat.exe
   ├── bsdcpio.exe
   ├── bsdunzip.exe
   ├── iconv.exe
   ├── *.dll (17 files, including libgcc_s_seh-1.dll)
   ├── README.md
   └── licenses\                          <- level 4: 17 license texts
       └── *.txt
   ```

   The 22 binaries (5 `.exe` + 17 `.dll`) and `README.md` sit directly in `C:\Tool\tar3\` (level 3), and the `licenses\` folder with its 17 license texts sits one level deeper at level 4 (`C:\Tool\tar3\licenses\`).
4. Add **`C:\Tool\tar3`** to the **system** `PATH` manually: press **Win + R**, type `sysdm.cpl`, and press **Enter**. Open the **Advanced** tab → **Environment Variables...**. Under **System variables**, select **Path** (create it with **New** if it does not exist) → **Edit...** → **New**, then add **`C:\Tool\tar3`** (the folder that directly contains `bsdtar.exe`). Click **OK** on every window. To set a user-only `PATH` instead, edit **Path** under **User variables** (no administrator needed).
5. Open a **new** terminal (PowerShell or Command Prompt) and run:

   ```powershell
   bsdtar --version
   ```

   Expected output starts with `bsdtar 3.8.11 - libarchive 3.8.11`.

#### scene2: online command-line installation (Scoop or PowerShell)

Both command-line methods lay the files out exactly like scene1: the 22 binaries and `README.md` sit at the root of the install folder, `licenses\` sits one level below, and there is **no version subfolder**.

**Scoop** — installs under Scoop's own `~\scoop\apps\bsdtar\current\` (the `current` folder has the same flat layout as `C:\Tool\tar3\`), and Scoop shims the five `.exe` files into your PATH automatically:

```powershell
scoop bucket add kulkutie https://github.com/kulkutie/scoop-bucket
scoop install bsdtar
```

**One-line PowerShell installer** — downloads the latest release, verifies SHA256, and installs the same flat layout to `C:\Tool\tar3` (identical to scene1), then adds `C:\Tool\tar3` to the **system** PATH. Run it in an **elevated** PowerShell (right-click *Windows PowerShell* → **Run as administrator**):

```powershell
irm https://raw.githubusercontent.com/kulkutie/bsdtar-win64-precompiled/main/install.ps1 | iex
```

Open a new terminal and verify with `bsdtar --version` (expected `bsdtar 3.8.11 - libarchive 3.8.11`).

#### scene3: offline command-line installation & configuration

The commands below extract the archive with 7-Zip and place `bsdtar.exe` and all runtime DLLs under `C:\Tool\tar3\`, then add that directory to the **system** `PATH`.

> Requirements: 7-Zip installed (`7z.exe` in `PATH`); PowerShell started **as Administrator**.

```powershell
$archive = '.\bsdtar-3.8.11-win64.zip'
$dest    = 'C:\Tool\tar3'
$staging = Join-Path $dest '_extract'

New-Item -ItemType Directory -Force -Path $dest | Out-Null
if (Test-Path $staging) { Remove-Item -Recurse -Force $staging }
7z x $archive -o"$staging" -y | Out-Null
Move-Item -Path (Join-Path $staging 'bsdtar-3.8.11-win64\*') -Destination $dest -Force
Remove-Item -Recurse -Force $staging

$pathEntry  = $dest
$machinePath = [Environment]::GetEnvironmentVariable('Path', 'Machine')
if (($machinePath -split ';') -notcontains $pathEntry) {
    [Environment]::SetEnvironmentVariable('Path', "$machinePath;$pathEntry", 'Machine')
}

$env:Path = [Environment]::GetEnvironmentVariable('Path', 'Machine') + ';' +
            [Environment]::GetEnvironmentVariable('Path', 'User')

bsdtar --version
```

#### Quick start

After installation (see [Installation on Windows](#installation-on-windows)), open a terminal in any folder and run `bsdtar`:

```powershell
# Create a zstd archive with compression level 6
bsdtar -cavf backup.tar.zst --options zstd:compression-level=6 .\data\

# Extract
bsdtar -xvf backup.tar.zst

# List contents
bsdtar -tvf backup.tar.zst
```

The `-a` flag tells bsdtar to pick the compression filter from the output filename. Omitting it produces an uncompressed tar regardless of the extension.

#### Build characteristics

- Architecture: x64, PE32+
- Linking: dynamic — bsdtar.exe links libarchive.dll, which links the individual compression libraries
- Crypto backend: OpenSSL (CNG backend explicitly disabled)
- XML backend: libxml2 (xar format support)
- Thread model: win32

Full dependency list and version matrix are included in each release's README.md.

#### GJB/Z compliance

This build is produced following GJB/Z (Chinese national military standard — guiding technical documents) process specifications, including:

- GJB/Z 141 — Military Software Testing Guide
- GJB/Z 161 — Military Software Reliability Evaluation Guide

Build, verification, and packaging steps are carried out under a documented, repeatable process with dependency pinning, hash verification, and dependency-chain auditing. Detailed test logs and internal validation scripts are retained but not published.

> 
> GJB/Z are guidance documents under the Chinese national military standard system (GJB). Compliance here refers to adherence to the documented process recommendations; it is not a certification.

#### Downloads [Assets](../../releases/latest) **at the very bottom of the latest release page**

See [Releases](../../releases/latest). Each [release](../../releases) provides:

| Asset | Purpose |
| --- | --- |
| bsdtar-*-win64.zip | Official package (store-mode ZIP), recommended for Windows |
| bsdtar-*-win64.tar.gz | Official package, cross-platform |
| bsdtar-*-win64_*.tar.zst | Out-of-Band (OOB) emergency backup, not for general distribution |
| SHA256SUMS.txt | Checksums for all assets |

#### License

bsdtar and libarchive are distributed under the BSD 2-Clause License. All bundled third-party components retain their original licenses — see the `licenses/` directory inside each release package.
