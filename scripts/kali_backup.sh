#!/system/bin/sh
CHROOT=/data/local/nhsystem/kali-arm64
BASE=/sdcard/Download/nh-backups
STAMP=$(date +%Y%m%d-%H%M%S)
DEST=$BASE/$STAMP
PATH=/system/bin:/system/xbin:/vendor/bin:$PATH

mkdir -p "$DEST" || exit 1
echo "BACKUP_DIR=$DEST"
df -h /sdcard 2>/dev/null

P='PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin'
chroot "$CHROOT" /bin/sh -c "$P; dpkg --get-selections" > "$DEST/dpkg-selections.txt" 2>"$DEST/dpkg-selections.err"
chroot "$CHROOT" /bin/sh -c "$P; apt-mark showmanual" > "$DEST/apt-manual.txt" 2>"$DEST/apt-manual.err"
cp "$CHROOT/etc/apt/sources.list" "$DEST/sources.list" 2>/dev/null
cp -r "$CHROOT/etc/apt/sources.list.d" "$DEST/sources.list.d" 2>/dev/null
cp "$CHROOT/root/.zshrc" "$DEST/zshrc" 2>/dev/null
cp "$CHROOT/root/.ssh/authorized_keys" "$DEST/authorized_keys" 2>/dev/null
echo "CONFIG_DONE"

chroot "$CHROOT" /bin/tar \
  --exclude='./proc' --exclude='./sys' --exclude='./dev' \
  --exclude='./run' --exclude='./tmp' --exclude='./var/tmp' \
  --exclude='./mnt' --exclude='./media' --exclude='./sdcard' --exclude='./storage' \
  -cpf - -C / . > "$DEST/kali-chroot.tar"
RC=$?
echo "TAR_RC=$RC"
ls -lh "$DEST" 2>/dev/null
echo "BACKUP_DONE=$DEST"
exit $RC
