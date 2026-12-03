#!/system/bin/sh
# wardrive-scan.sh - quick WiFi scan/wardrive helper (NetHunter/Kali chroot)
# Usage: su -c 'sh /sdcard/Download/wardriving/wardrive-scan.sh [iface] [mode]'
# mode: scan (default) | monitor-test | kismet-cmd
set -u
IFACE="${1:-wlan0}"
MODE="${2:-scan}"
TS="$(date +%Y%m%d-%H%M%S)"
BASE="/sdcard/Download/wardriving/scans"
OUT="$BASE/${TS}-${IFACE}-${MODE}"
CHROOT="/data/local/nhsystem/kali-arm64"
COUT="/mnt/wardrive"
IW="/usr/sbin/iw"
mkdir -p "$OUT" "$CHROOT$COUT"
mount --bind "$OUT" "$CHROOT$COUT" 2>/dev/null || true
log(){ echo "[$(date +%H:%M:%S)] $*" | tee -a "$OUT/run.log"; }
cleanup(){ umount "$CHROOT$COUT" 2>/dev/null || true; }
trap cleanup EXIT
chiw(){ chroot "$CHROOT" /bin/sh -c "PATH=/usr/sbin:/usr/bin:/sbin:/bin $IW $*"; }

log "iface=$IFACE mode=$MODE out=$OUT"
ip link show "$IFACE" > "$OUT/iface.txt" 2>&1 || true
chiw dev "$IFACE" info > "$OUT/iw-info.txt" 2>&1 || true
chiw phy > "$OUT/iw-phy.txt" 2>&1 || true

case "$MODE" in
  scan)
    log "== iw scan =="
    chiw dev "$IFACE" scan > "$OUT/iw-scan.txt" 2>&1 || true
    chroot "$CHROOT" /bin/sh -c "PATH=/usr/sbin:/usr/bin:/sbin:/bin nmcli -f BSSID,SSID,CHAN,FREQ,SIGNAL,SECURITY dev wifi list ifname $IFACE" > "$OUT/nmcli.txt" 2>&1 || true
    ;;
  monitor-test)
    log "== monitor mode test (non-destructive attempt) =="
    MON="${IFACE}mon"
    ip link set "$IFACE" down > "$OUT/mon.log" 2>&1 || true
    chiw dev "$IFACE" set type monitor >> "$OUT/mon.log" 2>&1 || true
    ip link set "$IFACE" up >> "$OUT/mon.log" 2>&1 || true
    chiw dev "$IFACE" info >> "$OUT/mon.log" 2>&1 || true
    log "Attempting secondary monitor interface $MON"
    chiw dev "$IFACE" interface add "$MON" type monitor >> "$OUT/mon.log" 2>&1 || true
    ip link set "$MON" up >> "$OUT/mon.log" 2>&1 || true
    chiw dev "$MON" info >> "$OUT/mon.log" 2>&1 || true
    chiw dev "$MON" del >> "$OUT/mon.log" 2>&1 || true
    ip link set "$IFACE" down >> "$OUT/mon.log" 2>&1 || true
    chiw dev "$IFACE" set type managed >> "$OUT/mon.log" 2>&1 || true
    ip link set "$IFACE" up >> "$OUT/mon.log" 2>&1 || true
    chiw dev "$IFACE" info >> "$OUT/mon.log" 2>&1 || true
    ;;
  kismet-cmd)
    log "== kismet capture command template =="
    cat > "$OUT/kismet-cmd.txt" <<EOF
# GPS: enable Android GPS Provider/gpsd per NH Wardriving docs
# For external adapter in monitor mode:
ip link set $IFACE down
iw dev $IFACE set type monitor
ip link set $IFACE up
kismet -c $IFACE
# For internal wlan0 only if kernel/driver supports real monitor.
EOF
    ;;
  *)
    log "Unknown mode: $MODE"; exit 2 ;;
esac

log "DONE $OUT"
