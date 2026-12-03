$ErrorActionPreference='Continue'
$fb='C:\KEBAB\downloads\platform-tools-latest\platform-tools\fastboot.exe'
$img='C:\KEBAB\downloads\oos12\extracted'
$serial='<serial>'
function F { param($args) Write-Output ">> fastboot $($args -join ' ')"; & $fb -s $serial @args 2>&1 | Select-Object -Last 2 }
# physical/non-logical
$phys='abl','aop','bluetooth','cmnlib','cmnlib64','devcfg','dsp','featenabler','hyp','imagefv','keymaster','logo','mdm_oem_stanvbk','modem','multiimgoem','qupfw','spunvm','storsec','tz','uefisecapp','xbl','xbl_lp5','xbl_config','xbl_config_lp5'
foreach($p in $phys){ $f=Join-Path $img ($p+'.img'); if(Test-Path $f){ F @('flash',$p,$f) } else { Write-Output "MISS $p" } }
# slotted
$slot='boot','dtbo','recovery','vbmeta','vbmeta_system'
foreach($p in $slot){ $f=Join-Path $img ($p+'.img'); if(!(Test-Path $f)){ Write-Output "MISS $p"; continue }
  if($p -like 'vbmeta*'){ F @('--disable-verity','--disable-verification','flash',($p+'_a'),$f); F @('--disable-verity','--disable-verification','flash',($p+'_b'),$f) }
  else { F @('flash',($p+'_a'),$f); F @('flash',($p+'_b'),$f) }
}
F @('set_active','a')
