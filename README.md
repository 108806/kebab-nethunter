# kebab-nethunter

Field notes and scripts from running **Kali NetHunter** on a **OnePlus 8T (codename `kebab`, KB2003 EU)**.

Written as a working log rather than a tutorial — what was tried, what broke, and the command that actually worked. Useful if you're doing the same recovery on the same device, or if you want the wireless/mobile recon workflow without re-deriving it.

---

## Device state

| | |
|---|---|
| Device | OnePlus 8T `kebab`, KB2003 (EU) |
| ROM | OxygenOS 12 `KB2003_11_C.33` |
| Bootloader | unlocked |
| Root | Magisk |
| Chroot | Kali NetHunter at `/data/local/nhsystem/kali-arm64` |
| Access | SSH over USB (`adb forward tcp:2222 tcp:22`) |

## What works

- `wlan0` in managed mode, scanning and monitor mode
- Packet capture with `hcxdumptool` / `hcxtools` (PMKID workflow in `hcx.md`)
- Wardriving with `airodump-ng` and Kismet (see `scripts/wardriving/`)
- Full Kali chroot with SSH as the primary shell

## What doesn't

- Packet injection and PMKID capture on the internal radio — the driver won't do it.
- An external USB adapter is required for real monitor mode and injection.

## Layout

| Path | Contents |
|---|---|
| `adb.md` | Day-to-day ADB / SSH / NetHunter commands, recon, wardriving, recovery |
| `hcx.md` | `hcxdumptool` 8.1.0 PMKID and hash workflow |
| `recovery_history.md` | Full recovery timeline and current state |
| `scripts/` | PowerShell and shell helpers (see below) |
| `downloads/` | Package inventories, debloat candidates, `fastboot getvar` dump |

**Scripts**

| Script | Purpose |
|---|---|
| `kali-ssh.ps1` | Start sshd, forward port 2222, connect as root |
| `kali-sshd.sh` | Start sshd inside the chroot |
| `kali-shell.sh` | Fallback direct chroot shell |
| `kali_backup.sh` | Back up the chroot to `/sdcard/Download/nh-backups/` |
| `kali_upgrade.sh` | Conservative `apt upgrade` inside the chroot |
| `recon.sh`, `recon-full.sh` | Network recon helpers |
| `wardriving/` | Wardrive tooling for airodump-ng and Kismet |
| `run_debloat.ps1`, `classify_debloat.ps1` | Package debloat planning |
| `flash_oos12_*.ps1` | fastboot flash sequences for OOS12 |

## Expected layout

Scripts assume the working tree is at `C:\KEBAB`:

```text
C:\KEBAB\
├── scripts\
├── downloads\
└── hcx\
```

If you clone elsewhere, adjust the `$root` / `$dir` paths at the top of the PowerShell scripts.

## Quick start

```powershell
# 1. phone connected over USB, USB debugging on
adb devices

# 2. start the Kali chroot and connect
& 'C:\KEBAB\scripts\kali-ssh.ps1'
```

SSH keys are expected at `C:\Users\<you>\.ssh\id_ed25519_kebab`. The chroot's default
`root:toor` password works as a fallback — change it before exposing anything.

## Scope and safety

Everything here is against hardware I own. Flashing images and unlocking bootloaders
wipes data and can brick the device — understand each command before running it, and
never flash an image you haven't checksum-verified against the vendor or LineageOS source.

The wireless tooling is for capturing traffic on networks you own or are authorised to
test. Wardriving passively collects SSIDs and BSSIDs; the legal position on that varies
by jurisdiction, so know yours.

## Not committed

| Path | Why |
|---|---|
| `downloads/*.zip`, `*.img` | OTA images and platform tools, 12+ GB |
| `manual/` | Large manual OTA archives |
| `hcx/` | Upstream `hcxdumptool` / `hcxtools` clones — URLs are in `hcx.md` |
