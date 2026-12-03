$ErrorActionPreference='Continue'
$fb='C:\KEBAB\downloads\platform-tools-latest\platform-tools\fastboot.exe'
$imgDir='C:\KEBAB\downloads\oos12\extracted'
$s='<serial>'
function Run-FB([string[]]$a){ Write-Output ">> fastboot $($a -join ' ')"; & $fb -s $s @a 2>&1 | Select-Object -Last 2 }
$phys='abl','aop','bluetooth','cmnlib','cmnlib64','devcfg','dsp','featenabler','hyp','imagefv','keymaster','logo','mdm_oem_stanvbk','modem','multiimgoem','qupfw','spunvm','storsec','tz','uefisecapp','xbl','xbl_lp5','xbl_config','xbl_config_lp5'
foreach($p in $phys){ $f=Join-Path $imgDir ($p+'.img'); if(Test-Path $f){ Run-FB @('flash',$p,$f) } }
$slots='boot','dtbo','recovery'
foreach($p in $slots){ $f=Join-Path $imgDir ($p+'.img'); Run-FB @('flash',($p+'_a'),$f); Run-FB @('flash',($p+'_b'),$f) }
foreach($p in 'vbmeta','vbmeta_system'){ $f=Join-Path $imgDir ($p+'.img'); Run-FB @('--disable-verity','--disable-verification','flash',($p+'_a'),$f); Run-FB @('--disable-verity','--disable-verification','flash',($p+'_b'),$f) }
Run-FB @('set_active','a')
