#!/system/bin/sh
# recon.sh - quick LAN recon (NetHunter chroot)
# Usage: su -c 'sh /sdcard/Download/recon.sh [target_cidr]'
set -u
TARGET="${1:-192.168.0.0/24}"
TS="$(date +%Y%m%d-%H%M%S)"
BASE="/sdcard/Download/recon"
OUTDIR="$BASE/$TS"
CHROOT="/data/local/nhsystem/kali-arm64"
COUT="/mnt/recon"
mkdir -p "$OUTDIR" "$CHROOT$COUT"
mount --bind "$OUTDIR" "$CHROOT$COUT" 2>/dev/null || true
log(){ echo "[$(date +%H:%M:%S)] $*" | tee -a "$OUTDIR/recon.log"; }
cleanup(){ umount "$CHROOT$COUT" 2>/dev/null || true; }
trap cleanup EXIT

log "Target: $TARGET  Out: $OUTDIR"
log "== iface/route =="
ip -4 a show wlan0 > "$OUTDIR/iface.txt" 2>&1
ip route > "$OUTDIR/route.txt" 2>&1
cat /proc/net/arp > "$OUTDIR/arp.txt" 2>&1

log "== nmap ping sweep =="
chroot "$CHROOT" /bin/sh -c "PATH=/usr/sbin:/usr/bin:/sbin:/bin nmap -sn $TARGET -oN $COUT/nmap-ping.txt" > "$OUTDIR/nmap-ping.run" 2>&1

log "== extract live hosts =="
grep -Eo '([0-9]{1,3}\.){3}[0-9]{1,3}' "$OUTDIR/nmap-ping.txt" | sort -u > "$OUTDIR/live-hosts.txt"

log "== nmap top ports on live hosts =="
if [ -s "$OUTDIR/live-hosts.txt" ]; then
  cp "$OUTDIR/live-hosts.txt" "$CHROOT$COUT/live-hosts.txt"
  chroot "$CHROOT" /bin/sh -c "PATH=/usr/sbin:/usr/bin:/sbin:/bin nmap -sS -sV --top-ports 100 -T4 -iL $COUT/live-hosts.txt -oN $COUT/nmap-top100.txt" > "$OUTDIR/nmap-top100.run" 2>&1
else
  echo "No live hosts found" > "$OUTDIR/nmap-top100.txt"
fi

log "== gateway quick =="
GW=$(ip route | awk '/default/{print $3; exit}')
echo "$GW" > "$OUTDIR/gateway.txt"
if [ -n "$GW" ]; then
  chroot "$CHROOT" /bin/sh -c "PATH=/usr/sbin:/usr/bin:/sbin:/bin nmap -sV -p 53,80,443,8080,8443 $GW -oN $COUT/nmap-gateway.txt" > "$OUTDIR/nmap-gateway.run" 2>&1
fi

log "DONE. Summary: $OUTDIR"
ls -la "$OUTDIR" > "$OUTDIR/ls.txt"
