$path='C:\KEBAB\recovery_history.md'
$add=@"

## 2026-11-29 update - fastboot detected, commands timing out
- Applied no-reboot registry fix: added DeviceInterfaceGUID `{F72FE0D4-CBCB-407d-8814-9ED673D0DD6B}` to `HKLM\SYSTEM\CurrentControlSet\Enum\USB\VID_18D1&PID_D00D\<serial>\Device Parameters\DeviceInterfaceGUIDs`, then disable/enable device.
- `fastboot devices -l` now shows: `<serial>               fastboot` (both fastboot 36.0.0 and 37.0.3).
- `fastboot getvar ...` (product/unlocked/current-slot/slot-count/is-userspace/version-bootloader/secure/serialno/anti) all failed: `FAILED (AdbWriteEndpointSync failed: The semaphore timeout period has expired. (121))`.
- Current driver: `WinUSB` via Zadig/libwdi `oem68.inf`, `USBDevice`, `OK`. Detection works; command transport unstable.

## Next actions
1. Stabilize USB: unplug/replug, rear motherboard USB2 port, no hub, known-good data cable; power-cycle phone back to fastboot.
2. Recheck: `fastboot -s <serial> getvar product`, `unlocked`, `current-slot`, `slot-count`.
3. Only after confirmed identity/unlock/slot: consider flashing `dtbo.img`, `vbmeta.img`, `recovery.img` from `C:\KEBAB\downloads\2026-11-27\` per LineageOS kebab guide. Do not flash random MSM/EDL packages.
"@
Add-Content -Path $path -Value $add -Encoding utf8
Write-Output 'ok'
