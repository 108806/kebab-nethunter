#!/system/bin/sh
CHROOT=/data/local/nhsystem/kali-arm64
mkdir -p "$CHROOT/root/.ssh"
cat /data/local/tmp/kebab_id_ed25519.pub >> "$CHROOT/root/.ssh/authorized_keys"
chmod 700 "$CHROOT/root/.ssh"
chmod 600 "$CHROOT/root/.ssh/authorized_keys"
echo KEY_INSTALLED
