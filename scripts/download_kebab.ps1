$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$dl = Join-Path $root 'downloads'
New-Item -ItemType Directory -Force -Path $dl | Out-Null
$builds = Get-Content (Join-Path $dl 'kebab_builds.json') -Raw | ConvertFrom-Json
$latest = $builds[0]
$targetDir = Join-Path $dl $latest.date
New-Item -ItemType Directory -Force -Path $targetDir | Out-Null

$wanted = @('boot.img','dtbo.img','recovery.img','vbmeta.img')
$files = $latest.files | Where-Object { $wanted -contains $_.filename }
foreach ($f in $files) {
  $out = Join-Path $targetDir $f.filename
  if (Test-Path $out) {
    $h = (Get-FileHash $out -Algorithm SHA256).Hash.ToLower()
    if ($h -eq $f.sha256.ToLower()) { Write-Output "SKIP $($f.filename)"; continue }
    Remove-Item $out -Force
  }
  Write-Output "DL $($f.filename) $($f.size)"
  Invoke-WebRequest -Uri $f.url -OutFile $out -UseBasicParsing
  $h = (Get-FileHash $out -Algorithm SHA256).Hash.ToLower()
  if ($h -ne $f.sha256.ToLower()) { throw "HASH MISMATCH $($f.filename)" }
  Write-Output "OK $($f.filename)"
}

$cpUrl = 'https://mirrorbits.lineageos.org/tools/copy-partitions-20261011-signed.zip'
$cpOut = Join-Path $dl 'copy-partitions-20261011-signed.zip'
if (!(Test-Path $cpOut)) {
  Write-Output "DL copy-partitions-20261011-signed.zip"
  Invoke-WebRequest -Uri $cpUrl -OutFile $cpOut -UseBasicParsing
  Write-Output "OK copy-partitions-20261011-signed.zip"
} else { Write-Output "SKIP copy-partitions-20261011-signed.zip" }

Get-ChildItem $targetDir, $cpOut | Select-Object FullName,Length | Format-Table -AutoSize
