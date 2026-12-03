#!/system/bin/sh
CHROOT=/data/local/nhsystem/kali-arm64
echo "== ANDROID =="
id
ip -4 a show wlan0 2>&1 | grep "inet " || true
ip route 2>&1 | head -5
echo "== CHROOT =="
[ -d "$CHROOT" ] || { echo "NO CHROOT $CHROOT"; exit 1; }
chroot "$CHROOT" /bin/sh -c '
PATH=/usr/sbin:/usr/bin:/sbin:/bin
echo CHROOT_OK
echo "SSHD: $(command -v sshd || true)"
ls -l /usr/sbin/sshd /usr/sbin/dropbear 2>&1 || true
echo "PASSWD_USERS:"
grep -E "^(root|kali):" /etc/passwd 2>&1 || true
echo "SSHD_CONFIG:"
grep -E "^#?Port|^#?PermitRootLogin|^#?PasswordAuthentication|^#?PubkeyAuthentication" /etc/ssh/sshd_config 2>&1 || true
echo "LISTEN_22:"
(ss -tlnp 2>/dev/null || netstat -tlnp 2>/dev/null) | grep ":22" || true
echo "HOST_KEYS:"
ls -l /etc/ssh/ssh_host_* 2>&1 || true
echo "ROOT_DOTSSH:"
ls -ld /root /root/.ssh 2>&1 || true
ls -l /root/.ssh/authorized_keys 2>&1 || true
'
