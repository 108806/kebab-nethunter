#!/system/bin/sh
CHROOT=/data/local/nhsystem/kali-arm64
chroot "$CHROOT" /bin/sh -c '
PATH=/usr/sbin:/usr/bin:/sbin:/bin
for c in kali toor nethunter password 123456; do
  out=$(printf "%s\n" "$c" | setpriv --reuid=100000 --regid=100000 --clear-groups /bin/su - kali -c "echo AUTH_OK" 2>/dev/null)
  echo "kali/$c => $out"
done
'
