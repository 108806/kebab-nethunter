param([Parameter(ValueFromRemainingArguments=$true)][string[]]$RemoteArgs)

$env:TERM = 'xterm-256color'
$adb = 'C:\Program Files (x86)\Android\android-sdk\platform-tools\adb.exe'
$ssh = 'C:\Windows\System32\OpenSSH\ssh.exe'
$key = 'C:\Users\<you>\.ssh\id_ed25519_kebab'
$s   = '<serial>'

& $adb -s $s shell "su -c sh /data/local/tmp/kali-sshd.sh" | Out-Null
& $adb -s $s forward tcp:2222 tcp:22 | Out-Null

if ($RemoteArgs.Count -gt 0) {
  & $ssh -i $key -p 2222 root@127.0.0.1 @RemoteArgs
} else {
  & $ssh -i $key -p 2222 root@127.0.0.1
}
