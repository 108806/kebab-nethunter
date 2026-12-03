#!/system/bin/sh
# wardrive-airodump.sh - airodump-ng capture (monitor mode)
# Usage: su -c 'sh /sdcard/Download/wardriving/wardrive-airodump.sh <iface> [channel|all] [--no-monitor]'
set -u
IFACE="${1:-}"
CHAN="${2:-all}"
NO_MON="${3:-}"
[ -z "$IFACE" ] && { echo "Usage: $0 <iface> [channel|all] [--no-monitor]"; exit 1; }
TS="$(date +%Y%m%d-%H%M%S)"
BASE="/sdcard/Download/wardriving/airodump"
OUT="$BASE/${TS}-${IFACE}"
CHROOT="/data/local/nhsystem/kali-arm64"
COUT="/mnt/wardrive"
mkdir -p "$OUT" "$CHROOT$COUT"
mount --bind "$OUT" "$CHROOT$COUT" 2>/dev/null || true
log(){ echo "[$(date +%H:%M:%S)] $*" | tee -a "$OUT/run.log"; }
cleanup(){ umount "$CHROOT$COUT" 2>/dev/null || true; }
trap cleanup EXIT

log "iface=$IFACE chan=$CHAN out=$OUT"
if [ "$NO_MON" != "--no-monitor" ]; then
  ip link set "$IFACE" down >> "$OUT/run.log" 2>&1 || true
  iw dev "$IFACE" set type monitor >> "$OUT/run.log" 2>&1 || true
  ip link set "$IFACE" up >> "$OUT/run.log" 2>&1 || true
fi
iw dev "$IFACE" info > "$OUT/iw-info.txt" 2>&1 || true
CHAN_ARG=""
[ "$CHAN" != "all" ] && CHAN_ARG="-c $CHAN"
log "Starting airodump-ng. Ctrl+C to stop."
chroot "$CHROOT" /bin/sh -c "PATH=/usr/sbin:/usr/bin:/sbin:/bin airodump-ng --band abg --gpsd -w $COUT/capture --output-format pcapng,csv,kismet,csv $CHAN_ARG $IFACE" 2>&1 | tee -a "$OUT/airodump.stdout.log"
