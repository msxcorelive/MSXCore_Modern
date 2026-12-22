# MSXCore Modern

MSXCore Modern is a Debian 13 (`trixie`) live system and installer for MSX
emulation on 64-bit PCs. It replaces the old openbox kiosk with a lightweight
LXDE desktop, ships **openMSX 22.0**, boots straight into a working session,
and includes a simple Calamares installer, Samba sharing and a local web
manager for the `MSXMEDIA` files.

No proprietary MSX ROMs are included: the built-in machines and the disk
extension use free firmware (zerobas, C-BIOS and C-BIOS Disk).

## Main features

| Component | What it provides |
| --- | --- |
| Base system | Debian 13 `trixie` amd64 live image, BIOS and UEFI boot, `systemd` |
| Emulator | openMSX **22.0** official Linux x86_64 binary in `/opt/openmsx22` with wrapper `/usr/bin/openmsx` |
| Built-in machines | `MSX1_MSXCore` (zerobas + C-BIOS logo/sub) and `MSX2_MSXCore` (C-BIOS 0.29, V9938, 512 KiB) |
| Disk support | `C-BIOS_Disk` extension with C-BIOS Disk ROM (`cbios_disk_034.rom`) for `.dsk`, `.dmk`, `.fdi` |
| Desktop | LXDE + LightDM autologin, LXPanel (System theme), PCManFM, LXTerminal, Mousepad, LXPolkit |
| Wallpaper | MSXCore background stretched to fill the whole screen |
| File manager | PCManFM opens in `MSXMEDIA`; when it opens (and at session start) openMSX 22 launches automatically in fullscreen |
| Wait cursor | MSXCore cursor theme: the approved icon with its orange cursor blinking (slow for generic wait, fast while working) |
| Docs folder | `Docs/` on the desktop with a user guide in English (`README.md`) and Spanish (`README.es.md`) |
| File associations | Double-click MSX files in PCManFM to open them with openMSX 22 (`msx-open`) |
| Installer | Calamares with a short sequence: welcome, locale, keyboard, disk, user, summary, install, finish; English by default (`en_US.UTF-8`); boot menu entry *Install MSXCore Modern (Calamares)* |
| Browser | Firefox ESR (`firefox-esr`) with a desktop icon and panel launcher |
| App manager | Synaptic (`synaptic`) with a panel launcher |
| Network tools | NetworkManager tray applet (`nm-applet`) and Network Connections (`nm-connection-editor`) to configure wired and Wi-Fi adapters, with a panel launcher |
| Language | System and installer UI default to English (`en_US.UTF-8`); Spanish (`es_ES.UTF-8`) is available in the installer language list |
| Shared folder | FAT32 `MSXMEDIA` partition in the USB `.img`, also shared over SMB (guest read/write) |
| Web manager | `http://msxcore.local/` with basic auth (`msx` / `msxcore`) to manage `MSXMEDIA` files from a browser |
| USB devices | udev auto-mount of `MSXMEDIA` and other USB sticks as subfolders; NTFS via kernel `ntfs3` |
| Media folder | `ROM/`, `CAS/`, `DSK/`, `UTILES/` and `SYSBIOS/` (user machines and ROMs) |

## Downloads

Builds are published in the GitHub Releases of
[`msxcorelive/MSXCore_Modern`](https://github.com/msxcorelive/MSXCore_Modern/releases):

| File | Description |
| --- | --- |
| `msxcore-modern-amd64.iso` | Hybrid live ISO (CD/DVD or USB, BIOS and UEFI) with the installer |
| `msxcore-modern-amd64.img` | Bootable USB image: the ISO plus a FAT32 `MSXMEDIA` data partition |
| `msxcore-modern-amd64.img.sha256` | SHA-256 checksum for the `.img` |
| `build.log` | Build log attached to CI releases |

Release tags use the `modern-YYYYMMDD-HHMMSS` format. Windows/Linux
`WinStaller`/`LinuxStaller` releases belong to the separate classic MSXCore
repositories; for MSXCore Modern write the `.iso` or `.img` directly as
explained below.

## Quick start

- **Internal disk:** write `msxcore-modern-amd64.iso` to a USB stick, boot it
  and choose *Install MSXCore Modern (Calamares)* in the boot menu (or use
  the desktop/panel launcher, or run `sudo calamares`). The installer erases
  the selected disk and installs MSXCore Modern on it.
- **Live session:** boot the `.iso` or the `.img` and wait for the LXDE desktop.
  PCManFM opens in `MSXMEDIA` and openMSX 22 starts automatically in
  fullscreen (F11/Alt+Enter toggles it); press F8 for the MSXCore menu. The
  bottom panel uses the desktop System theme and has buttons for `MSXMEDIA`,
  `openMSX 22`, `Install MSXCore`, PCManFM, Firefox ESR, Synaptic Package
  Manager and Network Connections.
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
- The desktop *openMSX 22* shortcut runs
  `/home/msx/.local/bin/start-openmsx.sh` directly on double click (no
  confirmation dialog): it raises the ALSA volume to 100%
  (openMSX then keeps its own level), synchronises `MSXMEDIA/SYSBIOS`, and
  starts `MSX1_MSXCore` with the F8 menu, switching automatically to
  fullscreen after 5 seconds (F11/Alt+Enter toggles it). It uses software GL
  if the machine has no working GLX.
- Opening `MSXMEDIA` (from the desktop/panel icon or at session start) opens
  the folder in PCManFM and launches openMSX 22 in fullscreen if no instance is
  already running.
- **F8 only** opens the MSXCore menu: *MSX1 zerobas (default)*, *MSX2 C-BIOS*,
  *Reset MSX*, *Close menu* (no *General Menu* entry). If `MSXMEDIA/SYSBIOS`
  contains machines, a *More machines* submenu lists them and tags `MSXMEDIA`
  machines. The Windows/Start key keeps its normal desktop function.
- To change machines or devices, use the openMSX OSD menu or the F8 menu.
  The full openMSX 22 OSD menu remains available.

### File associations

`assets/associations/msxcore-msx.xml` registers custom MIME types and
`mimeapps.list` associates them with `msx-open.desktop`:

| Extensions | MIME type | Default action |
| --- | --- | --- |
| `.rom`, `.mx1`, `.mx2`, `.ri` | `application/x-msx-rom` | `-machine MSX1_MSXCore -cart` (`.mx2` uses `MSX2_MSXCore`) |
| `.cas`, `.tsx` | `application/x-msx-cas` | `-cassetteplayer` |
| `.dsk`, `.dmk`, `.fdi` | `application/x-msx-disk` | `-ext C-BIOS_Disk -diska` |
| `.hda`, `.hdd` | `application/x-msx-hdd` | `-hda` (`.hd` is also accepted by `msx-open`) |

You can also run `/usr/local/bin/msx-open /path/to/file` manually; it accepts
`.gam`, `.bin` and other openMSX extensions through openMSX auto-detection.
Opening a file also switches openMSX to fullscreen automatically after 5 s.
The disk MIME type works thanks to `C-BIOS_Disk`, which adds a WD2793
controller with C-BIOS Disk ROM on `MSX1_MSXCore`.

### MSXMEDIA and SYSBIOS

The FAT32 `MSXMEDIA` partition (or, on an installed system, the directory
`/home/msx/msx-media`) contains:

- `ROM/` — cartridge ROMs
- `CAS/` — tapes
- `DSK/` — disk images
- `UTILES/` — other files (also the default Documents/Downloads folder)
- `SYSBIOS/` — user machines: `machines/` (`*.xml` and optional subfolders)
  and `systemroms/` (ROMs). An example free machine, RainBIOS MSX1, is
  included. Every file in `SYSBIOS/machines` is linked into
  `~/.openMSX/share/machines`, and `SYSBIOS/systemroms` into
  `~/.openMSX/share/systemroms/SYSBIOS` when openMSX or the desktop starts.
  Use the F8 *More machines* submenu after adding files.

On live boot, udev mounts the partition labelled `MSXMEDIA` at
`/home/msx/msx-media`. Any other USB partition or superfloppy stick is mounted
as a subfolder of `/home/msx/msx-media` named after its label (for example
`/home/msx/msx-media/JUEGOS`). NTFS uses the kernel `ntfs3` driver with
read/write; if the volume is dirty (for example Windows Fast Startup), it is
retried read-only. Unplugging removes the mount and cleans the empty folder;
`msx-media-cleanup.service` removes leftover empty folders on boot.

### Samba share

`smbd`, `nmbd` and `avahi-daemon` are enabled. `smb.conf` exposes `MSXMEDIA`
as a guest-writable share (files are written as user `msx`):

- Windows: `\\MSXCORE\MSXMEDIA` or `\\msxcore.local\MSXMEDIA`
- Linux/macOS: `smb://msxcore.local/MSXMEDIA`

If Windows 10/11 refuses guest access, enable *Allow insecure guest logons*
or use the web manager. The share is intended for the local network only.

### Web manager

`msxweb.service` runs `msxweb.py` (Flask + Waitress) on port 80 as user `msx`.
Open one of these from any device on the same network:

- `http://msxcore.local/` (mDNS/Avahi)
- `http://<IP-of-the-MSXCore-machine>/`

Default credentials: user `msx`, password `msxcore` (HTTP basic auth).
The web manager lists, uploads, downloads, renames, deletes and creates
folders, and edits small text files inside `/home/msx/msx-media`. It refuses
paths outside that folder and rejects symlink escapes. It is protected only
by the default password over plain HTTP, so keep it on a trusted LAN and
change the password with a systemd drop-in if needed:

```bash
sudo systemctl edit msxweb.service
# [Service]
# Environment=MSXWEB_PASSWORD=nueva-clave
sudo systemctl restart msxweb.service
```

## Installer (Calamares)

Run *Install MSXCore* from the desktop/panel (the launcher
`/usr/local/bin/msxcore-installer` runs Calamares as root with `sudo -n`, so
no polkit prompt is needed; LXPolkit is also started in the session), choose
*Install MSXCore Modern (Calamares)* in the GRUB/syslinux boot menu, or run
`sudo calamares` in the tty2 console. The installer is intentionally short:

1. **Welcome**
2. **Language** and **keyboard**
3. **Disk**: the default is *Erase disk* with a single `ext4` root partition;
   BIOS and UEFI installation are supported (Secure Boot disabled)
4. **User**: full name, login name and password. Any non-empty password is
   accepted (no dictionary or strength checks). The login name `msx` is
   reserved for the live/service account and is rejected by the installer;
   choose any other name.
5. **Summary**
6. Installation: copy the live system, configure GRUB, remove live/Calamares
   packages and run `/usr/local/bin/msxcore-postinstall.sh`
7. **Finished** (reboot).

The installer erases the selected disk. On the installed system:

- The user created in step 4 has `sudo` and logs in automatically to LXDE via
  LightDM (the live `msx` account keeps running Samba, udev automount and the
  web server, with its password locked and without sudo).
- `/home/<user>/msx-media` is a symlink to `/home/msx/msx-media` and
  `/home/<user>/.openMSX` is a symlink to `/home/msx/.openMSX`, so the chosen
  user and the services share the same media folder and openMSX data.
- Calamares, `live-boot`, `live-config` and the other live-only packages are
  removed; the *Install MSXCore* shortcut is removed from the desktop, panel
  and applications. The desktop `Docs` folder, `MSXCore` cursor theme and
  desktop settings are kept for the installed user. Firefox ESR, Synaptic and
  the network tools (NetworkManager applet and Network Connections) remain
  installed.
- `MSXMEDIA` lives in `/home/msx/msx-media` on the installed root filesystem
  (and can still be populated from Samba, the web manager or a `MSXMEDIA`
  labelled USB stick).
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
`ROM/CAS/DSK/UTILES/SYSBIOS` and the RainBIOS example. Set `DATA_MB` to change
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
and publishes the Release. The old Winstaller/LinuxStaller sync workflows are
not part of this repository.

## Project layout

```text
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
  extensions/                C-BIOS_Disk.xml
  licenses/                  firmware licenses and provenance
  lxde/                      LXPanel, PCManFM, LXSession (autostart + cursor theme), bookmarks
  machines/                  MSX1_MSXCore.xml, MSX2_MSXCore.xml
  samba/                     smb.conf
  scripts/                   msx-open.sh, msx-sysbios.sh, msx-open-media.sh,
                             msx-mirror-displays.sh, msxcore-postinstall.sh,
                             msxcore-installer.sh, msx_menu.tcl
  sysbios/                   example user machine (RainBIOS MSX1)
  systemroms/                free ROMs (zerobas, C-BIOS, C-BIOS Disk)
  udev/                      USB automount rules
  usb/                       USB mount/umount/cleanup helpers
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
| openMSX profiles | `MSX1_MSXCore`, `MSX2_MSXCore` |
| Boot menus | syslinux (BIOS) and GRUB (UEFI), 5 s timeout |

## Licenses

MSXCore Modern contains no proprietary MSX BIOS/ROM files. See
`assets/licenses/README.txt` for the exact SHA-1 hashes and license files:
zerobas (BSD 2-Clause) for the MSX1 profile, C-BIOS 0.29 for the MSX2 profile,
C-BIOS Disk ROM 0.34 for `C-BIOS_Disk`, and RainBIOS (BSD 3-Clause) as the
`SYSBIOS` example. openMSX 22.0 is distributed under the GNU GPL (see the
openMSX distribution and `/opt/openmsx22` in the image); Debian and its
firmware packages keep their own licenses.
