# Wardriving scripts (NetHunter / KB2003)

All scripts take interface as argument. Run as root on device:

- `su -c 'sh /sdcard/Download/wardriving/wardrive-scan.sh [iface] [scan|monitor-test|kismet-cmd]'`
- `su -c 'sh /sdcard/Download/wardriving/wardrive-kismet.sh <iface> [--no-monitor]'`
- `su -c 'sh /sdcard/Download/wardriving/wardrive-airodump.sh <iface> [channel|all] [--no-monitor]'`

Outputs:
- `/sdcard/Download/wardriving/scans/<ts>-<iface>-<mode>/`
- `/sdcard/Download/wardriving/kismet/<ts>-<iface>/`
- `/sdcard/Download/wardriving/airodump/<ts>-<iface>/`

Notes:
- Internal `wlan0` on KB2003 stock/OOS12 boot: monitor mode advertised but not functional in our test (mon iface came up managed/0dBm). Use `scan` or `monitor-test`; expect monitor-test to fail on stock boot.
- External USB adapter: pass its iface (e.g. `wlan1`) and use `monitor-test`, `kismet`, or `airodump`. Add `--no-monitor` if adapter already in monitor mode.
- For wardriving GPS, enable Android GPS Provider/gpsd per Kali NetHunter Wardriving docs before Kismet.
