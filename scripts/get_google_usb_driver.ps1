$ErrorActionPreference='Stop'
$dl = Join-Path (Get-Location) 'downloads\google-usb-driver'
New-Item -ItemType Directory -Force -Path $dl | Out-Null
$zip = Join-Path (Get-Location) 'downloads\usb_driver_r13-windows.zip'
$url = 'https://dl.google.com/android/repository/usb_driver_r13-windows.zip'
if (!(Test-Path $zip)) {
  Write-Output "DL $url"
  Invoke-WebRequest -Uri $url -OutFile $zip -UseBasicParsing
}
Expand-Archive -Path $zip -DestinationPath $dl -Force
Get-ChildItem -Path $dl -Recurse -Include *.inf,*.cat | Select-Object FullName,Length | Format-Table -AutoSize
