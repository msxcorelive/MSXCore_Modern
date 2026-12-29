# MSXCore Modern

**English** | [Español](README.es.md)

MSXCore Modern is a Debian 13 (`trixie`) live system and installer for MSX
emulation on 64-bit PCs. It replaces the old openbox kiosk with a lightweight
LXDE desktop, ships **openMSX 22.0**, boots straight into a working session,
and includes a simple Calamares installer, Samba sharing and a local web
manager for the `MSXMEDIA` files.

No proprietary MSX ROMs are included: the built-in machines and the
extensions use free C-BIOS 0.38 firmware.

## Other MSXCore variants

MSXCore has three variants depending on the architecture and the type of computer:

- **MSXCore amd64** ([msxcorelive/MSXCore](https://github.com/msxcorelive/MSXCore)):
  minimalist 64-bit kiosk based on Debian 13 with **openMSX 19.1**, aimed at
  64-bit PCs from 2012 onwards and compatible with computers without OpenGL 2
  (Mesa llvmpipe). It is a live system without a desktop; its integrated text-mode
  installer in the boot menu writes the image to a USB stick or an internal disk.
  Boots on legacy BIOS and x64 UEFI.
- **MSXCore x86** ([msxcorelive/MSXCore_x86](https://github.com/msxcorelive/MSXCore_x86)):
  minimalist 32-bit kiosk based on Debian 12 with **openMSX 19.1**, aimed at very
  old hardware (from Socket 478 / Pentium 4) and compatible with computers without
  OpenGL 2 (Mesa llvmpipe). It is a live system without a desktop; its integrated
  text-mode installer in the boot menu writes the image to a USB stick or an
  internal disk. Boots on legacy BIOS and 32-bit UEFI (IA32).

## Hardware requirements

Guideline figures based on Debian 13 (amd64); actual needs vary with openMSX,
LXDE and active services:

| Use | Minimum RAM | Recommended RAM | Disk |
| --- | --- | --- | --- |
| With desktop (LXDE + openMSX) | 2 GiB | 4 GiB | 10 GiB |

- **CPU**: 64-bit x86_64 (amd64/Intel 64) processor; Debian 13 recommends a
  Pentium 4 at 1 GHz as the minimum for a desktop system.
- **Graphics**: Xorg/VGA-compatible adapter; OpenGL 2 is recommended for
  openMSX 22 (software rendering is used when GLX is not functional). 4:3 and
  widescreen monitors are supported.
- **Boot**: legacy BIOS or x64 UEFI (Secure Boot must be disabled).
- **Storage**: 10 GiB to install the desktop system; the live USB image needs a
  stick of at least 4 GB (ISO plus the 1,024 MiB `MSXMEDIA` partition by
  default). To use `msxpersistence` efficiently, prefer a USB 3 or higher
  device; without persistence any USB device works.
- **Input and sound**: PS/2 or USB keyboard and mouse; ALSA-compatible sound
  card.
- **Network** (optional): Ethernet or Wi-Fi adapter for Samba, the web manager
  and Synaptic/Firefox; not required for basic openMSX use.

## Main features

| Component | What it provides |
| --- | --- |
| Base system | Debian 13 `trixie` amd64 live image, BIOS and UEFI boot, `systemd` |
| Emulator | openMSX **22.0** official Linux x86_64 binary in `/opt/openmsx22` with wrapper `/usr/bin/openmsx` |
| Built-in machines | `C-BIOS_MSX1` (default), `C-BIOS_MSX2`, `C-BIOS_MSX2+` and `C-BIOS_MSXturboR` (C-BIOS 0.38, 60 Hz) |
| Disk and expansion support | C-BIOS 0.38 extensions `C-BIOS_Disk`, `C-BIOS_Disk_2drives`, `C-BIOS_MSX-DOS2` and `C-BIOS_MSX-MUSIC`; `.dsk`, `.dmk` and `.fdi` open with `C-BIOS_Disk` |
| Desktop | LXDE + LightDM autologin, LXPanel (System theme), PCManFM, LXTerminal, Mousepad, LXPolkit |
| Wallpaper | MSXCore background stretched to fill the whole screen |
| File manager | The `MSXMEDIA` shortcut opens the MSXMEDIA folder in PCManFM; at session start only openMSX 22 launches automatically in fullscreen |
| Wait cursor | MSXCore cursor theme: the approved icon with its orange cursor blinking (slow for generic wait, fast while working) |
| Docs folder | `Docs/` on the desktop with a user guide in English (`README.md`) and Spanish (`README.es.md`) |
| File associations | Double-click MSX files in PCManFM to open them with openMSX 22 (`msx-open`) |
| Installer | Calamares with a short sequence: welcome, locale, keyboard, disk, user, summary, install, finish; English by default (`en_US.UTF-8`); boot menu entry *Install MSXCore Modern (Calamares)* |
| Browser | Firefox ESR (`firefox-esr`) with a desktop icon and panel launcher |
| App manager | Synaptic (`synaptic`) with a panel launcher |
| Network tools | NetworkManager tray applet (`nm-applet`) and Network Connections (`nm-connection-editor`) to configure wired and Wi-Fi adapters, with a panel launcher |
| Language | System and installer UI default to English (`en_US.UTF-8`); Spanish (`es_ES.UTF-8`) is available in the installer language list |
| Shared folder | FAT32 `MSXMEDIA` partition in the USB `.img`; live Samba share is guest read/write as `msx`, installed system requires the user created by the installer |
| Web manager | `http://msxcore.local/` to manage `MSXMEDIA` files; live login `msx` / `msxcore`, installed system login is the user created by the installer |
| USB and local disks | udev auto-mount of `MSXMEDIA` and other USB sticks as subfolders; NTFS via kernel `ntfs3`; local HDD/SSD partitions are mounted under `MSXMEDIA/LOCALDISK` |
| Media folder | `ROM/`, `CAS/`, `DSK/`, `UTILES/`, `SYSBIOS/` (`machines/`, `extensions/`, `systemroms/` for openMSX) and `LOCALDISK/` (local HDD/SSD partitions) |

## Downloads

Builds are published in the GitHub Releases of
[`msxcorelive/MSXCore_Modern`](https://github.com/msxcorelive/MSXCore_Modern/releases):

| File | Description |
| --- | --- |
| `msxcore-modern-amd64.iso` | Hybrid live ISO (CD/DVD or USB, BIOS and UEFI) with the installer |
| `msxcore-modern-amd64.img` | Bootable USB image: the ISO plus a FAT32 `MSXMEDIA` data partition |
| `msxcore-modern-amd64.img.sha256` | SHA-256 checksum for the `.img` |
| `build.log` | Build log attached to CI releases |
| `MSXCore-WinStaller-modern-amd64.exe` | Windows installer for MSXCore Modern (synced from MSXCoreInstalers when available) |
| `MSXCore-LinuxStaller-modern-amd64.AppImage` | Linux installer for MSXCore Modern (synced from MSXCoreInstalers when available) |

Release tags use the `modern-YYYYMMDD-HHMMSS` format. The WinStaller and
LinuxStaller variants for MSXCore Modern are built in
[`msxcorelive/MSXCoreInstalers`](https://github.com/msxcorelive/MSXCoreInstalers);
the daily sync workflows copy their assets into each matching `modern-*`
Release of this repository only when the asset is not already present. You can
also write `.iso` or `.img` directly as explained below.

## Quick start

- **Windows/Linux installer:** when present in the Release, use
  `MSXCore-WinStaller-modern-amd64.exe` or
  `MSXCore-LinuxStaller-modern-amd64.AppImage` to write MSXCore Modern to a USB
  drive or internal disk; they rebuild `MSXMEDIA` with the new tree
  (`ROM/CAS/DSK/UTILES/SYSBIOS/LOCALDISK`, `README.TXT`/`LEEME.TXT`,
  `SYSBIOS/extensions`, bilingual `SYSBIOS/README.TXT` and the RainBIOS
  device) and can add optional ext2 `msxpersistence`.
- **Optional persistence:** the installers can create an ext2 `msxpersistence`
  partition. To use persistence efficiently, prefer a high-speed USB device
  (USB 3 or higher); without persistence, any USB device can be used.
- **Internal disk:** write `msxcore-modern-amd64.iso` to a USB stick, boot it
  and choose *Install MSXCore Modern (Calamares)* in the boot menu (or use
  the desktop/panel launcher, or run `sudo calamares`). The installer erases
  the selected disk and installs MSXCore Modern on it (see
  [Integrated installer (Calamares)](#integrated-installer-calamares)).
- **Live session:** boot the `.iso` or the `.img` and wait for the LXDE desktop.
  Only openMSX 22 starts automatically in fullscreen (F11/Alt+Enter toggles
  it); press F8 for the MSXCore menu. The `MSXMEDIA` shortcut only opens the
  MSXMEDIA folder in PCManFM, and the `openMSX 22` shortcut only starts
  openMSX. The bottom panel uses the desktop System theme and has buttons for
  `MSXMEDIA`, `openMSX 22`, `Install MSXCore`, PCManFM, Firefox ESR, Synaptic
  Package Manager and Network Connections.
- **USB stick with data:** use `msxcore-modern-amd64.img`. It contains the
  `MSXMEDIA` FAT32 partition, mounted at `/home/msx/msx-media`, so you can
  copy ROMs/CAS/DSK files from any computer (Windows, macOS, Linux) and use
  them immediately in openMSX.

### Writing the image

- Linux/macOS: `sudo dd if=msxcore-modern-amd64.img of=/dev/sdX bs=4M status=progress conv=fsync`
  (or use `.iso` for a CD/DVD or a simple live USB).
- Windows: Rufus in **DD mode** (or Win32DiskImager) with
  `msxcore-modern-amd64.img`; Ventoy/Rufus ISO mode also works with the `.iso`.
- Verify the download first: `sha256sum -c msxcore-modern-amd64.img.sha256`
  on Linux/macOS, or compare the SHA-256 in the release with
  `certutil -hashfile msxcore-modern-amd64.img SHA256` on Windows.

## Live desktop

The live image autologs in as `msx` in an LXDE session (`LXDE` LightDM
session). The desktop stretch-fills the MSXCore Modern wallpaper and includes:

- Panel launchers: `MSXMEDIA`, `openMSX 22`, `Install MSXCore`, `pcmanfm`,
  Firefox ESR, Synaptic Package Manager and Network Connections. The panel
  uses the desktop *System theme* (not a solid colour with opacity). The
  NetworkManager applet starts automatically in the system tray (wired and
  Wi-Fi connections); *Network Connections* opens the full editor for network
  cards and Wi-Fi profiles.
- Software and network: Synaptic (`synaptic`) is the graphical application
  manager, and `network-manager-gnome` provides the tray applet and
  `nm-connection-editor` for Ethernet and Wi-Fi adapters; both remain
  installed on the installed system.
- Desktop icons: `MSXMEDIA`, `openMSX`, `Install MSXCore`, Firefox and the
  `Docs` folder with the user guide in English and Spanish.
- The live system and installer default to English (`LANG=en_US.UTF-8`);
  Spanish is still generated for the installer language list.
- Wait cursor: the `MSXCore` Xcursor theme uses the approved MSX Pixel + Live
  Cursor icon as the wait/busy cursor; its orange cursor blinks slowly for a
  generic wait (`wait`/`watch`) and faster while an application is working
  (`progress`/`left_ptr_watch`/`half-busy`). Other cursors inherit Adwaita.
- MSXCore icon: the approved *MSX Pixel + Live Cursor* icon
  (`msxcore-live`, installed in the `hicolor` theme) is used on the openMSX
  desktop shortcut, openMSX launchers and Calamares, and a lower horizontal
  variant (`msxcore-menu.png`) is used by the LXDE start menu button. The web
  manager uses the same icon as favicon.
- Desktop launchers run directly on double click (no execute/terminal dialog):
  `quick_exec=1` is set in `libfm.conf` for the live user, new users and the
  system-wide `/etc/xdg/libfm/libfm.conf`.
- Multi-monitor: at session start all connected displays are duplicated
  (mirrored, same image) at the best common resolution; with a single
  display nothing is changed. `lxrandr` can adjust it afterwards.
- A maintenance console on **tty2** (`Ctrl+Alt+F2`): user `msx`, password
  `msxcore`. The live account has passwordless `sudo`.
- Root filesystem read-only/volatile behaviour of a normal Debian live image,
  with the persistent data on the FAT32 `MSXMEDIA` partition.

### openMSX 22

- Binary: `/opt/openmsx22/bin/openmsx`; wrapper `/usr/bin/openmsx` exports
  `OPENMSX_SYSTEM_DATA=/opt/openmsx22/share`.
- User data: `/home/msx/.openMSX/share` (openMSX default on Linux).
- At session start, `/usr/local/bin/msx-session-autostart` launches only
  openMSX 22 in fullscreen (it does not open PCManFM/MSXMEDIA). The `MSXMEDIA`
  shortcut (`/usr/local/bin/msx-open-media`) only opens the MSXMEDIA folder in
  PCManFM, and the `openMSX 22` shortcut (`/usr/local/bin/start-openmsx.sh`)
  only starts openMSX.
- The desktop *openMSX 22* shortcut runs
  `/usr/local/bin/start-openmsx.sh` directly on double click (no
  confirmation dialog): it raises the ALSA volume to 100%
  (openMSX then keeps its own level), synchronises `MSXMEDIA/SYSBIOS`, and
  starts the default machine from `MSXMEDIA/SYSBIOS/default-machine.txt`
  (or `C-BIOS_MSX1` when there is no valid choice) with the F8 menu,
  switching automatically to fullscreen after 5 seconds (F11/Alt+Enter
  toggles it). If that machine fails to start it falls back to
  `C-BIOS_MSX1`. It uses software GL if the machine has no working GLX.
- Opening `MSXMEDIA` (from the desktop/panel icon) opens the folder in
  PCManFM and does not launch openMSX; use the `openMSX 22` shortcut or the
  session autostart for the emulator.
- **F8 only** opens the MSXCore menu (no *General Menu* entry): *MSX1*,
  *MSX2*, *MSX2+*, *MSX turbo R*, *More machines* and *More extensions* when
  `MSXMEDIA/SYSBIOS` has extra entries, *Default: ...* (default-machine
  selector), *Reset MSX* and *Close menu*. The active default is marked
  `[default]`. *Default: ...* opens the *Default machine* submenu with every
  machine listed in F8 and the current one marked `[default]`; selecting one
  saves `MSXMEDIA/SYSBIOS/default-machine.txt` (used from the next start) and
  updates the marks. Choosing *MSX1* there restores `C-BIOS_MSX1`.
  On a volatile live system the menu shows `Default: <id> (session)` and
  *Default machine (not persistent)* because changes will be lost on reboot.
  The Windows/Start key keeps its normal desktop function.
- To change machines or devices, use the openMSX OSD menu or the F8 menu.
  The full openMSX 22 OSD menu remains available.

### File associations

`assets/associations/msxcore-msx.xml` registers custom MIME types and
`mimeapps.list` associates them with `msx-open.desktop`:

| Extensions | MIME type | Default action |
| --- | --- | --- |
| `.rom`, `.mx1`, `.mx2`, `.ri` | `application/x-msx-rom` | `-machine C-BIOS_MSX1 -cart` (`.mx2` uses `C-BIOS_MSX2`) |
| `.cas`, `.tsx` | `application/x-msx-cas` | `-cassetteplayer` |
| `.dsk`, `.dmk`, `.fdi` | `application/x-msx-disk` | `-ext C-BIOS_Disk -diska` |
| `.hda`, `.hdd` | `application/x-msx-hdd` | `-hda` (`.hd` is also accepted by `msx-open`) |

You can also run `/usr/local/bin/msx-open /path/to/file` manually; it accepts
`.gam`, `.bin` and other openMSX extensions through openMSX auto-detection.
Opening a file also switches openMSX to fullscreen automatically after 5 s.
The disk MIME type works thanks to `C-BIOS_Disk`, which adds a WD2793
controller with the C-BIOS 0.38 disk ROM on `C-BIOS_MSX1`.

### MSXMEDIA and SYSBIOS

The FAT32 `MSXMEDIA` partition (or, on an installed system, the directory
`/home/<user>/msx-media` of the user created by Calamares) contains:

- `ROM/` - cartridge ROMs
- `CAS/` - tapes
- `DSK/` - disk images
- `UTILES/` - other files (also the default Documents/Downloads folder)
- `SYSBIOS/` - openMSX user data: `machines/` (`*.xml` and optional subfolders),
  `extensions/` (`*.xml` and optional subfolders) and `systemroms/` (ROMs for
  machines and extensions; subfolders allowed). A single bilingual
  `SYSBIOS/README.TXT` explains how to add both. The free RainBIOS MSX1 example
  is included. `msx-sysbios` links machines and extensions into
  `~/.openMSX/share/machines` and `~/.openMSX/share/extensions`, and
  `SYSBIOS/systemroms` into `~/.openMSX/share/systemroms/SYSBIOS` when openMSX
  or the desktop starts. On the installed system `USB-MSXMEDIA/SYSBIOS` is
  also read as a lower-priority fallback. Use the F8 *More machines* and
  *More extensions* submenus after adding files.
- `SYSBIOS/default-machine.txt` stores the optional default machine: one line
  with its exact ID, for example `RainBIOS_MSX1` (optional `.xml` suffix,
  blank lines and `#` comments ignored; maximum 64 characters, ASCII letters,
  digits, `+`, `_`, `.` and `-`, never a path or code). The local file is read
  first and `USB-MSXMEDIA/SYSBIOS/default-machine.txt` is the installed-system
  fallback. A missing, invalid or unavailable choice is logged and
  `C-BIOS_MSX1` is used; if the selected default machine fails to start,
  openMSX falls back to `C-BIOS_MSX1`. The F8 *Default: ...* submenu
  creates or replaces this file. On an installed system it is persistent; on
  live it is persistent only with live-boot persistence or the writable
  `MSXMEDIA` USB partition (otherwise the menu marks it `(session)`).
- `LOCALDISK/` - local HDD/SSD partitions (SATA, NVMe, virtio...) mounted
  automatically as subfolders named after their label or device, excluding
  the system/root disk, ESP, swap and live-boot `msxpersistence` (or the
  legacy `persistence`). When a local disk is unplugged its empty mount folder is removed.

On live boot, udev mounts the USB partition labelled `MSXMEDIA` at
`/home/msx/msx-media`. Any other USB partition or superfloppy stick is mounted
as a subfolder of `/home/msx/msx-media` named after its label (for example
`/home/msx/msx-media/JUEGOS`). On the installed system the active folder is
the installed user's own `/home/<user>/msx-media`; a USB stick labelled
`MSXMEDIA` is mounted there as `USB-MSXMEDIA` so it does not hide the local
folder. NTFS uses the kernel `ntfs3` driver with read/write; if the volume is
dirty (for example Windows Fast Startup), it is retried read-only. Unplugging
removes the mount and cleans the empty folder; `msx-media-cleanup.service`
removes leftover empty folders on boot.

### Samba share

`smbd`, `nmbd` and `avahi-daemon` are enabled. On the live image `smb.conf`
exposes `MSXMEDIA` as a guest-writable share (files are written as user `msx`).
On the installed system the share uses `security = user` with no guest access:
log in with the user created during installation and its password, and the
share shows that user's `/home/<user>/msx-media` folder.

- Windows: `\\MSXCORE\MSXMEDIA` or `\\msxcore.local\MSXMEDIA`
- Linux/macOS: `smb://msxcore.local/MSXMEDIA`

The share is intended for the local network only.

### Web manager

`msxweb.service` runs `msxweb.py` (Flask + Waitress) on port 80. On the live
image it runs as user `msx` and uses HTTP basic auth with `msx` / `msxcore`.
On the installed system it runs as the user created by the installer, serves
that user's `/home/<user>/msx-media` folder and validates that user's system
password with PAM (no fixed `msxcore` password). Open one of these from any
device on the same network:

- `http://msxcore.local/` (mDNS/Avahi)
- `http://<IP-of-the-MSXCore-machine>/`

The web manager lists, uploads, downloads, renames, deletes and creates
folders, and edits small text files inside the active `msx-media` folder. It
refuses paths outside that folder and rejects symlink escapes. It is protected
only by basic auth over plain HTTP, so keep it on a trusted LAN and change the
system password with `passwd` if needed (in the live image, use a systemd
drop-in for `MSXWEB_PASSWORD` on `msxweb.service`).

## Integrated installer (Calamares)

MSXCore Modern includes **Calamares** as its integrated installer. Unlike the
minimal kiosk variants (MSXCore amd64 and MSXCore x86), which copy the live image
with a text-mode script from the boot menu, Calamares installs a full MSXCore
Modern system on an internal disk, configuring the user account, desktop, Samba
and web manager.

### How to start it

- From the desktop or the bottom panel: click *Install MSXCore* (the launcher
  `/usr/local/bin/msxcore-installer` runs Calamares as root with `sudo -n`, so
  no polkit prompt is needed; LXPolkit is also started in the session).
- From the boot menu: choose *Install MSXCore Modern (Calamares)* in the
  GRUB/syslinux menu of the ISO.
- From the tty2 console (`Ctrl+Alt+F2`): run `sudo calamares`.

### Steps

The installer is intentionally short:

1. **Welcome**
2. **Language** and **keyboard**
3. **Disk**: the default is *Erase disk* with a single `ext4` root partition;
   BIOS and UEFI installation are supported (Secure Boot disabled)
4. **User**: full name, login name and password. Any non-empty password is
   accepted (no dictionary or strength checks). The login name `msx` is
   reserved for the live/service account and is rejected by the installer;
   choose any other name.
5. **Summary**
6. **Installation**: copy the live system, configure GRUB, remove live/Calamares
   packages and run `/usr/local/bin/msxcore-postinstall.sh`
7. **Finished** (reboot).

> **WARNING — destructive:** the installer erases the selected disk and installs
> MSXCore Modern on it. Back up any data on that disk first; use an internal disk
> only when the whole disk is expendable.

### Installed system

On the installed system:

- The user created in step 4 has `sudo` and logs in automatically to LXDE via
  LightDM. The live `msx` account has its password locked, shell set to
  `nologin`, no sudo/sudoers entry and no supplementary/privileged groups, so
  control of the system belongs to the installed user.
- `/home/<user>/msx-media` and `/home/<user>/.openMSX` are real folders owned
  by the installed user (copied from the live data, not symlinks). udev
  automount, Samba and the web manager all use `/etc/msxcore/user` and
  `/etc/msxcore/media-dir`, which point to the installed user and their
  folder. Local HDD/SSD partitions appear in `/home/<user>/msx-media/LOCALDISK`.
- Samba on the installed system requires the installed user's name and
  password (no guest access) and shows their `msx-media` folder. The Calamares
  job `msxcore-network` registers that password in Samba's passdb during
  installation (the password is not stored in any file).
- The web manager on the installed system runs as the installed user, serves
  their `msx-media` folder and authenticates with their system password via
  PAM (`/etc/pam.d/msxweb`, `python3-pam`).
- Calamares, `live-boot`, `live-config` and the other live-only packages are
  removed; the *Install MSXCore* shortcut is removed from the desktop, panel
  and applications. The desktop `Docs` folder, `MSXCore` cursor theme and
  desktop settings are kept for the installed user. Firefox ESR, Synaptic and
  the network tools (NetworkManager applet and Network Connections) remain
  installed.
- The maintenance console on tty2 uses the installed user account.

The Calamares configuration is in `assets/calamares/` and is copied to
`/etc/calamares/` in the live image.

## Building from source

Requirements: Debian 13 (`trixie`) or an equivalent Debian-based system with
root (a VM or GitHub Actions Ubuntu runner). `setup-msx.sh` installs the build
dependencies and the Debian `live-build` package (the Ubuntu one does not
support UEFI), generates `config/` from `assets/` and runs `lb config`.

```bash
sudo ./setup-msx.sh                # dependencies, assets, config, lb config
sudo ./build-msx.sh                # builds msxcore-modern-amd64.iso
sudo ./tools/make-usb-img.sh       # builds msxcore-modern-amd64.img + .sha256
./tools/ver-iso.sh                 # checks key components inside the squashfs
```

`tools/make-usb-img.sh` creates the FAT32 `MSXMEDIA` partition with
`ROM/CAS/DSK/UTILES/SYSBIOS/LOCALDISK`, `SYSBIOS/machines` (RainBIOS example),
`SYSBIOS/extensions`, `SYSBIOS/systemroms`, the bilingual `SYSBIOS/README.TXT`
and the top-level README/LEEME. Set `DATA_MB` to change
its size (default 1024 MiB):

```bash
sudo env DATA_MB=2048 ./tools/make-usb-img.sh
```

The default build uses the Debian mirrors directly (`deb.debian.org`). If
`apt-cacher-ng` listens on `127.0.0.1:3142`, `setup-msx.sh` and
`build-msx.sh` use it automatically. During local builds both scripts show
progress bars for package download and installation: `setup-msx.sh` for the
host dependencies and `build-msx.sh` for the current live-build stage and the
chroot packages. The full live-build output is still written to `build.log`
(use `MSXCORE_VERBOSE=1 ./build-msx.sh` to stream it to the console).

### Local build on Windows (WSL2)

`tools/wsl-build.ps1` builds inside a Debian `trixie` WSL2 distribution and
copies the artifacts back to `download/`, so the ISO/IMG do not have to be
downloaded from GitHub for every hardware test:

```powershell
powershell -ExecutionPolicy Bypass -File tools\wsl-build.ps1 -Setup   # first time
powershell -ExecutionPolicy Bypass -File tools\wsl-build.ps1          # rebuild
```

The script syncs the repository to `/root/MSXCore_Modern` on ext4 (keeping
`cache/`, `chroot/` and the `apt-cacher-ng` cache between builds), runs
`build-msx.sh` and `tools/make-usb-img.sh`, and copies
`msxcore-modern-amd64.iso`, `.img` and `.img.sha256` to `download/`.
Use `-NoImg` to skip the IMG, `-DataMB 2048` to enlarge `MSXMEDIA` and
`-SkipBuild` to only sync the sources.

### Tests

- `./tools/ver-iso.sh` — inspect the ISO/squashfs for openMSX 22, LXDE/LightDM,
  Calamares (including the offline-safe package purge), Synaptic, the
  NetworkManager applet/editor, web manager, Samba, associations, free system
  ROMs and absence of the old kiosk/proprietary ROMs.
- `./tools/test-iso.sh bios|uefi|stop` — boot the ISO in QEMU and capture/OCR
  the screen.
- `./tools/test-usb.sh bios|uefi|stop` — boot the `.img` as a USB disk and wait
  for the LXDE desktop (`MSXCORE_LXDE_READY` on the serial port).
- `./tools/test-usb-hotplug.sh plug|unplug` — hotplug test with a test USB
  stick (set `FSTYPE=ntfs` to test NTFS).
- `sudo -E ./tools/ci-ntfs-test.sh` — full QEMU test used in CI: boots the
  `.img`, logs in on tty2, hotplugs an NTFS stick, reads/writes/syncs, unplugs
  it and verifies the written file from the host.
- `./tools/flash-usb.sh /dev/sdX` — destructive write of the `.img` to a USB
  stick.
- `TAG=modern-YYYYMMDD-HHMMSS ./tools/publish-release.sh` — create a GitHub
  Release with the ISO, `.img`, `.sha256` and `build.log` (requires `gh`).

### GitHub Actions

The workflow `.github/workflows/build-iso.yml` (`Build ISO`) can be run
manually with these inputs:

- `data_mb` — size of the `MSXMEDIA` partition in the `.img` (default 1024)
- `publish` — create a Release with tag `modern-YYYYMMDD-HHMMSS` (default true)
- `ntfs_test` — run the QEMU NTFS hotplug test before publishing (default true)

The runner builds the ISO and `.img`, verifies the ISO, uploads build artifacts
and publishes the Release. Two additional workflows keep this repository in
line with the classic MSXCore repositories:

- `.github/workflows/sync-winstaller.yml` runs daily at 05:00 UTC and copies
  `MSXCore-WinStaller-modern-amd64.exe`, its `.sha256` and
  `BUILD-INFO-modern-amd64.txt` from matching public releases of
  `msxcorelive/MSXCoreInstalers` into the `modern-*` Release named in that
  build info, only if the asset is not already present.
- `.github/workflows/sync-linuxstaller.yml` runs daily at 05:15 UTC and copies
  `MSXCore-LinuxStaller-modern-amd64.AppImage`, its `.AppImage.sha256` and
  `BUILD-INFO-linuxstaller-modern-amd64.txt` in the same way.

Both can also be started manually from the Actions tab and use only this
repository's `GITHUB_TOKEN` (no PAT required).

## Project layout

```text
.github/workflows/             build-iso.yml, sync-winstaller.yml, sync-linuxstaller.yml
setup-msx.sh                 generates config/ and configures live-build
build-msx.sh                 runs lb build and renames the ISO
assets/
  applications/              .desktop launchers (MSXMEDIA, openMSX, Install)
  associations/              MIME XML and msx-open.desktop
  bootloaders/               syslinux/grub menu entries (installer entry, text menus)
  branding/                  desktop wallpaper
  cursors/                   MSXCore Xcursor theme (wait/busy cursors)
  docs/                      desktop Docs folder guide (README.md / README.es.md)
  icons/                     MSXCore Live icon (full set + LXPanel menu variant)
  calamares/                 Calamares settings, branding and module configs
  extensions/                C-BIOS_Disk.xml, C-BIOS_Disk_2drives.xml,
                             C-BIOS_MSX-DOS2.xml, C-BIOS_MSX-MUSIC.xml
  licenses/                  firmware licenses and provenance
  lxde/                      LXPanel, PCManFM, LXSession (autostart + cursor theme), bookmarks
  machines/                  C-BIOS_MSX1.xml, C-BIOS_MSX2.xml,
                             C-BIOS_MSX2+.xml, C-BIOS_MSXturboR.xml
  msxmedia/                  MSXMEDIA top-level README.TXT and LEEME.TXT
  samba/                     smb.conf
  scripts/                   msx-open.sh, msx-sysbios.sh, msx-open-media.sh,
                             msx-session-autostart.sh, start-openmsx.sh,
                             msx-mirror-displays.sh, msxcore-postinstall.sh,
                             msxcore-installer.sh, msx_menu.tcl
  sysbios/                   SYSBIOS README (bilingual) and RainBIOS MSX1 example
  systemroms/                free ROMs (C-BIOS 0.38)
  udev/                      automount rules for USB and local HDD/SSD partitions
  usb/                       USB/local mount/umount/cleanup helpers
  web/                       msxweb.py
vendor/openmsx22/            official openMSX 22.0 Linux x86_64 zip
vendor/usbutils/             usbutils .deb for lsusb
config/                      live-build configuration (generated by setup-msx.sh)
tools/                       image builder, verifier, QEMU tests, release script,
                             WSL2 build helper and cursor theme generator
```

## Services and credentials (live image)

| Item | Value |
| --- | --- |
| Desktop account | `msx` / `msxcore` (autologin, passwordless sudo) |
| tty2 console | `msx` / `msxcore` |
| Web manager | `http://msxcore.local/`, `msx` / `msxcore` |
| SMB share | `\\MSXCORE\MSXMEDIA`, guest read/write, `force user = msx` |
| Media folder | `/home/msx/msx-media` |
| openMSX user data | `/home/msx/.openMSX/share` |
| openMSX profiles | `C-BIOS_MSX1`, `C-BIOS_MSX2`, `C-BIOS_MSX2+`, `C-BIOS_MSXturboR` |
| Boot menus | syslinux (BIOS) and GRUB (UEFI), 5 s timeout |

On an installed system the desktop, console, web manager and Samba all use the
user created in Calamares and its password, and the media folder is
`/home/<user>/msx-media`; the live `msx` account is locked and has no sudo.

## Licenses

MSXCore Modern contains no proprietary MSX BIOS/ROM files. See
`assets/licenses/README.txt` for the exact SHA-1 hashes and license files:
C-BIOS 0.38 (BSD 2-Clause) for the machine profiles, extensions and ROMs,
including its Kanji font data (Shinonome 0.9.11 public domain plus own glyphs
under BSD 2-Clause), and RainBIOS (BSD 3-Clause) as the `SYSBIOS` example.
openMSX 22.0 is distributed under the GNU GPL (see the
openMSX distribution and `/opt/openmsx22` in the image); Debian and its
firmware packages keep their own licenses.
