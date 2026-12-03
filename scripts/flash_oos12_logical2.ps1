$ErrorActionPreference='Continue'
$fb='C:\KEBAB\downloads\platform-tools-latest\platform-tools\fastboot.exe'
$imgDir='C:\KEBAB\downloads\oos12\extracted'
$s='<serial>'
function FB([string[]]$a){ Write-Output ">> fastboot $($a -join ' ')"; & $fb -s $s @a 2>&1 | Select-Object -Last 1 }
$logical='my_bigball','my_carrier','my_company','my_engineering','my_heytap','my_manifest','my_preload','my_product','my_region','my_stock','odm','product','system','system_ext','vendor'
foreach($p in $logical){
  $f=Join-Path $imgDir ($p+'.img')
  if(!(Test-Path $f)){ Write-Output "MISS $p"; continue }
  FB @('flash',"${p}_a",$f)
  FB @('flash',"${p}_b",$f)
}
FB @('set_active','a')
