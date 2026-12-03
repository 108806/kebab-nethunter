$ErrorActionPreference = 'Continue'
$fb = 'C:\Program Files (x86)\Android\android-sdk\platform-tools\fastboot.exe'
Write-Output '== fastboot devices -l =='
& $fb devices -l
Write-Output '== fastboot getvar all =='
& $fb getvar all 2>&1 | Select-Object -First 120
