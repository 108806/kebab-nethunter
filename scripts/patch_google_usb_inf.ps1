$inf = 'C:\KEBAB\downloads\google-usb-driver\usb_driver\android_winusb.inf'
$bak = "$inf.bak"
if (!(Test-Path $bak)) { Copy-Item $inf $bak }
$content = Get-Content $inf -Raw
if ($content -notmatch 'PID_D00D') {
  $old = '%SingleBootLoaderInterface% = USB_Install, USB\VID_18D1&PID_4EE0'
  $new = "%SingleBootLoaderInterface% = USB_Install, USB\VID_18D1&PID_D00D`r`n$old"
  if ($content -notmatch [regex]::Escape($old)) { throw 'anchor not found' }
  $content2 = $content.Replace($old,$new)
  # add to both arch sections: second occurrence exists in NTamd64? file has [Google.NTx86] and [Google.NTamd64]
  # Replace only first? Better replace all occurrences of anchor.
  $content2 = [regex]::Replace($content,[regex]::Escape($old),[System.Text.RegularExpressions.MatchEvaluator]{ param($m) $new })
  Set-Content -Path $inf -Value $content2 -Encoding ASCII
  Write-Output 'patched'
} else { Write-Output 'already-present' }
Select-String -Path $inf -Pattern 'D00D' -Context 0,1 | ForEach-Object { $_.Line; $_.Context.PostContext }
