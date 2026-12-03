$pkgs = Get-Content 'C:\KEBAB\downloads\pkg_enabled.txt' | % { $_ -replace 'package:','' } | ? { $_ }
$tele = $pkgs | ? { $_ -match 'telemetry|analytics|adservice|ads|phenotype|feedback|logging|measurement|safetyhub|personalization|usage|stats|diag' } | sort
$tele
