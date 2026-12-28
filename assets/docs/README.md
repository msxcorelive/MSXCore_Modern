# MSXCore Modern — User Guide

MSXCore Modern is a live and installable **Debian 13 (trixie) amd64** system
for MSX emulation on 64-bit PCs. It uses a lightweight LXDE desktop, boots
straight into a ready-to-use session and includes **openMSX 22.0**, the
**Calamares** installer, Samba sharing and a local web manager for the
`MSXMEDIA` files.

It does not include proprietary MSX ROMs: the built-in machines and the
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
| No desktop (console) | 512 MiB | 1 GiB | 4 GiB |
| With desktop (LXDE + openMSX) | 1 GiB | 2 GiB | 10 GiB |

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

## Starting MSXCore Modern

- **Live session:** boot the ISO or IMG from CD/DVD or USB (BIOS and UEFI).
  The boot menu waits 5 seconds and starts *MSXCore Modern* by default. The
  menu also has an **Install MSXCore Modern (Calamares)** entry that boots
  the live system and opens the installer automatically. The system and
  installer are in English by default; Spanish is available in the installer
  language list.
- On login (automatic as user `msx`), **only openMSX 22 starts automatically
  in full screen** if it is not running yet; PCManFM/`MSXMEDIA` does not open
  by itself. Press `F11` or `Alt+Enter` to leave or re-enter full screen;
  close openMSX to use the desktop normally.
- The `MSXMEDIA` shortcut opens only the `MSXMEDIA` folder in PCManFM; the
  `openMSX 22` shortcut starts only openMSX.
- Desktop icons: `MSXMEDIA`, `openMSX`, `Install MSXCore`, `Firefox` (Firefox
  ESR) and the **Docs** folder with this guide in English (`README.md`) and
  Spanish (`README.es.md`).
- **Optional persistence:** when using a USB stick with the optional
  `msxpersistence` partition, prefer a high-speed device (USB 3 or higher)
  for efficient operation. Without persistence, any USB device can be used.
- Bottom panel buttons: `MSXMEDIA`, `openMSX 22`, `Install MSXCore`,
  PCManFM, Firefox ESR, Synaptic Package Manager and Network Connections.
- The wallpaper is stretched to fill the whole screen, and the panel uses the
  desktop **System theme** (no solid colour overlay).

## openMSX 22

- Official openMSX 22.0 Linux x86_64 binary in `/opt/openmsx22`, launched
  through `/usr/bin/openmsx`.
- Built-in machines (C-BIOS 0.38, official 60 Hz international variants):
  `C-BIOS_MSX1` (default), `C-BIOS_MSX2`, `C-BIOS_MSX2+` (MSX-MUSIC and Kanji
  ROM) and `C-BIOS_MSXturboR` (R800, PCM, MSX-MUSIC, MSX-MIDI, Kanji ROM,
  WD2793 with MSX-DOS 2 / Disk BASIC 2, BASIC 4.0).
- Installed C-BIOS 0.38 extensions: `C-BIOS_Disk` and `C-BIOS_Disk_2drives`
  (WD2793 disk controller with one or two drives), `C-BIOS_MSX-DOS2` (MSX-DOS
  2 cartridge for machines with a disk drive and at least 128 kB RAM) and
  `C-BIOS_MSX-MUSIC` (FM-PAC compatible MSX-MUSIC cartridge). `C-BIOS_Disk`
  handles `.dsk`, `.dmk` and `.fdi` images; the turbo R already includes the
  disk drive, MSX-DOS 2 and MSX-MUSIC.
- Clicking the `MSXMEDIA` icon opens only the folder in PCManFM and does not
  launch openMSX. The `openMSX 22` icon (or the session autostart) launches
  openMSX 22 in full screen. Opening a compatible MSX file from PCManFM also
  launches it in full screen.
- openMSX 22 starts without any unfolded panel: the *Quick Setup Editor*
  window is disabled in the initial `imgui.ini` and the top menu bar fades
  out by itself, leaving the MSX screen clean.
- **F8** opens the MSXCore menu: *MSX1*, *MSX2*, *MSX2+*, *MSX turbo R*,
  *More machines* and *More extensions* (when extra entries exist),
  *Default: ...* (default-machine selector), *Reset MSX* and *Close menu*. The
  active default is marked `[default]`. There is no *General Menu* entry; the
  Windows/Start key keeps its normal desktop function. The standard openMSX
  OSD menu remains available.
- *Default: ...* opens the *Default machine* submenu with every machine shown
  in F8 (the built-in MSX1, MSX2, MSX2+ and MSX turbo R, plus the SYSBIOS
  machines) and the current one marked `[default]`. Selecting one saves
  `MSXMEDIA/SYSBIOS/default-machine.txt` and updates the marks; *MSX1* there
  restores `C-BIOS_MSX1`. The choice is used on the next openMSX start. On a
  volatile live system the menu shows `Default: <id> (session)` and *Default
  machine (not persistent)*.
  The file holds one machine ID (for example `RainBIOS_MSX1`); see
  `SYSBIOS/README.TXT` for its format, fallback and persistence rules.

### File associations

| Extensions | Behaviour |
| --- | --- |
| `.rom`, `.mx1`, `.mx2`, `.ri` | Cartridge (`-cart`); `.mx2` uses `C-BIOS_MSX2` |
| `.cas`, `.tsx` | Cassette (`-cassetteplayer`) |
| `.dsk`, `.dmk`, `.fdi` | Disk image with `C-BIOS_Disk` (`-diska`) |
| `.hda`, `.hdd` | Hard disk (`-hda`) |

## Wait cursor

The wait/busy cursor uses the approved **MSX Pixel + Live Cursor** MSXCore
icon. Its orange cursor blinks as an activity indicator: slowly for a generic
wait (`wait`/`watch`, background waiting) and faster while an application is
working (`progress`/`left_ptr_watch`/`half-busy`). All other cursors inherit
from Adwaita.

## MSXMEDIA, SYSBIOS, Samba and web manager

`MSXMEDIA` is a FAT32 partition on the IMG mounted at
`/home/msx/msx-media` on the live system (or the installed user's own
`/home/<user>/msx-media` folder after installation). It contains `ROM/`,
`CAS/`, `DSK/`, `UTILES/`, `SYSBIOS/` (`machines/`, `extensions/`,
`systemroms/` for openMSX; see the bilingual `SYSBIOS/README.TXT`) and
`LOCALDISK/` (local HDD/SSD partitions mounted automatically). Copy files into
it from any system, or connect another USB drive: it appears as a subfolder
named after its label. The RainBIOS MSX1 example is included in
`SYSBIOS/machines` and `SYSBIOS/systemroms`. `SYSBIOS/default-machine.txt`
(one line such as `RainBIOS_MSX1`, written by the F8 *Default: ...* submenu)
selects the machine started automatically; an invalid or unavailable choice
is logged and falls back to `C-BIOS_MSX1`. On a volatile live system the
selection is marked `(session)`.

- **Samba:** `\\MSXCORE\MSXMEDIA` or `smb://msxcore.local/MSXMEDIA`. On the
  live system it allows guest read/write (local network). On the installed
  system it requires the user created by the installer and its password (no
  guest access) and shows that user's `msx-media` folder.
- **Web manager:** `http://msxcore.local/` or `http://<device-IP>/`. On the
  live system the login is `msx` / `msxcore`; on the installed system use the
  user created by the installer and its system password. Lists, uploads,
  downloads, renames, deletes and edits files in the active `MSXMEDIA`
  folder.
- **Browser:** Firefox ESR is installed and can be started from the desktop
  icon, the bottom panel or the application menu.
- **Applications:** Synaptic (`synaptic`) is the graphical package manager
  (available from the panel and the application menu; it asks for
  administrator authentication to install or remove software).
- **Network:** the NetworkManager applet runs in the system tray and
  *Network Connections* (`nm-connection-editor`, panel button) edits wired
  network cards and Wi-Fi adapters/profiles. Use them to connect the machine
  to the local network so Samba and the web manager can be reached from other
  devices.
- **USB and local disks:** plugged USB drives are mounted automatically; NTFS
  uses the kernel `ntfs3` driver, with a read-only retry if the volume is
  dirty. Local HDD/SSD partitions (excluding the system disk) are mounted
  automatically under `MSXMEDIA/LOCALDISK`.

## Integrated installer (Calamares)

MSXCore Modern includes **Calamares** as its integrated installer. Unlike the
minimal kiosk variants (MSXCore amd64 and MSXCore x86), which copy the live image
with a text-mode script from the boot menu, Calamares installs a full MSXCore
Modern system on an internal disk, configuring the user account, desktop, Samba
and web manager.

### How to start it

- From the desktop or the bottom panel: click *Install MSXCore*.
- From the ISO boot menu: choose *Install MSXCore Modern (Calamares)*.
- From a terminal or the tty2 console: run `sudo calamares`.

The desktop launcher runs Calamares as root with `sudo -n` (no polkit prompt is
needed).

### Steps

1. Follow the Calamares steps: welcome, language, keyboard, disk (a single ext4
   root partition, BIOS or UEFI), user and summary. English is the default
   language; Spanish is available in the language list.
2. **The selected disk is erased.** Back up any data on it first. The user name
   `msx` is reserved for the live/services account and is rejected by the
   installer; choose another name.
3. At the end Calamares copies the live system, installs GRUB, removes the
   live/Calamares packages and runs `/usr/local/bin/msxcore-postinstall.sh`.
   The installed user gets automatic LXDE login and `sudo`; system control
   passes to that user, while the live `msx` account is locked with no sudo
   and no privileged groups. The installed user gets real folders
   `/home/<user>/msx-media` and `/home/<user>/.openMSX` (not symlinks) and
   keeps the `Docs` folder on the desktop. Samba and the web manager on the
   installed system use that user and its password and show that user's
   folder. The *Install MSXCore* shortcut is removed. Firefox ESR, Synaptic
   and the network tools remain installed.

## Credentials and console

| Purpose | Live system | Installed system |
| --- | --- | --- |
| Desktop and maintenance console (`Ctrl+Alt+F2`, tty2) | `msx` / `msxcore` | user created by the installer / its password |
| Web manager | `msx` / `msxcore` | user created by the installer / its system password |
| Samba share `MSXMEDIA` | guest (read/write on the local network) | user created by the installer / its password |

The live account has passwordless `sudo`; on the installed system the live
`msx` account is locked, cannot log in and has no sudo. Keep backups of the
files you store in `MSXMEDIA`: the live root filesystem is volatile.

## Notes and licenses

MSXCore Modern does not redistribute proprietary MSX BIOS/ROM files. See
`SYSBIOS/README.TXT` and the license files included in the image (C-BIOS 0.38
BSD 2-Clause for the machines, extensions and ROMs, including Kanji font data:
Shinonome 0.9.11 public domain plus own glyphs under BSD 2-Clause; RainBIOS
example BSD 3-Clause; openMSX 22.0 is distributed under the GNU GPL; Debian
packages and firmware keep their own licenses). On the live system the Samba share and web manager
use simple default credentials and are intended for trusted local networks
only; on the installed system they use the user created during installation.
