#!/bin/bash
# Verifica la ISO generada sin necesidad de arrancarla. Falla (exit 1) si
# falta algun componente imprescindible de MSXCore Modern.
set -uo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
ISO="$ROOT/msxcore-modern-amd64.iso"
SQ="$ROOT/binary/live/filesystem.squashfs"

fail() { echo "ERROR: $*" >&2; exit 1; }

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

echo "===== TAMANO ====="
[ -f "$ISO" ] || fail "ISO no encontrada: $ISO"
ls -lh "$ISO"

echo "===== ESTRUCTURA RAIZ ====="
xorriso -indev "$ISO" -find / -maxdepth 1 2>/dev/null

echo "===== EL TORITO (BIOS + UEFI) ====="
xorriso -indev "$ISO" -report_el_torito plain 2>/dev/null | tee "$TMP/torito.txt"
grep -qi 'El Torito boot img' "$TMP/torito.txt" || fail "la ISO no tiene registro El Torito"

echo "===== COMPONENTES CLAVE EN EL SQUASHFS ====="
SQ_SRC="$SQ"
if [ ! -f "$SQ_SRC" ]; then
    # Sin arbol de compilacion local (p. ej. una ISO bajada de un Release):
    # se extrae el squashfs del propio ISO.
    xorriso -osirrox on -indev "$ISO" \
        -extract /live/filesystem.squashfs "$TMP/filesystem.squashfs" 2>/dev/null \
        || fail "no se pudo extraer /live/filesystem.squashfs del ISO"
    SQ_SRC="$TMP/filesystem.squashfs"
fi
unsquashfs -ll "$SQ_SRC" > "$TMP/sq.txt" 2>/dev/null || fail "no se pudo leer $SQ_SRC"
[ -s "$TMP/sq.txt" ] || fail "listado squashfs vacio"
MISSING=""

check_file() {
    local f="$1"
    if grep -qE "squashfs-root/${f}( ->.*)?$" "$TMP/sq.txt"; then
        echo "OK    $f"
    else
        echo "FALTA $f"
        MISSING="$MISSING $f"
    fi
}

for f in \
    usr/bin/Xorg usr/bin/startx usr/bin/fc-cache \
    usr/sbin/lightdm usr/bin/startlxde usr/bin/lxpanel usr/bin/pcmanfm \
    usr/bin/calamares usr/bin/pkexec usr/bin/openmsx \
    opt/openmsx22/bin/openmsx \
    opt/openmsx22/share/scripts/osd_menu.tcl \
    opt/openmsx22/share/extensions/fmpac.xml \
    opt/openmsx22/share/systemroms/cbios-old/README \
    usr/local/bin/msxweb.py usr/local/bin/msx-open usr/local/bin/msx-sysbios \
    usr/local/bin/msx-open-media usr/local/bin/msx-mirror-displays \
    usr/local/bin/msxcore-postinstall.sh \
    usr/local/bin/msx-volume-100.sh usr/local/bin/msx-usb-mount \
    usr/local/bin/msx-usb-umount usr/local/bin/msx-usb-clean \
    usr/local/bin/msx-media-cleanup \
    etc/systemd/system/msxweb.service \
    etc/systemd/system/msx-media-cleanup.service \
    etc/lightdm/lightdm.conf.d/50-msxcore.conf \
    etc/samba/smb.conf \
    etc/udev/rules.d/99-usb-automount.rules \
    etc/calamares/settings.conf \
    etc/calamares/branding/msxcore/branding.desc \
    etc/calamares/branding/msxcore/msxcore-logo.png \
    etc/calamares/branding/msxcore/msxcore-welcome.png \
    etc/calamares/modules/unpackfs.conf \
    etc/calamares/modules/shellprocess.conf \
    etc/calamares/modules/users.conf \
    usr/share/mime/packages/msxcore-msx.xml \
    usr/share/applications/msx-open.desktop \
    usr/share/applications/msxcore-media.desktop \
    usr/share/applications/msxcore-openmsx.desktop \
    usr/share/applications/msxcore-install.desktop \
    usr/share/backgrounds/msxcore-wallpaper.png \
    usr/share/icons/Papirus/index.theme \
    usr/share/icons/hicolor/16x16/apps/msxcore-live.png \
    usr/share/icons/hicolor/32x32/apps/msxcore-live.png \
    usr/share/icons/hicolor/48x48/apps/msxcore-live.png \
    usr/share/icons/hicolor/64x64/apps/msxcore-live.png \
    usr/share/icons/hicolor/128x128/apps/msxcore-live.png \
    usr/share/icons/hicolor/256x256/apps/msxcore-live.png \
    usr/share/icons/hicolor/512x512/apps/msxcore-live.png \
    usr/share/lxde/images/msxcore-menu.png \
    etc/xdg/libfm/libfm.conf \
    etc/xdg/mimeapps.list \
    home/msx/.config/libfm/libfm.conf \
    home/msx/.config/gtk-3.0/settings.ini \
    home/msx/.gtkrc-2.0 \
    etc/skel/.config/libfm/libfm.conf \
    home/msx/.config/lxpanel/LXDE/panels/panel \
    home/msx/.config/pcmanfm/LXDE/pcmanfm.conf \
    home/msx/.config/pcmanfm/LXDE/desktop-items-0.conf \
    home/msx/.config/lxsession/LXDE/autostart \
    home/msx/.gtk-bookmarks \
    home/msx/Desktop/MSXMEDIA.desktop \
    home/msx/Desktop/openMSX.desktop \
    home/msx/Desktop/Instalar\ MSXCore.desktop \
    etc/skel/.config/lxsession/LXDE/autostart \
    etc/skel/Desktop/MSXMEDIA.desktop; do
    check_file "$f"
done

echo "===== ICONO APROBADO Y EJECUCION DIRECTA ====="
for spec in \
    "usr/share/applications/msxcore-openmsx.desktop|Icon=msxcore-live" \
    "home/msx/Desktop/openMSX.desktop|Icon=msxcore-live" \
    "home/msx/.config/lxpanel/LXDE/panels/panel|image=/usr/share/lxde/images/msxcore-menu.png" \
    "home/msx/.config/gtk-3.0/settings.ini|gtk-icon-theme-name=Papirus" \
    "home/msx/.config/libfm/libfm.conf|quick_exec=1" \
    "etc/xdg/libfm/libfm.conf|quick_exec=1" \
    "etc/skel/.config/libfm/libfm.conf|quick_exec=1"; do
    f="${spec%%|*}"
    needle="${spec#*|}"
    if unsquashfs -cat "$SQ_SRC" "$f" 2>/dev/null | grep -qF -- "$needle"; then
        echo "OK    $f contiene $needle"
    else
        echo "FALTA $f no contiene $needle"
        MISSING="$MISSING contenido:$f"
    fi
done

echo "===== FIRMWARE LIBRE Y PERFILES DE MAQUINA ====="
for f in \
    home/msx/.openMSX/share/machines/MSX1_MSXCore.xml \
    home/msx/.openMSX/share/machines/MSX2_MSXCore.xml \
    home/msx/.openMSX/share/scripts/msx_menu.tcl \
    home/msx/.local/bin/start-openmsx.sh \
    home/msx/.openMSX/share/extensions/C-BIOS_Disk.xml \
    home/msx/.openMSX/share/systemroms/cbios_disk_034.rom \
    home/msx/.openMSX/share/systemroms/zerobas-main-eu.rom \
    home/msx/.openMSX/share/systemroms/cbios_logo_msx1.rom \
    home/msx/.openMSX/share/systemroms/sub.rom \
    home/msx/.openMSX/share/systemroms/cbios_main_msx2_eu.rom \
    home/msx/.openMSX/share/systemroms/cbios_logo_msx2.rom \
    home/msx/.openMSX/share/systemroms/cbios_sub.rom \
    home/msx/.openMSX/share/licenses/README.txt \
    home/msx/.openMSX/share/licenses/zerobas-LICENSE.txt \
    home/msx/.openMSX/share/licenses/C-BIOS-README.txt \
    home/msx/.openMSX/share/licenses/C-BIOS-0.34-README.txt; do
    check_file "$f"
done

# El antiguo kiosco openbox y las ROMs propietarias no deben estar en la imagen
for f in home/msx/.xinitrc home/msx/.bash_profile \
         etc/systemd/system/msx-kiosk.service usr/local/bin/msx-kiosk-start \
         home/msx/.config/openbox/autostart \
         home/msx/.openMSX/share/systemroms/MSX.ROM \
         home/msx/.openMSX/share/systemroms/MSX2.ROM \
         home/msx/.openMSX/share/systemroms/MSX2EXT.ROM \
         home/msx/.openMSX/share/systemroms/MSX2P.ROM \
         home/msx/.openMSX/share/systemroms/MSX2PEXT.ROM \
         home/msx/.openMSX/share/systemroms/DISK.ROM \
         home/msx/.openMSX/share/systemroms/KANJI.ROM; do
    if grep -qE "squashfs-root/${f}( ->.*)?$" "$TMP/sq.txt"; then
        echo "FALTA: no deberia existir $f"
        MISSING="$MISSING no-debe-existir:$f"
    else
        echo "OK    sin $f"
    fi
done

[ -z "$MISSING" ] || fail "faltan componentes en el squashfs:$MISSING"

echo "===== KERNEL E INITRD ====="
xorriso -indev "$ISO" -find /live -maxdepth 1 2>/dev/null | tee "$TMP/live.txt"
grep -q 'amd64' "$TMP/live.txt" || fail "no hay kernel amd64 en /live"
grep -q 'initrd' "$TMP/live.txt" || fail "no hay initrd en /live"

echo "OK: ISO verificada"
