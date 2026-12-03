#!/system/bin/sh
# recon-full.sh - longer LAN recon (NetHunter chroot). DO NOT run casually.
# Usage: su -c 'sh /sdcard/Download/recon-full.sh [target_cidr]'
set -u
TARGET="${1:-192.168.0.0/24}"
TS="$(date +%Y%m%d-%H%M%S)"
BASE="/sdcard/Download/recon-full"
OUTDIR="$BASE/$TS"
CHROOT="/data/local/nhsystem/kali-arm64"
COUT="/mnt/recon"
mkdir -p "$OUTDIR" "$CHROOT$COUT"
mount --bind "$OUTDIR" "$CHROOT$COUT" 2>/dev/null || true
log(){ echo "[$(date +%H:%M:%S)] $*" | tee -a "$OUTDIR/recon.log"; }
cleanup(){ umount "$CHROOT$COUT" 2>/dev/null || true; }
trap cleanup EXIT

log "Target: $TARGET Out: $OUTDIR"
ip -4 a show wlan0 > "$OUTDIR/iface.txt" 2>&1
ip route > "$OUTDIR/route.txt" 2>&1

log "== host discovery (nmap -sn) =="
chroot "$CHROOT" /bin/sh -c "PATH=/usr/sbin:/usr/bin:/sbin:/bin nmap -sn $TARGET -oA $COUT/discovery" > "$OUTDIR/discovery.run" 2>&1
grep -Eo '([0-9]{1,3}\.){3}[0-9]{1,3}' "$OUTDIR/discovery.nmap" | sort -u > "$OUTDIR/live-hosts.txt"

if [ ! -s "$OUTDIR/live-hosts.txt" ]; then
  log "No hosts"
  exit 0
fi
cp "$OUTDIR/live-hosts.txt" "$CHROOT$COUT/live-hosts.txt"

log "== full tcp ports =="
chroot "$CHROOT" /bin/sh -c "PATH=/usr/sbin:/usr/bin:/sbin:/bin nmap -sS -p- -T4 -iL $COUT/live-hosts.txt -oA $COUT/tcp-all" > "$OUTDIR/tcp-all.run" 2>&1

log "== service/version/default scripts on top 1000 =="
chroot "$CHROOT" /bin/sh -c "PATH=/usr/sbin:/usr/bin:/sbin:/bin nmap -sS -sV -sC --top-ports 1000 -T4 -iL $COUT/live-hosts.txt -oA $COUT/svc-top1000" > "$OUTDIR/svc-top1000.run" 2>&1

log "== udp top 100 (slow) =="
chroot "$CHROOT" /bin/sh -c "PATH=/usr/sbin:/usr/bin:/sbin:/bin nmap -sU --top-ports 100 -T3 -iL $COUT/live-hosts.txt -oA $COUT/udp-top100" > "$OUTDIR/udp-top100.run" 2>&1

log "DONE $OUTDIR"
