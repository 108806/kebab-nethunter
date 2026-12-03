$adb='C:\Program Files (x86)\Android\android-sdk\platform-tools\adb.exe'
$pkgs = Get-Content 'C:\KEBAB\downloads\pkg_enabled.txt' | % { $_ -replace 'package:','' } | ? { $_ }
$remove = @(
# safe bloat/telemetry
'android.autoinstalls.config.oneplus',
'com.android.hotwordenrollment.okgoogle','com.android.hotwordenrollment.xgoogle',
'com.google.android.apps.restore','com.google.android.apps.setupwizard.searchselector',
'com.google.android.apps.wellbeing','com.google.android.feedback','com.google.android.gms.location.history',
'com.google.android.onetimeinitializer','com.google.android.partnersetup','com.google.android.printservice.recommendation',
'com.google.mainline.telemetry','com.heytap.accessory','com.heytap.mcs',
'com.oneplus.account','com.oneplus.backuprestore','com.oneplus.brickmode','com.oneplus.membership',
'com.oneplus.opscout','com.oneplus.opshelf','com.oneplus.opwlb','com.oneplus.store',
'net.oneplus.forums','net.oneplus.push','net.oneplus.weather','net.oneplus.widget',
# optional google/user bloat (keeping dialer/messages/contacts/calendar/inputmethod/webview/gms/gsf/vending)
'com.android.chrome',
'com.google.android.apps.docs','com.google.android.apps.googleassistant','com.google.android.apps.magazines',
'com.google.android.apps.maps','com.google.android.apps.nbu.files','com.google.android.apps.photos',
'com.google.android.apps.podcasts','com.google.android.apps.subscriptions.red','com.google.android.apps.tachyon',
'com.google.android.apps.walletnfcrel','com.google.android.apps.youtube.music',
'com.google.android.as','com.google.android.as.oss','com.google.android.googlequicksearchbox',
'com.google.android.marvin.talkback','com.google.android.projection.gearhead','com.google.android.videos',
'com.google.android.youtube','com.google.ar.core','com.google.ar.lens',
# OPlus telemetry/update/collection bloat (reversible)
'com.oplus.statistics.rom','com.oplus.logkit','com.oplus.crashbox','com.oplus.interconnectcollectkit',
'com.oplus.romupdate','com.oplus.ota','com.oplus.sau','com.oplus.ocs','com.oplus.stdid','com.oplus.powermonitor',
'com.oplus.deepthinker','com.oplus.athena','com.oplus.exsystemservice','com.oplus.healthservice'
) | ? { $pkgs -contains $_ } | Select-Object -Unique

$log = 'C:\KEBAB\downloads\debloat_run.txt'
"Planned $($remove.Count) packages" | Set-Content -Encoding utf8 $log
$ok=0; $fail=0
foreach($p in $remove){
  $out = & $adb -s <serial> shell pm uninstall -k --user 0 $p 2>&1 | Out-String
  $out = $out.Trim()
  if($out -match 'Success'){ $ok++; "$p => $out" | Add-Content -Encoding utf8 $log }
  else {
    $out2 = & $adb -s <serial> shell pm disable-user --user 0 $p 2>&1 | Out-String
    $out2 = $out2.Trim()
    if($out2 -match 'disabled|new state'){ $ok++; "$p => DISABLE $out2 (uninstall: $out)" | Add-Content -Encoding utf8 $log }
    else { $fail++; "$p => FAIL uninstall: $out | disable: $out2" | Add-Content -Encoding utf8 $log }
  }
}
"OK=$ok FAIL=$fail" | Add-Content -Encoding utf8 $log
Get-Content $log
