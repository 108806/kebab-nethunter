$ErrorActionPreference='Stop'
$root='C:\KEBAB'
$dl=Join-Path $root 'downloads\nethunter'
New-Item -ItemType Directory -Force -Path $dl | Out-Null
$base='https://kali.download/nethunter-images/current'
$name='kali-nethunter-2026.3-oneplus8-oos-twelve-full.zip'
foreach($f in @($name,'SHA256SUMS')){
  $out=Join-Path $dl $f
  if(!(Test-Path $out)){ Write-Output "DL $f"; Invoke-WebRequest -Uri "$base/$f" -OutFile $out -UseBasicParsing } else { Write-Output "SKIP $f" }
}
$shaLine = Get-Content (Join-Path $dl 'SHA256SUMS') | Where-Object { $_ -match [regex]::Escape($name) } | Select-Object -First 1
$expected = ($shaLine -split '\s+')[0].ToLower()
$actual = (Get-FileHash (Join-Path $dl $name) -Algorithm SHA256).Hash.ToLower()
"EXPECTED $expected"; "ACTUAL   $actual"
if($expected -ne $actual){ throw 'HASH MISMATCH' }
'OK'
