# ADB / NetHunter access notes — KB2003 OnePlus 8T

Device: KB2003 / OnePlus8T_EEA  
Serial: `<serial>`  
Current local ADB: `C:\Program Files (x86)\Android\android-sdk\platform-tools\adb.exe`  
Current local fastboot: `C:\KEBAB\downloads\platform-tools-latest\platform-tools\fastboot.exe`

## PowerShell setup — only these 3 variables

```powershell
$adb      = 'C:\Program Files (x86)\Android\android-sdk\platform-tools\adb.exe'
$fastboot = 'C:\KEBAB\downloads\platform-tools-latest\platform-tools\fastboot.exe'
$s        = '<serial>'
```

`&` = run the program. No other variables used.

Paste this block in **every new PowerShell window**. Variables are per-session, not saved.

Quick check:

```powershell
$s
# must print: <serial>
```

If `$s` is empty, `adb -s shell ...` happens and adb reports `unknown command su -c ...`.

USB note: phone must be in **File transfer / MTP** and RSA prompt accepted. Charge-only/MIDI mode will not expose ADB.

---

## One-command jobs — copy/paste

### MAIN: Kali root shell over SSH — full terminal, colors, all tools

```powershell
& 'C:\KEBAB\scripts\kali-ssh.ps1'
```

No password. Lands in `/root` as root with full Kali PATH and `TERM=xterm-256color`.

Run one remote command without an interactive shell:

```powershell
& 'C:\KEBAB\scripts\kali-ssh.ps1' 'aircrack-ng --help'
```

The script starts `sshd`, creates `adb forward tcp:2222 tcp:22`, then logs in with key `C:\Users\<you>\.ssh\id_ed25519_kebab`.

### Fallback: direct chroot over adb — basic, no colors/job control

Setup once:

```powershell
& $adb -s $s push 'C:\KEBAB\scripts\kali-shell.sh' /data/local/tmp/kali-shell.sh
& $adb -s $s shell "su -c chmod 755 /data/local/tmp/kali-shell.sh"
```

Daily command:

```powershell
& $adb -s $s shell "su -c sh /data/local/tmp/kali-shell.sh"
```

Use only when SSH is broken.

### Android root shell — support only

```powershell
& $adb -s $s shell "su -c sh"
```

Not needed for pentest work; use only for Magisk/system fixes.

### One Kali command

Use the MAIN shell above and type the command there, or pass it as the script argument shown above.

### Push / pull

```powershell
& $adb -s $s push 'C:\KEBAB\scripts\recon.sh' /sdcard/Download/recon.sh
& $adb -s $s pull /sdcard/Download/recon C:\KEBAB\downloads\recon_from_phone
```

### Recon / wardrive

```powershell
& $adb -s $s shell "su -c 'sh /sdcard/Download/recon.sh 192.168.0.0/24'"
& $adb -s $s shell "su -c 'sh /sdcard/Download/wardriving/wardrive-scan.sh wlan0 scan'"
& $adb -s $s shell "su -c 'sh /sdcard/Download/wardriving/wardrive-kismet.sh wlan1'"
```

---

## Identity TLDR — why `adb shell whoami` = `shell`

`adb shell` logs into **Android** as Android user `shell`. It is not Kali and not root.  
`kali` is a user inside the **Kali chroot**. `su` means Android root. `chroot` means enter Kali rootfs.

| Access | Where you are | `whoami` | Use for |
|---|---|---|---|
| `adb shell` | Android userspace | `shell` | files, settings, packages, basic checks |
| `adb shell su -c sh` | Android userspace | `root` | Magisk, system files, debloat, strict root access |
| `ssh -p 2222 root@127.0.0.1` | Kali chroot | `root` | Kali tools, scripts, nmap, aircrack, metasploit |
| `ssh -p 2222 kali@127.0.0.1` | Kali chroot | `kali` | non-root Kali work |
| NetHunter Terminal | Kali chroot | usually `root` | on-device Kali work |
| fastboot | bootloader | no OS user | flashing/recovery only |

Quick checks:

```powershell
& $adb -s $s shell "id; whoami"
& $adb -s $s shell "su -c id; su -c whoami"
& $adb -s $s shell "su -c sh /data/local/tmp/kali-shell.sh"
# then type: whoami
```

Inside Kali, use `-c`, not `-lc`. `-l` loads chroot `/etc/profile`, which calls Android `/system/bin/id` and prints harmless errors. The launcher script sets the correct `PATH` before bash starts.

Practical rule:
- Android problem → `adb shell` / `su -c sh`
- Kali tool problem → SSH or NetHunter Terminal inside `/data/local/nhsystem/kali-arm64`
- Both are uid `0` when root, but they are different environments/views.

---

## ADB basics

```powershell
& $adb devices -l
& $adb -s $s get-state
& $adb -s $s shell getprop ro.build.display.id
& $adb -s $s shell getprop ro.product.model
& $adb -s $s shell ip -4 addr show wlan0
```

Current phone IP has been `<phone-ip>/24` on `wlan0`.

### Android shell

```powershell
& $adb -s $s shell "id"
& $adb -s $s shell "su -c id"
& $adb -s $s shell "su -c sh"
```

`su -c sh` gives root shell on Android when Magisk is active.

### Files

```powershell
& $adb -s $s push 'C:\KEBAB\scripts\recon.sh' /sdcard/Download/recon.sh
& $adb -s $s pull /sdcard/Download/recon /C:/KEBAB/downloads/recon_from_phone
```

### Apps / packages

```powershell
& $adb -s $s install -r 'C:\KEBAB\downloads\magisk\Magisk-v31.1.apk'
& $adb -s $s shell "pm list packages | grep -i nethunter"
& $adb -s $s shell "pm uninstall -k --user 0 <package>"
& $adb -s $s shell "cmd package install-existing <package>"
```

Debloat log is at `C:\KEBAB\downloads\debloat_run.txt`.

### Reboots

```powershell
& $adb -s $s reboot
& $adb -s $s reboot bootloader
& $adb -s $s reboot recovery
& $adb -s $s shell reboot -p
```

Fastboot will **not** show the device while Android is booted. To enter fastboot, use `adb reboot bootloader`.

---

## SSH over USB — quick access

**Correction:** PC → phone SSH uses `adb forward tcp:2222 tcp:22`.  
`adb reverse tcp:2222 tcp:22` is device → PC and does **not** work for this.

`adb forward tcp:2222 tcp:22` means:

- ADB opens `127.0.0.1:2222` on the **PC**.
- Traffic goes over USB to TCP `22` on the **phone**.
- That port is `sshd` inside the Kali chroot.
- No SSH exposure on WiFi/LAN.

### Prepare sshd — setup once

```powershell
& $adb -s $s push 'C:\KEBAB\scripts\kali-sshd.sh' /data/local/tmp/kali-sshd.sh
& $adb -s $s shell "su -c chmod 755 /data/local/tmp/kali-sshd.sh"
```

After every boot:

```powershell
& $adb -s $s shell "su -c sh /data/local/tmp/kali-sshd.sh"
# prints SSHD_READY + listener lines
```

### Connect

Preferred — one command:

```powershell
& 'C:\KEBAB\scripts\kali-ssh.ps1'
```

Manual equivalent:

```powershell
& $adb -s $s forward tcp:2222 tcp:22
& 'C:\Windows\System32\OpenSSH\ssh.exe' -i 'C:\Users\<you>\.ssh\id_ed25519_kebab' -p 2222 root@127.0.0.1
# fallback password: toor
```

Non-root Kali:

```powershell
& 'C:\Windows\System32\OpenSSH\ssh.exe' -p 2222 kali@127.0.0.1
# password: kali
```

Root key auth is already installed. First connect asks to store host key → type `yes`. Re-run `adb forward` after every phone reboot or ADB restart; `sshd` start is once per boot.

### Prompt artifacts fix — already applied

Ghost text / undeletable spaces came from `zsh-autosuggestions` plus empty locale over forwarded SSH. Fixed without changing the Kali theme:

- disabled `zsh-autosuggestions` only
- fallback `TERM=xterm-256color`, `LANG=C.utf8`, `LC_ALL=C.utf8`
- fallback `COLUMNS=120`, `LINES=30` when OpenSSH reports `0`

Patch source: `C:\KEBAB\scripts\fix_zsh_ssh.sh`  
Backup on device: `/root/.zshrc.bak-nhssh`

If artifacts ever reappear mid-session, press **Ctrl-P** in zsh to toggle the built-in one-line prompt.

### Stop / cleanup

```powershell
& $adb -s $s forward --remove tcp:2222
& $adb -s $s shell "su -c pkill sshd"
```

If an old reverse rule exists, remove it too:

```powershell
& $adb -s $s reverse --remove tcp:2222
```

### Fast checks

```powershell
# PC tunnel
& $adb -s $s forward --list

# Phone listener
& $adb -s $s shell "su -c 'ss -tlnp | grep :22'"
```

- `Connection refused` → `sshd` not running or forward missing.
- `Permission denied` → auth issue; defaults are `root/toor`, `kali/kali`.

---

## NetHunter specifics

Chroot path:

```sh
/data/local/nhsystem/kali-arm64
```

Enter chroot manually:

```sh
su
chroot /data/local/nhsystem/kali-arm64 /bin/bash
```

### SSH accounts

Verified on this device:

| User | Password |
|---|---|
| `root` | `toor` |
| `kali` | `kali` |

Change them before using LAN SSH:

```sh
passwd root
passwd kali
```

SSH daemon was present but not running by default. Host keys were missing until `ssh-keygen -A` is run.

### LAN SSH

Only after changing passwords:

```powershell
ssh root@<phone-ip>
```

Prefer USB forward SSH for pentests.

### NetHunter chroot tools

Check tools:

```sh
chroot /data/local/nhsystem/kali-arm64 /bin/sh -c 'PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin; command -v nmap; command -v airmon-ng; command -v kismet'
```

Installed/checked here:
- `/data/local/nhsystem/kali-arm64/usr/bin/nmap`
- `/data/local/nhsystem/kali-arm64/usr/bin/msfconsole`
- `/data/local/nhsystem/kali-arm64/usr/bin/kismet`
- `/data/local/nhsystem/kali-arm64/usr/bin/hcxdumptool`
- `/data/local/nhsystem/kali-arm64/usr/sbin/airmon-ng`
- `/data/local/nhsystem/kali-arm64/usr/sbin/airodump-ng`
- `/data/local/nhsystem/kali-arm64/usr/sbin/aireplay-ng`
- `hashcat` not found.

### Internal WiFi

Internal interface: `wlan0`, `phy0`.

Status on current OOS12 + Magisk boot:

- Managed scans work.
- Monitor mode is advertised by `iw phy`, but actual monitor mode fails:
  - `iw dev wlan0 set type monitor` -> `Operation not supported (-95)`
  - `wlan0mon` came up as `managed`, `txpower 0.00 dBm`
- Not usable for monitor/injection/handshake capture.
- Use an external adapter in monitor mode for real wardriving.

---

## Recon scripts

Local sources:
- `C:\KEBAB\scripts\recon.sh`
- `C:\KEBAB\scripts\recon-full.sh`

On phone:
- `/sdcard/Download/recon.sh`
- `/sdcard/Download/recon-full.sh`

Run quick scan:

```powershell
& $adb -s $s shell "su -c 'sh /sdcard/Download/recon.sh 192.168.0.0/24'"
```

Outputs:
- `/sdcard/Download/recon/<YYYYMMDD-HHMMSS>/`

Full recon exists but has not been run:

```powershell
& $adb -s $s shell "su -c 'sh /sdcard/Download/recon-full.sh 192.168.0.0/24'"
```

Outputs:
- `/sdcard/Download/recon-full/<YYYYMMDD-HHMMSS>/`

---

## Wardriving scripts

Local sources:
- `C:\KEBAB\scripts\wardriving\wardrive-scan.sh`
- `C:\KEBAB\scripts\wardriving\wardrive-kismet.sh`
- `C:\KEBAB\scripts\wardriving\wardrive-airodump.sh`
- `C:\KEBAB\scripts\wardriving\README.md`

On phone:
- `/sdcard/Download/wardriving/wardrive-scan.sh`
- `/sdcard/Download/wardriving/wardrive-kismet.sh`
- `/sdcard/Download/wardriving/wardrive-airodump.sh`
- `/sdcard/Download/wardriving/README.md`

Interface is the first argument.

### Managed scan / internal WiFi

```powershell
& $adb -s $s shell "su -c 'sh /sdcard/Download/wardriving/wardrive-scan.sh wlan0 scan'"
```

### Monitor-mode capability test

```powershell
& $adb -s $s shell "su -c 'sh /sdcard/Download/wardriving/wardrive-scan.sh wlan0 monitor-test'"
```

### External adapter

Find adapter interface:

```powershell
& $adb -s $s shell "su -c 'ip link; chroot /data/local/nhsystem/kali-arm64 /usr/sbin/iw dev'"
```

Assume adapter is `wlan1`:

```powershell
& $adb -s $s shell "su -c 'sh /sdcard/Download/wardriving/wardrive-scan.sh wlan1 monitor-test'"
& $adb -s $s shell "su -c 'sh /sdcard/Download/wardriving/wardrive-kismet.sh wlan1'"
& $adb -s $s shell "su -c 'sh /sdcard/Download/wardriving/wardrive-airodump.sh wlan1 all'"
```

Use `--no-monitor` if adapter is already in monitor mode.

Outputs:
- `/sdcard/Download/wardriving/scans/<timestamp>-<iface>-<mode>/`
- `/sdcard/Download/wardriving/kismet/<timestamp>-<iface>/`
- `/sdcard/Download/wardriving/airodump/<timestamp>-<iface>/`

---

## Root / Magisk notes

Magisk app: `C:\KEBAB\downloads\magisk\Magisk-v31.1.apk`  
Known patched boot: `C:\KEBAB\downloads\magisk\magisk_patched-31100_7iwok.img`

If Magisk says “not installed” or `su` disappears after an update, boot to fastboot and reflash patched boot:

```powershell
& $adb -s $s reboot bootloader
& $fastboot -s $s flash boot_a 'C:\KEBAB\downloads\magisk\magisk_patched-31100_7iwok.img'
& $fastboot -s $s reboot
```

If phone boots only to fastboot, reflash clean OOS12 slot-A boot chain from `C:\KEBAB\downloads\oos12\extracted\`:

```powershell
& $fastboot -s $s --disable-verity --disable-verification flash vbmeta_a 'C:\KEBAB\downloads\oos12\extracted\vbmeta.img'
& $fastboot -s $s --disable-verity --disable-verification flash vbmeta_system_a 'C:\KEBAB\downloads\oos12\extracted\vbmeta_system.img'
& $fastboot -s $s flash dtbo_a 'C:\KEBAB\downloads\oos12\extracted\dtbo.img'
& $fastboot -s $s flash boot_a 'C:\KEBAB\downloads\oos12\extracted\boot.img'
& $fastboot -s $s set_active a
& $fastboot -s $s reboot
```

Main recovery log: `C:\KEBAB\recovery_history.md`
