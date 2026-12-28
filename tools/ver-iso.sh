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
    usr/bin/firefox-esr usr/lib/firefox-esr/firefox-esr \
    usr/share/applications/firefox-esr.desktop \
    usr/bin/synaptic-pkexec usr/sbin/synaptic \
    usr/share/applications/synaptic.desktop \
    usr/bin/nm-applet usr/bin/nm-connection-editor \
    usr/share/applications/nm-connection-editor.desktop \
    usr/share/icons/hicolor/scalable/apps/nm-device-wired.svg \
    etc/xdg/autostart/nm-applet.desktop \
    opt/openmsx22/bin/openmsx \
    opt/openmsx22/share/scripts/osd_menu.tcl \
    opt/openmsx22/share/extensions/fmpac.xml \
    opt/openmsx22/share/systemroms/cbios-old/README \
    usr/local/bin/msxweb.py usr/local/bin/msx-open usr/local/bin/msx-sysbios \
    usr/local/bin/msx-open-media usr/local/bin/msx-session-init \
    usr/local/bin/msx-session-autostart usr/local/bin/start-openmsx.sh \
    usr/local/bin/msx-mirror-displays \
    usr/local/bin/msxcore-postinstall.sh usr/local/bin/msxcore-installer \
    usr/local/bin/msx-volume-100.sh usr/local/bin/msx-usb-mount \
    usr/local/bin/msx-usb-umount usr/local/bin/msx-usb-clean \
    usr/local/bin/msx-media-cleanup usr/local/bin/msx-media-mount \
    usr/local/bin/msx-local-mount \
    etc/systemd/system/msxweb.service \
    etc/systemd/system/msx-media-cleanup.service \
    etc/lightdm/lightdm.conf.d/50-msxcore.conf \
    etc/samba/smb.conf \
    etc/msxcore/media-dir etc/msxcore/user \
    etc/udev/rules.d/99-usb-automount.rules \
    etc/calamares/settings.conf \
    etc/calamares/branding/msxcore/branding.desc \
    etc/calamares/branding/msxcore/show.qml \
    etc/calamares/branding/msxcore/msxcore-logo.png \
    etc/calamares/branding/msxcore/msxcore-welcome.png \
    etc/calamares/modules/unpackfs.conf \
    etc/calamares/modules/shellprocess.conf \
    etc/calamares/modules/packages.conf \
    etc/calamares/modules/users.conf \
    etc/calamares/modules/msxcore-network/main.py \
    etc/calamares/modules/msxcore-network/module.desc \
    etc/calamares/modules/msxcore-network.conf \
    usr/share/mime/packages/msxcore-msx.xml \
    usr/share/applications/msx-open.desktop \
    usr/share/applications/msxcore-media.desktop \
    usr/share/applications/msxcore-openmsx.desktop \
    usr/share/applications/msxcore-install.desktop \
    usr/share/backgrounds/msxcore-wallpaper.png \
    usr/share/icons/hicolor/16x16/apps/msxcore-live.png \
    usr/share/icons/hicolor/32x32/apps/msxcore-live.png \
    usr/share/icons/hicolor/48x48/apps/msxcore-live.png \
    usr/share/icons/hicolor/64x64/apps/msxcore-live.png \
    usr/share/icons/hicolor/128x128/apps/msxcore-live.png \
    usr/share/icons/hicolor/256x256/apps/msxcore-live.png \
    usr/share/icons/hicolor/512x512/apps/msxcore-live.png \
    usr/share/icons/MSXCore/cursor.theme \
    usr/share/icons/MSXCore/default.theme \
    usr/share/icons/MSXCore/index.theme \
    usr/share/icons/MSXCore/cursors/wait \
    usr/share/icons/MSXCore/cursors/watch \
    usr/share/icons/MSXCore/cursors/left_ptr_watch \
    usr/share/icons/MSXCore/cursors/progress \
    usr/share/icons/MSXCore/cursors/half-busy \
    usr/share/lxde/images/msxcore-menu.png \
    etc/gtk-3.0/settings.ini \
    etc/default/locale \
    etc/locale.conf \
    etc/xdg/lxsession/LXDE/desktop.conf \
    etc/xdg/libfm/libfm.conf \
    etc/xdg/mimeapps.list \
    home/msx/.config/libfm/libfm.conf \
    etc/skel/.config/libfm/libfm.conf \
    home/msx/.config/lxpanel/LXDE/panels/panel \
    home/msx/.config/pcmanfm/LXDE/pcmanfm.conf \
    home/msx/.config/pcmanfm/LXDE/desktop-items-0.conf \
    home/msx/.config/lxsession/LXDE/autostart \
    home/msx/.config/lxsession/LXDE/desktop.conf \
    home/msx/.gtk-bookmarks \
    home/msx/.gtkrc-2.0 \
    home/msx/.Xresources \
    home/msx/.openMSX/share/imgui.ini \
    home/msx/msx-media/README.TXT \
    home/msx/msx-media/LEEME.TXT \
    home/msx/msx-media/SYSBIOS/README.TXT \
    home/msx/msx-media/SYSBIOS/RainBIOS-LICENSES.txt \
    home/msx/msx-media/SYSBIOS/machines/RainBIOS_MSX1.xml \
    home/msx/msx-media/SYSBIOS/systemroms/rainbios_msx1.rom \
    home/msx/Desktop/MSXMEDIA.desktop \
    home/msx/Desktop/openMSX.desktop \
    home/msx/Desktop/Firefox.desktop \
    home/msx/Desktop/Install\ MSXCore.desktop \
    home/msx/Desktop/Docs/README.md \
    home/msx/Desktop/Docs/README.es.md \
    etc/skel/.config/lxsession/LXDE/autostart \
    etc/skel/.config/lxsession/LXDE/desktop.conf \
    etc/skel/.gtkrc-2.0 \
    etc/skel/.Xresources \
    etc/skel/Desktop/MSXMEDIA.desktop \
    etc/skel/Desktop/Firefox.desktop \
    etc/skel/Desktop/Docs/README.md \
    etc/skel/Desktop/Docs/README.es.md; do
    check_file "$f"
done

echo "===== ICONO APROBADO Y EJECUCION DIRECTA ====="
for spec in \
    "usr/share/applications/msxcore-openmsx.desktop|Icon=msxcore-live" \
    "usr/share/applications/msxcore-openmsx.desktop|Exec=/usr/local/bin/start-openmsx.sh" \
    "home/msx/Desktop/openMSX.desktop|Icon=msxcore-live" \
    "home/msx/Desktop/openMSX.desktop|Exec=/usr/local/bin/start-openmsx.sh" \
    "home/msx/.config/lxpanel/LXDE/panels/panel|image=/usr/share/lxde/images/msxcore-menu.png" \
    "home/msx/.config/libfm/libfm.conf|quick_exec=1" \
    "etc/xdg/libfm/libfm.conf|quick_exec=1" \
    "etc/skel/.config/libfm/libfm.conf|quick_exec=1" \
    "usr/share/applications/msxcore-install.desktop|Exec=/usr/local/bin/msxcore-installer" \
    "usr/share/applications/msxcore-install.desktop|Name=Install MSXCore Modern" \
    "home/msx/Desktop/Install MSXCore.desktop|Exec=/usr/local/bin/msxcore-installer" \
    "home/msx/Desktop/Firefox.desktop|Exec=firefox-esr" \
    "home/msx/.config/lxpanel/LXDE/panels/panel|id=firefox-esr.desktop" \
    "home/msx/.config/lxpanel/LXDE/panels/panel|id=synaptic.desktop" \
    "home/msx/.config/lxpanel/LXDE/panels/panel|id=nm-connection-editor.desktop" \
    "etc/skel/.config/lxpanel/LXDE/panels/panel|id=synaptic.desktop" \
    "etc/skel/.config/lxpanel/LXDE/panels/panel|id=nm-connection-editor.desktop" \
    "usr/share/applications/nm-connection-editor.desktop|Icon=nm-device-wired" \
    "etc/default/locale|LANG=en_US.UTF-8" \
    "etc/calamares/branding/msxcore/show.qml|Installing MSXCore Modern" \
    "etc/calamares/modules/users.conf|allowWeakPasswords: true" \
    "etc/calamares/modules/users.conf|allowWeakPasswordsDefault: true" \
    "usr/local/bin/msxweb.py|MSXMEDIA Files" \
    "usr/local/bin/msxweb.py|MSXWEB_PAM" \
    "usr/local/bin/msxcore-postinstall.sh|MSXWEB_PAM=1" \
    "usr/local/bin/msxcore-postinstall.sh|map to guest = never" \
    "usr/local/bin/msxcore-postinstall.sh|LOCALDISK" \
    "usr/local/bin/msxcore-postinstall.sh|passwd -l msx" \
    "usr/local/bin/msxcore-postinstall.sh|SYSBIOS/extensions" \
    "usr/local/bin/msx-sysbios|extensions" \
    "usr/local/bin/msx-sysbios|USB-MSXMEDIA" \
    "home/msx/msx-media/SYSBIOS/README.TXT|More extensions" \
    "home/msx/msx-media/SYSBIOS/README.TXT|AÑADIR UNA EXTENSIÓN" \
    "home/msx/.openMSX/share/scripts/msx_menu.tcl|More extensions" \
    "usr/local/bin/msx-local-mount|LOCALDISK" \
    "etc/udev/rules.d/99-usb-automount.rules|msx-local-mount" \
    "etc/calamares/settings.conf|msxcore-network" \
    "etc/calamares/modules/msxcore-network/main.py|smbpasswd" \
    "usr/share/applications/msxcore-media.desktop|Exec=/usr/local/bin/msx-open-media" \
    "home/msx/Desktop/MSXMEDIA.desktop|Exec=/usr/local/bin/msx-open-media" \
    "home/msx/.config/lxsession/LXDE/autostart|@lxpolkit" \
    "home/msx/.config/lxsession/LXDE/autostart|msx-session-init" \
    "home/msx/.config/lxsession/LXDE/autostart|@/usr/local/bin/msx-session-autostart" \
    "etc/skel/.config/lxsession/LXDE/autostart|@/usr/local/bin/msx-session-autostart" \
    "usr/local/bin/msx-session-autostart|MSXCORE_LXDE_READY" \
    "usr/local/bin/msx-session-autostart|MSXCORE_INSTALLER_MODE" \
    "usr/local/bin/msx-session-autostart|msxcore\\.installer=1" \
    "usr/local/bin/msx-session-autostart|/usr/local/bin/start-openmsx.sh" \
    "home/msx/.config/lxsession/LXDE/desktop.conf|sGtk/CursorThemeName=MSXCore" \
    "etc/skel/.config/lxsession/LXDE/desktop.conf|sGtk/CursorThemeName=MSXCore" \
    "etc/xdg/lxsession/LXDE/desktop.conf|sGtk/CursorThemeName=MSXCore" \
    "home/msx/.gtkrc-2.0|gtk-cursor-theme-name=\"MSXCore\"" \
    "home/msx/.Xresources|Xcursor.theme: MSXCore" \
    "etc/gtk-3.0/settings.ini|gtk-cursor-theme-name=MSXCore" \
    "usr/share/icons/MSXCore/default.theme|Inherits=MSXCore" \
    "usr/local/bin/msx-session-init|--set-wallpaper" \
    "home/msx/.openMSX/share/imgui.ini|showQuickSetupEditor=0" \
    "home/msx/.openMSX/share/scripts/msx_menu.tcl|bind F8 msxmenu::open" \
    "home/msx/.config/pcmanfm/LXDE/desktop-items-0.conf|wallpaper_mode=stretch" \
    "home/msx/.config/pcmanfm/LXDE/pcmanfm.conf|wallpaper_mode=stretch" \
    "home/msx/.config/lxpanel/LXDE/panels/panel|background=0" \
    "usr/local/bin/msxcore-installer|sudo -n" \
    "etc/calamares/branding/msxcore/branding.desc|slideshow: \"show.qml\"" \
    "home/msx/Desktop/Docs/README.md|Wait cursor" \
    "home/msx/Desktop/Docs/README.es.md|Cursor de espera"; do
    f="${spec%%|*}"
    needle="${spec#*|}"
    if unsquashfs -cat "$SQ_SRC" "$f" 2>/dev/null | grep -qF -- "$needle"; then
        echo "OK    $f contiene $needle"
    else
        echo "FALTA $f no contiene $needle"
        MISSING="$MISSING contenido:$f"
    fi
done

# El acceso directo MSXMEDIA solo abre el explorador (no lanza openMSX ni el
# instalador); el autostart es el unico que abre openMSX en el inicio.
if unsquashfs -cat "$SQ_SRC" usr/local/bin/msx-open-media 2>/dev/null | grep -qE 'start-openmsx|openmsx|msxcore\.installer=1|msxcore-installer'; then
    echo "FALTA: msx-open-media no deberia lanzar openMSX ni el instalador"
    MISSING="$MISSING msx-open-media-solo-carpeta"
else
    echo "OK    msx-open-media solo abre PCManFM en MSXMEDIA"
fi
if unsquashfs -cat "$SQ_SRC" home/msx/.config/lxsession/LXDE/autostart 2>/dev/null | grep -qF 'msx-open-media'; then
    echo "FALTA: el autostart no deberia abrir PCManFM/MSXMEDIA"
    MISSING="$MISSING autostart-sin-pcmanfm"
else
    echo "OK    autostart sin PCManFM/MSXMEDIA"
fi

echo "===== ESQUELETO DE MSXMEDIA ====="
for d in ROM CAS DSK UTILES LOCALDISK \
         SYSBIOS/machines SYSBIOS/extensions SYSBIOS/systemroms; do
    if grep -qE "squashfs-root/home/msx/msx-media/${d}( ->.*)?$" "$TMP/sq.txt"; then
        echo "OK    home/msx/msx-media/${d}"
    else
        echo "FALTA home/msx/msx-media/${d}"
        MISSING="$MISSING msxmedia:$d"
    fi
done
if grep -qE "squashfs-root/home/msx/msx-media/SYSBIOS/LEEME.txt( ->.*)?$" "$TMP/sq.txt"; then
    echo "FALTA: SYSBIOS debe tener un unico README.txt (sin LEEME.txt)"
    MISSING="$MISSING sysbios-leeme"
else
    echo "OK    SYSBIOS sin LEEME.txt duplicado"
fi

if unsquashfs -cat "$SQ_SRC" etc/calamares/modules/users.conf 2>/dev/null | grep -qF 'libpwquality'; then
    echo "FALTA: users.conf no deberia contener libpwquality"
    MISSING="$MISSING users-sin-pwquality"
else
    echo "OK    users.conf sin libpwquality (cualquier contrasena no vacia)"
fi

echo "===== GESTOR DE APLICACIONES Y RED GRAFICA ====="
unsquashfs -cat "$SQ_SRC" etc/calamares/modules/packages.conf > "$TMP/packages.conf" 2>/dev/null || true
if grep -q 'try_remove:' "$TMP/packages.conf" \
   && awk '/try_remove:/{exit} /- .(live-task-localisation|live-task-recommended|live-tools|live-boot-doc|live-config-doc)./{bad=1} END{exit bad}' "$TMP/packages.conf"; then
    echo "OK    packages.conf usa try_remove para paquetes que pueden faltar en apt"
else
    echo "FALTA: packages.conf no protege la purga con try_remove"
    MISSING="$MISSING packages-try-remove"
fi
unsquashfs -cat "$SQ_SRC" var/lib/dpkg/status > "$TMP/dpkg-status" 2>/dev/null || true
for p in synaptic network-manager-gnome network-manager-applet nm-connection-editor python3-pam; do
    if grep -q "^Package: $p\$" "$TMP/dpkg-status"; then
        echo "OK    paquete instalado: $p"
    else
        echo "FALTA paquete: $p"
        MISSING="$MISSING paquete:$p"
    fi
done
for p in live-task-localisation live-task-recommended; do
    if grep -q "^Package: $p\$" "$TMP/dpkg-status"; then
        echo "FALTA: $p no deberia estar instalado en la imagen"
        MISSING="$MISSING no-instalado:$p"
    else
        echo "OK    sin $p instalado"
    fi
done

echo "===== MENU F8, PANEL Y CURSORES ====="
# El menu F8 ya no abre con la tecla Windows/Start ni tiene General Menu
for needle in LSUPER RSUPER 'General Menu' '@general'; do
    if unsquashfs -cat "$SQ_SRC" home/msx/.openMSX/share/scripts/msx_menu.tcl 2>/dev/null | grep -qF -- "$needle"; then
        echo "FALTA: msx_menu.tcl no deberia contener $needle"
        MISSING="$MISSING menu-f8:$needle"
    else
        echo "OK    msx_menu.tcl sin $needle"
    fi
done
# El panel usa System theme: sin fondo de imagen ni color solido
for needle in 'background=1' 'backgroundfile='; do
    if unsquashfs -cat "$SQ_SRC" home/msx/.config/lxpanel/LXDE/panels/panel 2>/dev/null | grep -qF -- "$needle"; then
        echo "FALTA: panel no deberia contener $needle"
        MISSING="$MISSING panel:$needle"
    else
        echo "OK    panel sin $needle"
    fi
done
# Xcursor usa el tema MSXCore por defecto (alternativa x-cursor-theme).
# default.theme hereda de MSXCore: asi el tema "default" de libXcursor
# resuelve al cursor de espera MSXCore y no a Adwaita/DMZ-White.
if grep -qE 'etc/alternatives/x-cursor-theme -> /usr/share/icons/MSXCore/default.theme' "$TMP/sq.txt" \
   && unsquashfs -cat "$SQ_SRC" usr/share/icons/MSXCore/default.theme 2>/dev/null | grep -qF 'Inherits=MSXCore'; then
    echo "OK    x-cursor-theme apunta a MSXCore (default.theme)"
else
    echo "FALTA: x-cursor-theme no apunta a /usr/share/icons/MSXCore/default.theme"
    MISSING="$MISSING alternativa-xcursor"
fi
# lxsession solo lee sGtk/CursorThemeName; sNet/ era la clave erronea
for f in home/msx/.config/lxsession/LXDE/desktop.conf \
         etc/skel/.config/lxsession/LXDE/desktop.conf \
         etc/xdg/lxsession/LXDE/desktop.conf; do
    if unsquashfs -cat "$SQ_SRC" "$f" 2>/dev/null | grep -qF 'sNet/CursorThemeName'; then
        echo "FALTA: $f conserva sNet/CursorThemeName"
        MISSING="$MISSING cursor-snet:$f"
    else
        echo "OK    $f sin sNet/CursorThemeName"
    fi
done

echo "===== MENU DE ARRANQUE (GRUB Y SYSLINUX) ====="
xorriso -osirrox on -indev "$ISO" -extract /boot/grub/grub.cfg "$TMP/grub.cfg" 2>/dev/null || true
if [ -s "$TMP/grub.cfg" ] && grep -qF 'Install MSXCore Modern' "$TMP/grub.cfg" \
   && grep -qF 'msxcore.installer=1' "$TMP/grub.cfg" \
   && ! grep -qF 'Instalar MSXCore' "$TMP/grub.cfg"; then
    echo "OK    GRUB incluye Install MSXCore Modern (msxcore.installer=1)"
else
    echo "FALTA: GRUB no incluye la entrada en ingles Install MSXCore Modern"
    MISSING="$MISSING grub-installer"
fi
if [ -s "$TMP/grub.cfg" ] && grep -qF 'menuentry "MSXCore Modern"' "$TMP/grub.cfg"; then
    echo "OK    GRUB entrada normal MSXCore Modern"
else
    echo "FALTA: GRUB no tiene la entrada normal MSXCore Modern"
    MISSING="$MISSING grub-normal"
fi
xorriso -osirrox on -indev "$ISO" -extract /isolinux/live.cfg "$TMP/live.cfg" 2>/dev/null || true
if [ -s "$TMP/live.cfg" ] && grep -qF 'Install MSXCore Modern' "$TMP/live.cfg" \
   && grep -qF 'msxcore.installer=1' "$TMP/live.cfg" \
   && ! grep -qF 'Instalar MSXCore' "$TMP/live.cfg"; then
    echo "OK    syslinux incluye Install MSXCore Modern (msxcore.installer=1)"
else
    echo "FALTA: syslinux no incluye la entrada en ingles Install MSXCore Modern"
    MISSING="$MISSING syslinux-installer"
fi
# Textos visibles del sistema por defecto en ingles (sin restos en espanol)
for f in usr/share/applications/msxcore-install.desktop \
         usr/share/applications/msxcore-media.desktop \
         usr/share/applications/msxcore-openmsx.desktop \
         usr/share/applications/msx-open.desktop \
         home/msx/Desktop/Install\ MSXCore.desktop \
         home/msx/Desktop/MSXMEDIA.desktop \
         home/msx/Desktop/openMSX.desktop \
         etc/calamares/branding/msxcore/show.qml \
         usr/local/bin/msx-open usr/local/bin/msxcore-installer \
         usr/local/bin/msxweb.py etc/calamares/branding/msxcore/branding.desc; do
    if unsquashfs -cat "$SQ_SRC" "$f" 2>/dev/null | grep -qE 'Instalar|Instalando|Instala MSXCore|Abre MSXMEDIA|Arranca openMSX|Carpeta de archivos|Emulador de MSX|Archivos MSXMEDIA|Servidor web local|Subir archivos|Nueva carpeta|Descargar|Renombrar|Borrar|Guardar|Cancelar|No se encontro|Autenticacion requerida'; then
        echo "FALTA: $f aun contiene textos visibles en espanol"
        MISSING="$MISSING texto-es:$f"
    else
        echo "OK    $f sin textos visibles en espanol"
    fi
done

echo "===== FIRMWARE LIBRE Y PERFILES DE MAQUINA ====="
for f in \
    home/msx/.openMSX/share/machines/C-BIOS_MSX1.xml \
    home/msx/.openMSX/share/machines/C-BIOS_MSX2.xml \
    home/msx/.openMSX/share/machines/C-BIOS_MSX2+.xml \
    home/msx/.openMSX/share/machines/C-BIOS_MSXturboR.xml \
    home/msx/.openMSX/share/extensions/C-BIOS_Disk.xml \
    home/msx/.openMSX/share/extensions/C-BIOS_Disk_2drives.xml \
    home/msx/.openMSX/share/extensions/C-BIOS_MSX-DOS2.xml \
    home/msx/.openMSX/share/extensions/C-BIOS_MSX-MUSIC.xml \
    home/msx/.openMSX/share/scripts/msx_menu.tcl \
    usr/local/bin/start-openmsx.sh \
    home/msx/.openMSX/share/systemroms/cbios_main_msx1.rom \
    home/msx/.openMSX/share/systemroms/cbios_logo_msx1.rom \
    home/msx/.openMSX/share/systemroms/cbios_main_msx2.rom \
    home/msx/.openMSX/share/systemroms/cbios_logo_msx2.rom \
    home/msx/.openMSX/share/systemroms/cbios_sub_msx2.rom \
    home/msx/.openMSX/share/systemroms/cbios_main_msx2+.rom \
    home/msx/.openMSX/share/systemroms/cbios_logo_msx2+.rom \
    home/msx/.openMSX/share/systemroms/cbios_sub_msx2+.rom \
    home/msx/.openMSX/share/systemroms/cbios_kanji_driver.rom \
    home/msx/.openMSX/share/systemroms/cbios_music.rom \
    home/msx/.openMSX/share/systemroms/cbios_kanji.rom \
    home/msx/.openMSX/share/systemroms/cbios_msxtr.rom \
    home/msx/.openMSX/share/systemroms/cbios_music_msxtr.rom \
    home/msx/.openMSX/share/systemroms/cbios_dos2.rom \
    home/msx/.openMSX/share/systemroms/cbios_disk.rom \
    home/msx/.openMSX/share/systemroms/cbios_music_cart_64k.rom \
    home/msx/.openMSX/share/licenses/README.txt \
    home/msx/.openMSX/share/licenses/C-BIOS-README.txt \
    home/msx/.openMSX/share/licenses/C-BIOS-KANJI-LICENSE.txt; do
    check_file "$f"
done

# El antiguo kiosco openbox y las ROMs propietarias no deben estar en la imagen
for f in home/msx/.xinitrc home/msx/.bash_profile \
         etc/systemd/system/msx-kiosk.service usr/local/bin/msx-kiosk-start \
         home/msx/.config/openbox/autostart \
         home/msx/Desktop/Instalar\ MSXCore.desktop \
         etc/skel/Desktop/Instalar\ MSXCore.desktop \
         home/msx/.openMSX/share/machines/MSX1_MSXCore.xml \
         home/msx/.openMSX/share/machines/MSX2_MSXCore.xml \
         home/msx/.openMSX/share/systemroms/cbios_disk_034.rom \
         home/msx/.openMSX/share/systemroms/cbios_main_msx2_eu.rom \
         home/msx/.openMSX/share/systemroms/cbios_sub.rom \
         home/msx/.openMSX/share/systemroms/sub.rom \
         home/msx/.openMSX/share/systemroms/zerobas-main-eu.rom \
         home/msx/.openMSX/share/licenses/C-BIOS-0.34-README.txt \
         home/msx/.openMSX/share/licenses/zerobas-LICENSE.txt \
         home/msx/.openMSX/share/licenses/zerobas-LICENSE-C-BIOS.txt \
         home/msx/.openMSX/share/licenses/zerobas-README.txt \
         home/msx/.openMSX/share/systemroms/MSX.ROM \
         home/msx/.openMSX/share/systemroms/MSX2.ROM \
         home/msx/.openMSX/share/systemroms/MSX2EXT.ROM \
         home/msx/.openMSX/share/systemroms/MSX2P.ROM \
         home/msx/.openMSX/share/systemroms/MSX2PEXT.ROM \
         home/msx/.openMSX/share/systemroms/DISK.ROM \
         home/msx/.openMSX/share/systemroms/KANJI.ROM \
         home/msx/msx-media/SYSBIOS/LEEME.txt; do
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
