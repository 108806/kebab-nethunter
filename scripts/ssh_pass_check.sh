#!/system/bin/sh
CHROOT=/data/local/nhsystem/kali-arm64
chroot "$CHROOT" /bin/sh -c '
PATH=/usr/sbin:/usr/bin:/sbin:/bin
echo "SHADOW:"
grep -E "^(root|kali):" /etc/shadow
echo "HASH_TEST_TOOR:"
R=$(grep "^root:" /etc/shadow | cut -d: -f2)
S=$(printf "%s" "$R" | cut -d$ -f3)
if [ -n "$S" ]; then
  T=$(openssl passwd -6 -salt "$S" toor 2>/dev/null || true)
  [ "$T" = "$R" ] && echo "root_password=toor" || echo "root_password_NOT_toor"
else
  echo "no_sha512_hash_or_unknown"
fi
'
