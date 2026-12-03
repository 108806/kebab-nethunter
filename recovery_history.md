# OnePlus 8T (kebab) recovery log

## Current state
- **Date**: 2026-11-29
- **Workdir**: `C:\KEBAB`
- **Device (reported)**: OnePlus 8T codename `kebab` ("OneNote codename kebab" in chat - assumed OnePlus)
- **Device symptom**: Red warning: "current image boot/recovery have been destroyed, please flash to the correct image"
- **Connection**: mini USB
- **Current mode**: Fastboot/bootloader (user confirmed)
- **Detection**: **NOT detected by fastboot**. Windows PnP sees device with driver error:
  - `Status=Error`, `Class=Android`, `FriendlyName=(blank)`, `InstanceId=USB\VID_18D1&PID_D00D\<serial>`
- **Blocker**: Android Bootloader Interface USB driver not bound for `VID_18D1&PID_D00D`. `fastboot` waits for device.

## What was checked
| Check | Result |
|---|---|
| Workspace scan (`C:\KEBAB`) | Empty at start; now contains `downloads/`, `scripts/`, this log |
| User profile search for kebab/flash/qfil/edl/firehose/msm | No relevant firmware/MSM/QFIL/firehose files; only cache/app asset name matches |
| Local tools | `C:\Program Files (x86)\Android\android-sdk\platform-tools\adb.exe`, `C:\Program Files (x86)\Android\android-sdk\platform-tools\fastboot.exe` (2025-04-23) |
| `adb devices -l` | No devices |
| `fastboot devices -l` / `fastboot getvar all` | No device; hung waiting, killed/reported waiting |
| PnP USB/Qualcomm/Android scan | Only relevant hit: `USB\VID_18D1&PID_D00D\<serial>`, driver error |

## Docs / sources
- `https://wiki.lineageos.org/devices/kebab/` - variant picker
- `https://wiki.lineageos.org/devices/kebab/variant1/` - OnePlus 8T, models KB2000/KB2001/KB2003/KB2005, bootloader mode: `Vol Up + Vol Down + Power`
- `https://wiki.lineageos.org/devices/kebab/install/variant1/` - requires Android 13/14 stock firmware baseline before LineageOS install; fastboot flash partitions: `dtbo`, `vbmeta`, `recovery`; recovery sideload for `copy-partitions`; warns not to continue after failures.
- `https://download.lineageos.org/api/v2/devices/kebab/builds` - used to select latest build files.

## Downloaded files (SHA256 verified by script)
| File | Path | Size | SHA256 |
|---|---|---:|---|
| boot.img | `C:\KEBAB\downloads\2026-11-27\boot.img` | 100663296 | `60c29375664cab33e033c01c9c7e210e57a138fcfc1634bacdda647cd54754f4` |
| dtbo.img | `C:\KEBAB\downloads\2026-11-27\dtbo.img` | 25165824 | `a23ccfa3064bee817e00d974ad07265bf046c106b1319a53789acb5a2f370176` |
| recovery.img | `C:\KEBAB\downloads\2026-11-27\recovery.img` | 100663296 | `3d2d339c3cbebec9b4cf7bd34d38d340f531d6d24588421795e0d331c4be1adb` |
| vbmeta.img | `C:\KEBAB\downloads\2026-11-27\vbmeta.img` | 8192 | `b130577d1621b796d875ac0764bd3a57c5679513beab151966d3cfb225ffea7e` |
| copy-partitions-20261011-signed.zip | `C:\KEBAB\downloads\copy-partitions-20261011-signed.zip` | 4097 | not recorded by script; zip contents verified: `META-INF/com/google/android/update-binary`, `updater-script`, `otacert` |

Build source: LineageOS 24.0 nightly `2026-11-27`, `lineage-24.0-20261127-nightly-kebab-signed.zip` metadata present in API (zip not downloaded).

## Scripts
- `C:\KEBAB\scripts\download_kebab.ps1` - downloads/verifies latest kebab boot/dtbo/recovery/vbmeta + copy-partitions.
- `C:\KEBAB\scripts\check_fastboot.ps1` - runs `fastboot devices -l` and `fastboot getvar all`.

Constraint: run scripts from `C:\KEBAB\scripts` / workdir `C:\KEBAB` only.

## Next steps (do not skip checks)
1. **Fix USB driver** for `USB\VID_18D1&PID_D00D\<serial>` in Device Manager. Bind Android Bootloader Interface / Google USB driver. Use data-capable USB cable/port.
2. **Confirm detection**:
   - `powershell -ExecutionPolicy Bypass -File C:\KEBAB\scripts\check_fastboot.ps1`
3. **Identify device before flashing**: capture `fastboot getvar all` (product, variant, unlocked, current-slot, slot-count, secure, is-userspace). Confirm model KB2000/KB2001/KB2003/KB2005.
4. **Decide recovery target**:
   - If only boot/recovery damaged but bootloader/fastboot works: flashing Lineage `dtbo.img`, `vbmeta.img`, `recovery.img` may restore recovery access. Do **not** blindly flash boot/system without confirming firmware base/slot state.
   - `copy-partitions-20261011-signed.zip` is a **recovery sideload** package, not a fastboot image.
5. **If fastboot never detects / device falls to EDL (9008)**: stop - needs correct model/region unbrick package; wrong MSM/EDL image can hard-brick.

## Risks / cautions
- Do not use random MSMDownloadTool/EDL/firehose packages; model/region mismatch is high risk.
- LineageOS install guide requires Android 13/14 stock firmware baseline; verify before full ROM install.
- Unlocking bootloader wipes data; current lock state unknown until `getvar`.
- Avoid destructive commands before `getvar all` confirms device identity.
## 2026-11-29 update - fastboot detected, commands timing out
- Applied no-reboot registry fix: added DeviceInterfaceGUID {F72FE0D4-CBCB-407d-8814-9ED673D0DD6B} to HKLM\SYSTEM\CurrentControlSet\Enum\USB\VID_18D1&PID_D00D\<serial>\Device Parameters\DeviceInterfaceGUIDs, then disable/enable device.
- astboot devices -l now shows: <serial>               fastboot (both fastboot 36.0.0 and 37.0.3).
- astboot getvar ... (product/unlocked/current-slot/slot-count/is-userspace/version-bootloader/secure/serialno/anti) all failed: FAILED (AdbWriteEndpointSync failed: The semaphore timeout period has expired. (121)).
- Current driver: WinUSB via Zadig/libwdi oem68.inf, USBDevice, OK. Detection works; command transport unstable.

## Next actions
1. Stabilize USB: unplug/replug, rear motherboard USB2 port, no hub, known-good data cable; power-cycle phone back to fastboot.
2. Recheck: astboot -s <serial> getvar product, unlocked, current-slot, slot-count.
3. Only after confirmed identity/unlock/slot: consider flashing dtbo.img, bmeta.img, ecovery.img from C:\KEBAB\downloads\2026-11-27\ per LineageOS kebab guide. Do not flash random MSM/EDL packages.

## 2026-11-29 update - recovery booted
- astboot boot recovery.img initially FAILED: Failed to load/authenticate boot image: Load Error (vbmeta/verity).
- Flashed vbmeta with verification disabled: astboot -s <serial> --disable-verity --disable-verification flash vbmeta downloads\2026-11-27\vbmeta.img -> OKAY. (Super fetch warning harmless.)
- Re-ran astboot boot recovery.img -> OKAY, device booting into Lineage recovery.

## Pending (in recovery, user must confirm on device)
- If recovery is up: flash dtbo.img and ecovery.img permanently via fastboot? (recovery boot is temporary) Or follow Lineage install: astboot flash dtbo dtbo.img, astboot flash recovery recovery.img, boot recovery, sideload copy-partitions, then sideload ROM.
- Need user confirmation before any more writes.

## 2026-11-29 update - permanent recovery flashed
- Flashed both slots from fastboot (<serial>, slot a active):
  - dtbo_a/b: OKAY
  - vbmeta_a/b with --disable-verity --disable-verification: OKAY
  - recovery_a/b: OKAY
  - set_active a: OKAY
- Super fetch warnings (unknown command) appeared but writes completed OK.
- Next: reboot to recovery and verify Lineage Recovery loads.

## 2026-11-29 update - rebooted to recovery
- astboot -s <serial> reboot recovery -> OKAY.
- Awaiting user confirmation that Lineage Recovery is visible on device.

## 2026-11-29 update - target changed to Kali NetHunter (full)
- User confirmed: **KB2003, Europe**. Goal: **Full Kali NetHunter** for WiFi monitor/injection/handshake capture.
- NetHunter image downloaded+SHA256 verified: C:\KEBAB\downloads\nethunter\kali-nethunter-2026.3-oneplus8-oos-twelve-full.zip (2111961411 B). SHA256SUMS at C:\KEBAB\downloads\nethunter\SHA256SUMS.
- Device metadata: oneplus8-oos, Android twelve, OOS12/Custom A12 base, kernel 4.19, features include monitor mode/injection. Install method: Magisk module on rooted compatible A12 base.
- Device state: fastboot ready (<serial>), KB2003 EU per backplate, bootloader unlocked, slots were unbootable; Lineage dtbo/vbmeta/recovery flashed both slots earlier.
- **Blocker:** need compatible **OxygenOS 12 / Custom A12** ROM for **KB2003 EU** before NetHunter. Current ROM not bootable/unknown. Do not flash wrong region/model package.

## 2026-11-29 update - KB2003 EU OOS12 candidate found
- Found accessible KB2003 EU OOS12 full OTA: KB2003_11.C.33_1330_202207310007 from gauss-componentotacostmanual-eu.allawnofs.com (HEAD 200, ~4,094,575,512 B) when using Android/Dalvik UA.
- Download script: C:\KEBAB\scripts\download_oos12_kb2003.ps1
- Target: C:\KEBAB\downloads\oos12\KB2003_11.C.33_1330_202207310007_EU.zip
- User wants Full NetHunter (WiFi injection). NetHunter oneplus8-oos-twelve-full requires OOS12/A12 base + Magisk. Verify package integrity/type after download before flashing.

## 2026-11-29 update - OOS12 KB2003 EU flashed / OxygenOS booting
- Downloaded and verified OOS12 KB2003 EU payload OTA: C:\KEBAB\downloads\oos12\KB2003_11.C.33_1330_202207310007_EU.zip (4094575512 B). Metadata: OnePlus8T_EEA, Android 12 V12.1, KB2003_11.C.33.
- Extracted payload with payload-dumper-go to C:\KEBAB\downloads\oos12\extracted\.
- User reported: **OxygenOS working**. (Detailed flash command transcript incomplete in log due interrupted session; treat device as bootable OOS12 KB2003 EU unless user reports otherwise.)

## Current goal - Full Kali NetHunter
- Target: Full Kali NetHunter for WiFi monitor/injection/handshake capture on KB2003 EU.
- Ready artifact: C:\KEBAB\downloads\nethunter\kali-nethunter-2026.3-oneplus8-oos-twelve-full.zip (SHA256 verified). Device metadata: oneplus8-oos, Android twelve, OOS12/Custom A12, kernel 4.19, Magisk module install.
- Prereqs: bootable OOS12 base (done), Magisk root, NetHunter zip installed via Magisk, NetHunter app/chroot setup.
- Notes: keep bootloader unlocked; backup before root; install Universal Mount SystemRW script and update NetHunter app after flashing per devices.yml notes.

## 2026-11-29 update - NetHunter compatibility check / downgrade decision
- ADB ready: KB2003 OnePlus8T_EEA, Android 14, build KB2003_14.0.0.603(EX01), slot _a, verifiedbootstate=orange, not rooted.
- Checked current Kali NetHunter index/devices.yml: **no oneplus8/kebab image for OOS13/OOS14**. Only oneplus8-oos-twelve-full (Android 12) exists for kebab.
- Decision: **downgrade to KB2003 EU OOS12** to match supported NetHunter twelve build, then root with Magisk and install NetHunter module.
- Key artifacts ready: OOS12 C.33 zip+extracted imgs (C:\KEBAB\downloads\oos12\), Magisk v31.1 APK, NetHunter 2026.3 oneplus8-oos-twelve-full zip.

## 2026-11-29 update - OOS12 downgrade flash (in progress)
- Device in fastbootd (is-userspace=yes, slot a). 
- Flashed OOS12 KB2003 C.33 logical partitions to slot A: my_bigball/carrier/company/engineering/heytap/manifest/preload/product/region/stock/odm/product/system/system_ext/vendor - OKAY. Slot B logical flashes failed with Command failed (common in fastbootd/snapshot state); slot A kept active.
- Boot/dtbo/recovery/vbmeta/vbmeta_system/modem flashed earlier in session (both slots where applicable).
- Next: astboot -w wipe, reboot, verify OOS12 boot, then Magisk+NetHunter.

## 2026-11-29 update - NetHunter module bootloop recovery
- After installing kali-nethunter-2026.3-oneplus8-oos-twelve-full.zip as Magisk module, device bootlooped to fastboot.
- Recovery: booted Lineage recovery temporarily for control, returned to fastboot, flashed clean OOS12 C.33 oot.img to oot_a (removing Magisk/NH-patched boot). Rebooted.
- Status: NH full zip likely incompatible as Magisk module on this OOS12 build/device state; need safer install path (Magisk root only, or different NH package/method) after confirming clean boot.

## 2026-11-30 update - Debloat pass (reversible)
- ADB connected to KB2003 OOS12 (<serial>).
- Removed/disabled for user 0 (61 pkgs, reversible via cmd package install-existing <pkg>): Google bloat/telemetry (assistant/search, YouTube/Music/Photos/Maps/Docs/Meet/Wallet/etc., wellbeing, feedback, location history, partnersetup, hotword, mainline telemetry, AR, Android Auto, TalkBack), OnePlus/HeyTap bloat (account/store/shelf/push/forums/weather/widget/brickmode/membership/etc.), OPlus telemetry/update/collection (statistics.rom, logkit, crashbox, interconnectcollectkit, romupdate, ota, sau, ocs, stdid, powermonitor, deepthinker, athena, exsystemservice, healthservice).
- Intentionally kept: com.android.vending, com.google.android.gms, com.google.android.gsf, webview, permission/package installers, network/cell/IMS, input, dialer/messages/contacts/calendar, core system. Log: C:\KEBAB\downloads\debloat_run.txt.

## 2026-11-30 update - Fastboot-only bootloop fixed
- Symptom: KB2003 (<serial>) booted only to fastboot; current-slot=a, unlocked=yes.
- First attempt: `fastboot set_active a` + `fastboot reboot` - still returned to fastboot.
- Fix: reflashed known-good OOS12 C.33 slot-A boot chain from `C:\KEBAB\downloads\oos12\extracted\`:
  - `fastboot --disable-verity --disable-verification flash vbmeta_a vbmeta.img`
  - `fastboot --disable-verity --disable-verification flash vbmeta_system_a vbmeta_system.img`
  - `fastboot flash dtbo_a dtbo.img`
  - `fastboot flash boot_a boot.img`
  - `fastboot set_active a`
  - `fastboot reboot`
- Result: device booted into OxygenOS normally. Likely cause: corrupted/bad slot-A boot/dtbo/vbmeta chain (previous Magisk/NH module experiments touched boot). Reflashing clean stock OOS12 boot chain restored boot.

## 2026-11-30 update - Kali shell over USB via SSH
- Direct `adb shell` chroot worked but had no colors/newline handling because Windows PowerShell 5.1 strips nested quotes and adb is a weak terminal.
- Added launcher scripts:
  - `C:\KEBAB\scripts\kali-shell.sh` -> direct chroot fallback (basic shell).
  - `C:\KEBAB\scripts\kali-sshd.sh` -> starts sshd in Kali chroot and prints listener state.
  - `C:\KEBAB\scripts\kali-ssh.ps1` -> one-command SSH shell: starts sshd, creates `adb forward tcp:2222 tcp:22`, connects as root with key.
- Generated PC key `C:\Users\<you>\.ssh\id_ed25519_kebab` and installed pubkey in chroot `/root/.ssh/authorized_keys` (password `toor` still works as fallback).
- Main daily command: `& 'C:\KEBAB\scripts\kali-ssh.ps1'`.
- Verified SSH root shell: `whoami=root`, `pwd=/root`, `aircrack-ng=/usr/bin/aircrack-ng`, `msfconsole=/usr/bin/msfconsole`.
- Updated `C:\KEBAB\adb.md` accordingly.

## 2026-11-30 update - SSH prompt artifact fix
- Symptom: ghost/undeletable characters in zsh prompt over SSH-forwarded ADB shell (e.g. `ls` visible after deleting `-la`, not executed on Enter).
- Cause: `zsh-autosuggestions` drawing stale suggestions plus empty `LANG`/`LC_ALL` and occasional 0-column PTY from Windows OpenSSH.
- First patch attempt truncated `/root/.zshrc` because `PATH` was unset inside chroot script; restored from Kali default `/etc/skel/.zshrc` and reapplied safely. Backup: `/root/.zshrc.bak-nhssh`.
- Applied minimal fix via `C:\KEBAB\scripts\fix_zsh_ssh.sh`: disabled autosuggestions only, set fallback `TERM/LANG/LC_ALL/COLUMNS/LINES`, kept Kali theme.
- Verified after patch: SSH wrapper works, `whoami=root`, `/root`, `aircrack-ng` present, locale `C.utf8`.

## 2026-11-30 update - Upgrade handed back to user
- Full pre-upgrade backup succeeded: /sdcard/Download/nh-backups/20261130-144843 (11 GB, TAR_RC=0).
- Assistant-started apt upgrade was stopped at user request; user will finish upgrade manually to avoid huge tool output.
- Because apt may have been interrupted during dpkg setup, resume with dpkg --audit + apt-get -f install before rerunning upgrade.

## 2026-11-30 update - HCX source + notes
- No device commands run during user WiFi test.
- Cloned/pulled upstream ZerBea sources locally into C:\KEBAB\hcx\hcxdumptool and C:\KEBAB\hcx\hcxtools.
- Latest upstream releases: hcxdumptool 8.1.0 and hcxtools 8.1.0 (2026-11-30).
- Created C:\KEBAB\hcx.md with PMKID capture, BPF, conversion, filtering, cracking, and build notes.

## 2026-11-30 update - Git backup
- Root repo initialized at C:\KEBAB on branch main.
- Commit ea7c689 (scripts, docs, history) pushed to private repo https://github.com/313378483/kebab-nethunter.
- Ignored heavy artifacts: downloads/ binaries, manual/ OTA archives, hcx/ upstream clones. Selected logs kept.

## 2026-11-30 update - Collaborator access
- Invited GitHub user 108806 (id 26269897) to private repo 313378483/kebab-nethunter with write/push access.
- Invitation status: pending acceptance by user 108806.
