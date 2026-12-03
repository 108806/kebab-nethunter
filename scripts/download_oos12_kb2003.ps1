$ErrorActionPreference='Stop'
$dir='C:\KEBAB\downloads\oos12'
New-Item -ItemType Directory -Force -Path $dir | Out-Null
$url='https://gauss-componentotacostmanual-eu.allawnofs.com/remove-c982bd1fd368874f5e87a370e589a8a9/component-ota/22/08/01/c65f2ab203504c70935f8157dbc73e01.zip'
$out=Join-Path $dir 'KB2003_11.C.33_1330_202207310007_EU.zip'
$ua='Dalvik/2.1.0 (Linux; U; Android 12; KB2003 Build/SKQ1.210216.001)'
Write-Output "OUT $out"
& curl.exe -L -A $ua -C - --fail --retry 5 --retry-delay 5 -o $out $url
if($LASTEXITCODE -ne 0){ throw "curl exit $LASTEXITCODE" }
Write-Output "SIZE $((Get-Item $out).Length)"
