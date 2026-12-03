$pkgs = Get-Content 'C:\KEBAB\downloads\pkg_enabled.txt' | % { $_ -replace 'package:','' } | ? { $_ }
$patterns = 'google|android.vending|gms|gsf|youtube|gmail|chrome|maps|drive|photos|duo|meet|assistant|gemini|wellbeing|digitalwellbeing|facebook|meta|instagram|whatsapp|analytics|telemetry|heytap|nearme|coloros|oppo|oneplus|bugreport|marketfeedback|cloud|gamecenter|browser|weather|music|video|filemanager|notes|community|shelf|zenmode|roaming'
$cand = $pkgs | ? { $_ -match $patterns } | sort
$cand | Out-File -Encoding utf8 'C:\KEBAB\downloads\debloat_candidates.txt'
$cand
