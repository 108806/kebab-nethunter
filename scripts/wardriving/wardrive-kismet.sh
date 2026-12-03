#!/system/bin/sh
# wardrive-kismet.sh - start kismet with selected WiFi source
# Usage: su -c 'sh /sdcard/Download/wardriving/wardrive-kismet.sh <iface> [--no-monitor]'
# Default: puts iface into monitor mode, then starts kismet headless logging.
set -u
IFACE="${1:-}"
NO_MON="${2:-}"
[ -z "$IFACE" ] && { echo "Usage: $0 <iface> [--no-monitor]"; exit 1; }
TS="$(date +%Y%m%d-%H%M%S)"
BASE="/sdcard/Download/wardriving/kismet"
OUT="$BASE/${TS}-${IFACE}"
CHROOT="/data/local/nhsystem/kali-arm64"
COUT="/mnt/wardrive"
mkdir -p "$OUT" "$CHROOT$COUT"
mount --bind "$OUT" "$CHROOT$COUT" 2>/dev/null || true
log(){ echo "[$(date +%H:%M:%S)] $*" | tee -a "$OUT/run.log"; }
cleanup(){ umount "$CHROOT$COUT" 2>/dev/null || true; }
trap cleanup EXIT

log "iface=$IFACE out=$OUT"
if [ "$NO_MON" != "--no-monitor" ]; then
  log "Setting monitor mode"
  ip link set "$IFACE" down >> "$OUT/run.log" 2>&1 || true
  iw dev "$IFACE" set type monitor >> "$OUT/run.log" 2>&1 || true
  ip link set "$IFACE" up >> "$OUT/run.log" 2>&1 || true
fi
iw dev "$IFACE" info > "$OUT/iw-info.txt" 2>&1 || true
log "Starting kismet (foreground). Ctrl+C to stop."
chroot "$CHROOT" /bin/sh -c "PATH=/usr/sbin:/usr/bin:/sbin:/bin kismet -c $IFACE -l $COUT/kismet-log --log-types=kismet,pcapng,pcapppi" 2>&1 | tee -a "$OUT/kismet.stdout.log"
