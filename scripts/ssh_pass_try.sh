#!/system/bin/sh
CHROOT=/data/local/nhsystem/kali-arm64
chroot "$CHROOT" /bin/sh -c '
PATH=/usr/sbin:/usr/bin:/sbin:/bin
echo "TOOLS: $(command -v setpriv || true) $(command -v runuser || true) $(command -v su || true)"
for c in toor kali nethunter password 123456; do
  out=$(printf "%s\n" "$c" | setpriv --reuid=100000 --regid=100000 --clear-groups /bin/su - root -c "echo AUTH_OK" 2>/dev/null)
  echo "$c => $out"
done
'
