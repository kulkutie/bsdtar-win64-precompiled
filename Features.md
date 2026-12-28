# Features

## LZO Compression

### CMD (native)

```cmd
mkdir extracted-lzo 2>nul

bsdtar --options=lzop:compression-level=9 -cf t.lzo testdata
bsdtar -tf t.lzo
bsdtar -xf t.lzo -C extracted-lzo

type extracted-lzo\testdata\a.txt
type extracted-lzo\testdata\b.txt
```

### PowerShell (equivalent)

```powershell
bsdtar --options=lzop:compression-level=9 -cf t.lzo testdata
bsdtar -tf t.lzo
bsdtar -xf t.lzo -C extracted-lzo
type extracted-lzo\testdata\a.txt
type extracted-lzo\testdata\b.txt
```

## Brotli Pipe

### CMD (native)

```cmd
mkdir testdata 2>nul
echo hello world> testdata\a.txt
echo second file> testdata\b.txt

bsdtar -cf - testdata | brotli -q 9 -o testdata.tar.br
brotli -d -c testdata.tar.br | bsdtar -tf -
brotli -d -c testdata.tar.br | bsdtar -xf - -C extracted

type extracted\testdata\a.txt
type extracted\testdata\b.txt
```

### PowerShell (equivalent)

```powershell
cmd /c "bsdtar -cf - testdata | brotli -q 9 -o testdata.tar.br"
cmd /c "brotli -d -c testdata.tar.br | bsdtar -tf -"
cmd /c "brotli -d -c testdata.tar.br | bsdtar -xf - -C extracted"
type extracted\testdata\a.txt
type extracted\testdata\b.txt
```