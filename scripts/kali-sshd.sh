#!/system/bin/sh
exec chroot /data/local/nhsystem/kali-arm64 /bin/sh -c 'PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin; mkdir -p /run/sshd; ssh-keygen -A; pkill sshd 2>/dev/null; /usr/sbin/sshd; echo SSHD_READY; ss -tlnp 2>/dev/null | grep :22 || true'
