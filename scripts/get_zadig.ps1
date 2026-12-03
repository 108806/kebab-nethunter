$ErrorActionPreference='Stop'
$dir = 'C:\KEBAB\downloads\drivers'
New-Item -ItemType Directory -Force -Path $dir | Out-Null
$url = 'https://github.com/pbatard/libwdi/releases/download/v1.5.1/zadig-2.9.exe'
$out = Join-Path $dir 'zadig-2.9.exe'
if (!(Test-Path $out)) { Invoke-WebRequest -Uri $url -OutFile $out -UseBasicParsing }
Get-Item $out | Select-Object FullName,Length,LastWriteTime | Format-Table -AutoSize
$sig = Get-AuthenticodeSignature $out
$sig | Select-Object Status,StatusMessage,SignerCertificate | Format-List
