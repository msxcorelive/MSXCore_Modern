#!/bin/bash
# Genera el proyecto live-build "MSXCore Modern" (idempotente)
set -euo pipefail
export DEBIAN_FRONTEND=noninteractive

PROJ="$(cd "$(dirname "$0")" && pwd)"

# Barras de progreso para descargas/instalacion de paquetes en local
. "$PROJ/tools/progress.sh"

# Directorios que se regeneran por completo en cada ejecucion
INC="$PROJ/config/includes.chroot"

# apt-cacher-ng en 127.0.0.1:3142 es opcional: si no esta escuchando (CI,
# contenedor, otra maquina) se usan los mirrors directos de Debian.
if (exec 3<>/dev/tcp/127.0.0.1/3142) 2>/dev/null; then
    DEBIAN_MIRROR="http://127.0.0.1:3142/deb.debian.org/debian"
    APT_PROXY='Acquire::http::Proxy "http://127.0.0.1:3142";
Acquire::https::Proxy "http://127.0.0.1:3142";'
else
    DEBIAN_MIRROR="http://deb.debian.org/debian"
    APT_PROXY=""
fi

SKIP_LB="${MSXCORE_SKIP_LB:-0}"

if [ "$SKIP_LB" != "1" ]; then
echo "[1/6] Dependencias de compilacion..."
apt_progress_update
# NOTA: live-build se instala aparte desde Debian (paquete 1:20250505+deb13u1);
# el de Ubuntu no soporta UEFI.
apt_progress_install \
  debootstrap xorriso squashfs-tools isolinux syslinux-common syslinux-utils \
  mtools dosfstools grub-pc-bin grub-efi-amd64-bin librsvg2-bin \
  qemu-system-x86 ovmf socat imagemagick \
  debian-archive-keyring ca-certificates

# El live-build de Ubuntu no soporta UEFI: usar el de Debian 13
if ! lb --version 2>/dev/null | grep -q deb13; then
    echo "Instalando live-build de Debian 13..."
    systemctl enable --now apt-cacher-ng 2>/dev/null || true
    download_progress \
      "$DEBIAN_MIRROR/pool/main/l/live-build/live-build_20250505+deb13u1_all.deb" \
      /tmp/live-build.deb "  Descargando live-build 20250505+deb13u1..."
    apt-get remove -y -qq live-build 2>/dev/null || true
    dpkg_progress_install /tmp/live-build.deb
fi
fi

echo "[2/6] Estructura del proyecto..."
mkdir -p "$PROJ"/config/package-lists
mkdir -p "$PROJ"/config/apt

# apt del build a traves de apt-cacher-ng cuando esta disponible. live-build
# copia este fichero al chroot y lo elimina antes de empaquetar, asi que la
# imagen final conserva los mirrors reales. Evita descargar dos veces los
# mismos .deb e indices.
cat > "$PROJ"/config/apt/apt.conf <<EOF
${APT_PROXY}
Acquire::Languages "none";
Acquire::Retries "5";
Acquire::http::Timeout "30";
EOF

# (los restos de builds anteriores se limpian al inicio de este script)
# Los hooks de chroot de live-build se leen de config/hooks/normal/*.chroot
# (config/hooks/live/*.chroot solo se ejecuta ademas si existe algun hook
# en normal; con todos en live, live-build los saltaba en silencio).
rm -rf "$PROJ"/config/hooks/live/0051-openmsx19.hook.chroot \
       "$PROJ"/config/hooks/live/0051-openmsx22.hook.chroot \
       "$PROJ"/config/hooks/live/0052-usbutils.hook.chroot \
       "$PROJ"/config/hooks/live/0100-msx.hook.chroot \
       "$INC"/etc/systemd/system/getty@tty1.service.d \
       "$INC"/etc/systemd/system/msx-kiosk.service \
       "$INC"/etc/systemd/system/multi-user.target.wants \
       "$INC"/usr/local/bin/msx-kiosk-start \
       "$INC"/home/msx/.xinitrc \
       "$INC"/home/msx/.bash_profile \
       "$INC"/home/msx/.local/bin/start-openmsx.sh \
       "$INC"/home/msx/.config/openbox \
       "$INC"/etc/msxcore/installed \
       "$INC"/etc/calamares \
       "$INC"/etc/lightdm \
       "$INC"/etc/samba \
       "$INC"/opt/openmsx19 \
       "$INC"/opt/openmsx22 \
       "$INC"/usr/local/bin/msx-open \
       "$INC"/usr/local/bin/msx-sysbios \
       "$INC"/usr/local/bin/msx-open-media \
       "$INC"/usr/local/bin/msx-session-init \
       "$INC"/usr/local/bin/msx-session-autostart \
       "$INC"/usr/local/bin/msx-mirror-displays \
       "$INC"/usr/local/bin/start-openmsx.sh \
       "$INC"/usr/local/bin/msx-media-mount \
       "$INC"/usr/local/bin/msx-local-mount \
       "$INC"/usr/local/bin/msxweb.py \
       "$INC"/usr/local/bin/msxcore-postinstall.sh \
       "$INC"/usr/local/bin/msxcore-installer \
       "$INC"/usr/share/applications/msx-open.desktop \
       "$INC"/usr/share/applications/msxcore-media.desktop \
       "$INC"/usr/share/applications/msxcore-openmsx.desktop \
       "$INC"/usr/share/applications/msxcore-install.desktop \
       "$INC"/usr/share/backgrounds/msxcore-wallpaper.png \
       "$INC"/usr/share/icons/hicolor \
       "$INC"/usr/share/icons/MSXCore \
       "$INC"/usr/share/lxde/images/msxcore-menu.png \
       "$INC"/etc/xdg/libfm/libfm.conf \
       "$INC"/etc/gtk-3.0/settings.ini \
       "$INC"/etc/xdg/lxsession/LXDE/desktop.conf \
       "$INC"/usr/share/mime/packages/msxcore-msx.xml \
       "$INC"/etc/xdg/mimeapps.list \
       "$PROJ"/vendor/openmsx19
rm -rf "$PROJ"/config/includes.chroot/opt/lsusb

mkdir -p "$PROJ"/config/hooks/normal "$PROJ"/config/hooks/live
mkdir -p "$INC"/etc/X11/xorg.conf.d \
         "$INC"/etc/default \
         "$INC"/etc/network \
         "$INC"/etc/systemd/system \
         "$INC"/etc/lightdm/lightdm.conf.d \
         "$INC"/etc/samba \
         "$INC"/etc/xdg \
         "$INC"/usr/local/bin \
         "$INC"/usr/share/applications \
         "$INC"/usr/share/mime/packages \
         "$INC"/usr/share/backgrounds \
         "$INC"/home/msx/.local/bin \
         "$INC"/etc/skel \
         "$INC"/etc/msxcore \
         "$INC"/etc/udev/rules.d

# Configuracion por defecto del usuario/carpeta de medios activos. En live es
# la cuenta msx; el postinstalador la cambia al usuario creado por Calamares.
printf '%s\n' '/home/msx/msx-media' > "$INC"/etc/msxcore/media-dir
printf '%s\n' 'msx' > "$INC"/etc/msxcore/user
chmod 644 "$INC"/etc/msxcore/media-dir "$INC"/etc/msxcore/user

echo "[3/6] Lista de paquetes..."
cat > "$PROJ"/config/package-lists/msx.list.chroot <<'EOF'
systemd-sysv
udev
dbus
console-setup
keyboard-configuration
locales
ca-certificates
sudo
alsa-utils
pciutils
libusb-1.0-0

# Xorg, video y sonido
xserver-xorg-core
xserver-xorg-legacy
xserver-xorg-input-libinput
xserver-xorg-video-intel
xserver-xorg-video-ati
xserver-xorg-video-nouveau
xserver-xorg-video-vesa
xserver-xorg-video-fbdev
libgl1
libgl1-mesa-dri
libglx-mesa0
libegl-mesa0
mesa-utils
xinit
xauth
x11-xserver-utils
x11-utils
x11-xkb-utils
libglew2.2
libogg0
libpng16-16t64
libsdl2-2.0-0
libsdl2-ttf-2.0-0
libtcl8.6
libtheora0
libvorbis0a
libasound2t64
alsa-ucm-conf
alsa-topology-conf

# Escritorio LXDE + LightDM (autologin)
lxde-core
lxde-common
lxde-icon-theme
lxpanel
lxmenu-data
libfm-modules
pcmanfm
lxsession
lxterminal
lxpolkit
lxrandr
lxinput
lxsession-logout
mousepad
gpicview
xarchiver
xdg-user-dirs
xdg-utils
desktop-file-utils
shared-mime-info
hicolor-icon-theme
libnotify-bin
notification-daemon
fonts-dejavu-core
fonts-liberation
lightdm
lightdm-gtk-greeter
pkexec
polkitd

# Red, archivos compartidos y medios extraibles
network-manager
# Applet de bandeja y editor de conexiones (Ethernet, Wi-Fi, VPN...)
network-manager-gnome
wpasupplicant
rfkill
samba
avahi-daemon
libnss-mdns
ntfs-3g
exfatprogs

# Gestor grafico de aplicaciones
synaptic

# Gestor web de MSXMEDIA (Flask + Waitress); python3-pam valida con PAM la
# contrasena del usuario instalado en el sistema local
python3-flask
python3-waitress
python3-pam

# Navegador web
firefox-esr

# Instalador Calamares en el sistema live
calamares
squashfs-tools
grub2-common
grub-pc-bin
grub-efi-amd64-bin
os-prober
efibootmgr
parted
gdisk
dosfstools
e2fsprogs
rsync
unzip
nano

# Firmware y microcodigo
firmware-linux
firmware-sof-signed
alsa-firmware-loaders
firmware-amd-graphics
firmware-iwlwifi
firmware-atheros
firmware-brcm80211
firmware-realtek
firmware-misc-nonfree
intel-microcode
amd64-microcode
cbios
EOF

echo "[4/6] Configuracion del sistema (includes)..."
# Autoarranque: 5 s en el menu syslinux (BIOS) y en GRUB (UEFI)
mkdir -p "$PROJ"/config/bootloaders/isolinux "$PROJ"/config/bootloaders/grub-pc
printf 'include menu.cfg\ndefault menu.c32\nprompt 0\ntimeout 50\n' \
    > "$PROJ"/config/bootloaders/isolinux/isolinux.cfg
cat > "$PROJ"/config/bootloaders/grub-pc/config.cfg <<'EOF'
set timeout=5
set default=0

# Menu de texto tradicional de GRUB: sin tema, fondo ni pitido
terminal_output console
EOF

# Menu de texto de syslinux (BIOS), sin splash grafico
mkdir -p "$PROJ"/config/includes.binary/isolinux
if [ "$SKIP_LB" != "1" ]; then
    cp /usr/lib/syslinux/modules/bios/menu.c32 \
       "$PROJ"/config/includes.binary/isolinux/menu.c32
fi

# LightDM: autologin del usuario msx en la sesion LXDE
cat > "$INC"/etc/lightdm/lightdm.conf.d/50-msxcore.conf <<'EOF'
[Seat:*]
autologin-user=msx
autologin-user-timeout=0
autologin-session=LXDE
user-session=LXDE
greeter-session=lightdm-gtk-greeter
display-setup-script=/usr/local/bin/msx-mirror-displays
EOF

cat > "$INC"/etc/default/keyboard <<'EOF'
XKBMODEL="pc105"
XKBLAYOUT="us"
XKBVARIANT="intl"
XKBOPTIONS=""
BACKSPACE="guess"
EOF

# Misma distribucion para Xorg. Sin este fichero X usaria el layout por
# defecto (us simple); con el, Xorg y la consola coinciden en "English (US,
# intl., with dead keys)".
cat > "$INC"/etc/X11/xorg.conf.d/00-keyboard.conf <<'EOF'
Section "InputClass"
    Identifier "system-keyboard"
    MatchIsKeyboard "on"
    Option "XkbModel" "pc105"
    Option "XkbLayout" "us"
    Option "XkbVariant" "intl"
    Option "XkbOptions" ""
EndSection
EOF

cat > "$INC"/etc/default/locale <<'EOF'
LANG=en_US.UTF-8
LANGUAGE=en_US:en
EOF

cat > "$INC"/etc/locale.conf <<'EOF'
LANG=en_US.UTF-8
EOF

cat > "$INC"/etc/locale.gen <<'EOF'
en_US.UTF-8 UTF-8
es_ES.UTF-8 UTF-8
EOF

cat > "$INC"/etc/timezone <<'EOF'
America/Caracas
EOF

cat > "$INC"/etc/hostname <<'EOF'
MSXCORE
EOF

cat > "$INC"/etc/hosts <<'EOF'
127.0.0.1 localhost
127.0.1.1 MSXCORE
EOF

cat > "$INC"/etc/X11/Xwrapper.config <<'EOF'
allowed_users=anybody
needs_root_rights=yes
EOF

# Red gestionada por NetworkManager; solo loopback queda para ifupdown
cat > "$INC"/etc/network/interfaces <<'EOF'
auto lo
iface lo inet loopback
EOF

# El montaje de MSXMEDIA lo hace udev al detectar la particion (ver regla)
rm -f "$INC"/etc/fstab

cat > "$INC"/usr/local/bin/msx-volume-100.sh <<'EOF'
#!/bin/bash
# Sube al 100% el mezclador del sistema (ALSA) y quita el silencio.
# Algunos portatiles arrancan con un nivel muy bajo.
export PATH=/usr/sbin:/usr/bin:/sbin:/bin
export LANG=C

# Controles de reproduccion habituales (cambian segun la tarjeta de sonido)
CONTROLES=(Master "Master Mono" PCM Headphone Speaker "Internal Speaker" \
           Front Surround Center LFE)

if command -v amixer >/dev/null 2>&1; then
    # Tarjeta por defecto y, por si cambia el orden, todas las tarjetas
    for ctl in "${CONTROLES[@]}"; do
        amixer -q sset "$ctl" 100% unmute >/dev/null 2>&1 || true
        for card in /proc/asound/card[0-9]*; do
            [ -e "$card" ] || continue
            n=${card##*card}
            amixer -q -c "$n" sset "$ctl" 100% unmute >/dev/null 2>&1 || true
        done
    done
fi

# Si en el futuro se usa PulseAudio/PipeWire, tambien su volumen
if command -v pactl >/dev/null 2>&1; then
    pactl set-sink-mute @DEFAULT_SINK@ 0 >/dev/null 2>&1 || true
    pactl set-sink-volume @DEFAULT_SINK@ 100% >/dev/null 2>&1 || true
fi

exit 0
EOF

# Memorias USB y discos locales conectados con el sistema ya arrancado: se
# montan como una carpeta mas dentro de msx-media (USB por etiqueta; discos
# HDD/SSD locales dentro de LOCALDISK).
for s in msx-usb-mount msx-usb-umount msx-usb-clean msx-media-cleanup msx-media-mount msx-local-mount; do
    cp "$PROJ"/assets/usb/"$s" "$INC"/usr/local/bin/"$s"
    chmod +x "$INC"/usr/local/bin/"$s"
done

# Limpieza al arrancar: borra las carpetas vacias que dejan las memorias USB
# montadas en ejecuciones anteriores. Conserva ROM/CAS/DSK/UTILES, las que son
# punto de montaje activo y las que tienen contenido.
cat > "$INC"/etc/systemd/system/msx-media-cleanup.service <<'SVC_EOF'
[Unit]
Description=MSXCore Modern: limpia carpetas residuales en MSXMEDIA
After=local-fs.target
DefaultDependencies=no

[Service]
Type=oneshot
ExecStart=/usr/local/bin/msx-media-cleanup
StandardOutput=journal
StandardError=journal
TimeoutSec=180

[Install]
WantedBy=multi-user.target
SVC_EOF
# El enlace de multi-user.target.wants lo crea systemctl enable en el hook
# 0100 (funciona igual en el chroot de live-build y en el sistema instalado).

# Gestor web de MSXMEDIA (Flask + Waitress en el puerto 80, usuario msx)
cp "$PROJ"/assets/web/msxweb.py "$INC"/usr/local/bin/msxweb.py
cat > "$INC"/etc/systemd/system/msxweb.service <<'EOF'
[Unit]
Description=MSXCore Modern: gestor web de MSXMEDIA
After=network-online.target local-fs.target
Wants=network-online.target

[Service]
Type=simple
User=msx
Group=msx
Environment=HOME=/home/msx
Environment=MSXWEB_ROOT=/home/msx/msx-media
Environment=MSXWEB_HOST=0.0.0.0
Environment=MSXWEB_PORT=80
Environment=MSXWEB_USER=msx
Environment=MSXWEB_PASSWORD=msxcore
AmbientCapabilities=CAP_NET_BIND_SERVICE
CapabilityBoundingSet=CAP_NET_BIND_SERVICE
NoNewPrivileges=yes
ProtectSystem=full
ProtectHome=read-only
ReadWritePaths=/home/msx/msx-media
PrivateTmp=yes
Restart=always
RestartSec=3
ExecStart=/usr/bin/python3 /usr/local/bin/msxweb.py

[Install]
WantedBy=multi-user.target
EOF

# Samba: carpeta MSXMEDIA compartida en la red local
cp "$PROJ"/assets/samba/smb.conf "$INC"/etc/samba/smb.conf

# Scripts de escritorio y asociaciones de ficheros MSX
cp "$PROJ"/assets/scripts/msx-open.sh "$INC"/usr/local/bin/msx-open
cp "$PROJ"/assets/scripts/msx-sysbios.sh "$INC"/usr/local/bin/msx-sysbios
cp "$PROJ"/assets/scripts/msx-open-media.sh "$INC"/usr/local/bin/msx-open-media
cp "$PROJ"/assets/scripts/msx-session-init.sh "$INC"/usr/local/bin/msx-session-init
cp "$PROJ"/assets/scripts/msx-session-autostart.sh "$INC"/usr/local/bin/msx-session-autostart
cp "$PROJ"/assets/scripts/msx-mirror-displays.sh "$INC"/usr/local/bin/msx-mirror-displays
cp "$PROJ"/assets/scripts/start-openmsx.sh "$INC"/usr/local/bin/start-openmsx.sh
cp "$PROJ"/assets/scripts/msxcore-postinstall.sh "$INC"/usr/local/bin/msxcore-postinstall.sh
cp "$PROJ"/assets/scripts/msxcore-installer.sh "$INC"/usr/local/bin/msxcore-installer
chmod +x "$INC"/usr/local/bin/msx-open "$INC"/usr/local/bin/msx-sysbios \
         "$INC"/usr/local/bin/msx-open-media "$INC"/usr/local/bin/msx-session-init \
         "$INC"/usr/local/bin/msx-session-autostart \
         "$INC"/usr/local/bin/msx-mirror-displays \
         "$INC"/usr/local/bin/start-openmsx.sh \
         "$INC"/usr/local/bin/msxcore-postinstall.sh "$INC"/usr/local/bin/msxcore-installer

cp "$PROJ"/assets/associations/msx-open.desktop "$INC"/usr/share/applications/msx-open.desktop
cp "$PROJ"/assets/associations/msxcore-msx.xml "$INC"/usr/share/mime/packages/msxcore-msx.xml
cp "$PROJ"/assets/applications/msxcore-media.desktop \
   "$PROJ"/assets/applications/msxcore-openmsx.desktop \
   "$PROJ"/assets/applications/msxcore-install.desktop \
   "$INC"/usr/share/applications/
cp "$PROJ"/assets/lxde/config/mimeapps.list "$INC"/etc/xdg/mimeapps.list
cp "$PROJ"/assets/branding/msxcore-wallpaper.png "$INC"/usr/share/backgrounds/msxcore-wallpaper.png

# Icono aprobado de MSXCore Live (MSX Pixel + cursor Live) en el tema
# hicolor para los iconos propios de MSXCore.
for size in 16 32 48 64 128 256 512; do
    mkdir -p "$INC"/usr/share/icons/hicolor/${size}x${size}/apps
    cp "$PROJ"/assets/icons/msxcore-live/msxcore-live-"$size".png \
       "$INC"/usr/share/icons/hicolor/${size}x${size}/apps/msxcore-live.png
done
# Variante horizontal baja para el boton del menu de LXPanel (barra de 30 px)
mkdir -p "$INC"/usr/share/lxde/images
cp "$PROJ"/assets/icons/msxcore-live/msxcore-live-menu.png \
   "$INC"/usr/share/lxde/images/msxcore-menu.png

# Tema de cursores MSXCore: cursor de espera con el icono aprobado y el
# subrayado naranja parpadeando (lento en espera generica, rapido cuando la
# aplicacion trabaja). El resto de cursores se heredan de Adwaita.
rm -rf "$INC"/usr/share/icons/MSXCore
mkdir -p "$INC"/usr/share/icons/MSXCore
cp -a "$PROJ"/assets/cursors/MSXCore/. "$INC"/usr/share/icons/MSXCore/
# GTK usa el tema de cursores tambien sin depender de XSETTINGS
mkdir -p "$INC"/etc/gtk-3.0
cp "$PROJ"/assets/gtk-3.0/settings.ini "$INC"/etc/gtk-3.0/settings.ini
# LXSession anuncia el tema de cursores al escritorio (XSETTINGS)
mkdir -p "$INC"/etc/xdg/lxsession/LXDE
cp "$PROJ"/assets/lxde/config/lxsession/LXDE/desktop.conf \
   "$INC"/etc/xdg/lxsession/LXDE/desktop.conf

# libfm lee quick_exec de libfm.conf, no de desktop-items-0.conf
mkdir -p "$INC"/etc/xdg/libfm
cp "$PROJ"/assets/lxde/config/libfm/libfm.conf "$INC"/etc/xdg/libfm/libfm.conf

# Escritorio LXDE: configuracion de msx y plantilla para usuarios nuevos (skel)
for dest in /home/msx /etc/skel; do
    rm -rf "$INC$dest/.config" "$INC$dest/Desktop" "$INC$dest/.gtk-bookmarks"
    rm -f "$INC$dest/.gtkrc-2.0" "$INC$dest/.Xresources"
    mkdir -p "$INC$dest"
    cp -a "$PROJ"/assets/lxde/config "$INC$dest/.config"
    cp -a "$PROJ"/assets/lxde/Desktop "$INC$dest/Desktop"
    cp "$PROJ"/assets/lxde/gtk-bookmarks "$INC$dest/.gtk-bookmarks"
    cp "$PROJ"/assets/lxde/gtkrc-2.0 "$INC$dest/.gtkrc-2.0"
    cp "$PROJ"/assets/lxde/Xresources "$INC$dest/.Xresources"
    chmod +x "$INC$dest"/Desktop/*.desktop
    # Guia de usuario en el escritorio: carpeta Docs con README en ingles y espanol
    mkdir -p "$INC$dest/Desktop/Docs"
    cp "$PROJ"/assets/docs/README.md "$PROJ"/assets/docs/README.es.md \
       "$INC$dest/Desktop/Docs/"
done

# Lanzador de openMSX 22 (pantalla completa + menu F8): assets/scripts/start-openmsx.sh
# se instala en /usr/local/bin/start-openmsx.sh y lo usan el autostart y los
# accesos directos openMSX.

# openMSX: perfiles de maquina, ROMs libres, menu F8, extension C-BIOS_Disk y
# licencias. Se borran los destinos para no arrastrar ficheros de builds
# anteriores (p. ej. FMPAC.ROM o las antiguas ROMs propietarias).
rm -rf "$INC"/home/msx/.openMSX
mkdir -p "$INC"/home/msx/.openMSX/share/systemroms \
         "$INC"/home/msx/.openMSX/share/machines \
         "$INC"/home/msx/.openMSX/share/scripts \
         "$INC"/home/msx/.openMSX/share/extensions \
         "$INC"/home/msx/.openMSX/share/licenses \
         "$INC"/home/msx/.openMSX/screenshots
cp "$PROJ"/assets/systemroms/*.rom "$INC"/home/msx/.openMSX/share/systemroms/
cp "$PROJ"/assets/machines/*.xml "$INC"/home/msx/.openMSX/share/machines/
cp "$PROJ"/assets/scripts/msx_menu.tcl "$INC"/home/msx/.openMSX/share/scripts/
cp "$PROJ"/assets/extensions/*.xml "$INC"/home/msx/.openMSX/share/extensions/
cp "$PROJ"/assets/licenses/* "$INC"/home/msx/.openMSX/share/licenses/
# openMSX 22: estado inicial de Dear ImGui. Sin esto el primer arranque abre
# la ventana "Quick Setup Editor" y la barra de menu superior se queda fija.
# Con showQuickSetupEditor=0 el area MSX tiene el foco y la barra se desvanece.
cp "$PROJ"/assets/openmsx/imgui.ini "$INC"/home/msx/.openMSX/share/imgui.ini
# Esqueleto completo de MSXMEDIA en el root live (mismo arbol que la imagen
# USB y que la carpeta local del sistema instalado).
MSXMEDIA_DIR="$INC"/home/msx/msx-media
rm -rf "$MSXMEDIA_DIR"
mkdir -p "$MSXMEDIA_DIR"/ROM "$MSXMEDIA_DIR"/CAS "$MSXMEDIA_DIR"/DSK \
         "$MSXMEDIA_DIR"/UTILES "$MSXMEDIA_DIR"/LOCALDISK \
         "$MSXMEDIA_DIR"/SYSBIOS/machines \
         "$MSXMEDIA_DIR"/SYSBIOS/extensions \
         "$MSXMEDIA_DIR"/SYSBIOS/systemroms
cp "$PROJ"/assets/msxmedia/README.TXT "$PROJ"/assets/msxmedia/LEEME.TXT "$MSXMEDIA_DIR"/
cp "$PROJ"/assets/sysbios/README.txt "$MSXMEDIA_DIR"/SYSBIOS/README.TXT
cp "$PROJ"/assets/sysbios/machines/*.xml "$MSXMEDIA_DIR"/SYSBIOS/machines/
cp "$PROJ"/assets/sysbios/systemroms/* "$MSXMEDIA_DIR"/SYSBIOS/systemroms/
cp "$PROJ"/assets/licenses/RainBIOS-LICENSES.txt "$MSXMEDIA_DIR"/SYSBIOS/
if [ "$SKIP_LB" != "1" ]; then
    chown -R 1000:1000 "$INC"/home/msx
fi

# Dispositivos USB: montaje automatico (MSXMEDIA y memorias como carpetas)
cp "$PROJ"/assets/udev/99-usb-automount.rules "$INC"/etc/udev/rules.d/

# Instalador: configuracion y branding de Calamares (secuencia simplificada)
cp -a "$PROJ"/assets/calamares "$INC"/etc/calamares

mkdir -p "$PROJ"/config/bootloaders/syslinux_common
cp "$PROJ"/assets/bootloaders/live.cfg.in "$PROJ"/config/bootloaders/syslinux_common/live.cfg.in
# Entrada "Install MSXCore Modern (Calamares)" en el menu GRUB (UEFI)
mkdir -p "$PROJ"/config/bootloaders/grub-pc
cp "$PROJ"/assets/bootloaders/grub.cfg "$PROJ"/config/bootloaders/grub-pc/grub.cfg

# openMSX 22.0: paquete binario oficial de Linux x86_64 (zip vendorizado). El
# hook 0051 lo extrae en /opt/openmsx22 y crea /usr/bin/openmsx.
mkdir -p "$PROJ"/config/includes.chroot/opt/openmsx22 "$PROJ"/vendor/openmsx22
if [ ! -f "$PROJ"/vendor/openmsx22/openmsx-22.0-linux-x86_64-bin.zip ]; then
    echo "ERROR: falta vendor/openmsx22/openmsx-22.0-linux-x86_64-bin.zip" >&2
    echo "Descargalo de https://github.com/openMSX/openMSX/releases/download/RELEASE_22_0/openmsx-22.0-linux-x86_64-bin.zip" >&2
    exit 1
fi
cp "$PROJ"/vendor/openmsx22/openmsx-22.0-linux-x86_64-bin.zip "$INC"/opt/openmsx22/

echo "[5/6] Hooks de configuracion en el chroot..."

# ---------------------------------------------------------------- openMSX 22
cat > "$PROJ"/config/hooks/normal/0051-openmsx22.hook.chroot <<'EOF'
#!/bin/bash
set -euo pipefail
export DEBIAN_FRONTEND=noninteractive

# openMSX 22.0 del paquete binario oficial -> /opt/openmsx22 (bin/ y share/)
ZIP=/opt/openmsx22/openmsx-22.0-linux-x86_64-bin.zip
[ -f "$ZIP" ] || { echo "ERROR: falta $ZIP" >&2; exit 1; }
rm -rf /tmp/openmsx-22.0-linux-x86_64-bin
cd /tmp
unzip -q "$ZIP"
rm -f "$ZIP"
rm -rf /tmp/openmsx-22.0-linux-x86_64-bin/doc
# Rebuild sobre un chroot persistente: limpiar la extraccion anterior para
# que mv no anide bin/ y share/ dentro de si mismos.
rm -rf /opt/openmsx22/bin /opt/openmsx22/share
mv /tmp/openmsx-22.0-linux-x86_64-bin/* /opt/openmsx22/
rmdir /tmp/openmsx-22.0-linux-x86_64-bin

[ -x /opt/openmsx22/bin/openmsx ] || { echo "ERROR: no se extrajo bin/openmsx" >&2; exit 1; }
[ -d /opt/openmsx22/share/machines ] || { echo "ERROR: no se extrajo share/" >&2; exit 1; }
chmod 755 /opt/openmsx22/bin/openmsx

# Wrapper: el binario oficial busca share junto al ejecutable; se le indica
# explicitamente con OPENMSX_SYSTEM_DATA.
cat > /usr/bin/openmsx <<'WRAP'
#!/bin/sh
export OPENMSX_SYSTEM_DATA=/opt/openmsx22/share
exec /opt/openmsx22/bin/openmsx "$@"
WRAP
chmod 755 /usr/bin/openmsx

# Librerias compartidas del binario oficial (GL, SDL, ALSA, libstdc++...)
if ldd /opt/openmsx22/bin/openmsx | grep -q 'not found'; then
    echo "ERROR: faltan librerias para openMSX 22:" >&2
    ldd /opt/openmsx22/bin/openmsx | grep 'not found' >&2
    exit 1
fi

# Comprobacion de version (sin crear cache en /root)
mkdir -p /tmp/omsx-home
V=$(HOME=/tmp/omsx-home /usr/bin/openmsx --version 2>/dev/null | head -n 1 || true)
rm -rf /tmp/omsx-home
echo "openMSX: $V"
case "$V" in
    *22.*) ;;
    *) echo "AVISO: no se pudo confirmar la version 22 con --version ('$V')" >&2 ;;
esac
EOF

# lsusb (usbutils): el espejo local no puede descargarlo, se instala desde el
# .deb vendorizado con un hook propio (ya con libusb-1.0-0 en el chroot).
mkdir -p "$INC"/opt/lsusb
cp "$PROJ"/vendor/usbutils/usbutils_*.deb "$INC"/opt/lsusb/
cat > "$PROJ"/config/hooks/normal/0052-usbutils.hook.chroot <<'EOF'
#!/bin/bash
set -euo pipefail
export DEBIAN_FRONTEND=noninteractive

cd /opt/lsusb
dpkg -i ./usbutils_*.deb

command -v lsusb >/dev/null || { echo "ERROR: lsusb no quedo instalado" >&2; exit 1; }

# El .deb no se queda en la imagen final
cd /
rm -rf /opt/lsusb
EOF

# ------------------------------------------------------------ ajustes finales
cat > "$PROJ"/config/hooks/normal/0100-msx.hook.chroot <<'EOF'
#!/bin/bash
set -euo pipefail
export DEBIAN_FRONTEND=noninteractive

# Usuario del escritorio y de los servicios (uid 1000)
if ! getent group msx >/dev/null; then
    groupadd msx
fi
if ! id -u msx >/dev/null 2>&1; then
    useradd -m -g msx -s /bin/bash msx
fi
# Grupos que usan Calamares (users.conf), openMSX y el escritorio
for g in autologin cdrom floppy sudo audio dip video plugdev netdev lpadmin scanner bluetooth input render users; do
    groupadd -f "$g"
done
for g in audio video input plugdev netdev cdrom dialout sudo users autologin; do
    usermod -aG "$g" msx || true
done
mkdir -p /etc/sudoers.d
echo 'msx ALL=(ALL) NOPASSWD:ALL' > /etc/sudoers.d/msx
chmod 440 /etc/sudoers.d/msx

# Zona horaria, locale y teclado de consola
ln -sf /usr/share/zoneinfo/America/Caracas /etc/localtime
locale-gen || true
setupcon || true

# Servicios: escritorio grafico por LightDM (autologin msx) y consola de
# mantenimiento en tty2
systemctl disable getty@tty1.service 2>/dev/null || true
rm -f /etc/systemd/system/getty.target.wants/getty@tty1.service
systemctl enable lightdm.service || true
systemctl set-default graphical.target || true
systemctl enable getty@tty2.service || true
systemctl enable NetworkManager.service || true
systemctl enable msxweb.service || true
systemctl enable msx-media-cleanup.service || true
systemctl enable smbd.service nmbd.service || true
systemctl enable avahi-daemon.service || true
systemctl disable bluetooth.service 2>/dev/null || true
systemctl disable apt-daily.timer apt-daily-upgrade.timer 2>/dev/null || true
systemctl mask sleep.target suspend.target hibernate.target hybrid-sleep.target 2>/dev/null || true

# Cartuchos que no funcionan: no deben quedar restos de builds anteriores
rm -f /home/msx/.openMSX/share/systemroms/FMPAC.ROM \
      /home/msx/.openMSX/share/systemroms/MSXDOS2.ROM \
      /home/msx/msx-media/FMPAC.ROM /home/msx/msx-media/MSXDOS2.ROM
# ROMs propietarias del proyecto antiguo: no deben quedar restos en el chroot
rm -f /home/msx/.openMSX/share/systemroms/MSX.ROM \
      /home/msx/.openMSX/share/systemroms/MSX2.ROM \
      /home/msx/.openMSX/share/systemroms/MSX2EXT.ROM \
      /home/msx/.openMSX/share/systemroms/MSX2P.ROM \
      /home/msx/.openMSX/share/systemroms/MSX2PEXT.ROM \
      /home/msx/.openMSX/share/systemroms/DISK.ROM \
      /home/msx/.openMSX/share/systemroms/KANJI.ROM

# El montaje de MSXMEDIA lo gestiona udev, no fstab
sed -i '/MSXMEDIA/d' /etc/fstab 2>/dev/null || true

# Network Connections: el tema nuovoXT2 de LXDE no tiene el icono
# preferences-system-network; se usa el icono de red de network-manager-gnome
# (hicolor/scalable/apps/nm-device-wired.svg) para que el boton del panel y el
# menu muestren un icono real.
if [ -f /usr/share/applications/nm-connection-editor.desktop ]; then
    sed -i 's/^Icon=preferences-system-network$/Icon=nm-device-wired/' \
        /usr/share/applications/nm-connection-editor.desktop
fi

# Asociaciones MIME (ROM/CAS/DSK) y lanzadores del escritorio
update-mime-database /usr/share/mime
update-desktop-database /usr/share/applications || true
gtk-update-icon-cache -f -t /usr/share/icons/hicolor >/dev/null 2>&1 || true
fc-cache -f >/dev/null 2>&1 || true

# Propiedad y permisos del home
mkdir -p /home/msx/msx-media
chown -R msx:msx /home/msx
chmod 755 /home/msx
chmod 755 /usr/local/bin/msx-open /usr/local/bin/msx-sysbios \
          /usr/local/bin/msx-open-media /usr/local/bin/msx-session-init \
          /usr/local/bin/msx-session-autostart \
          /usr/local/bin/msx-mirror-displays /usr/local/bin/start-openmsx.sh \
          /usr/local/bin/msxcore-postinstall.sh /usr/local/bin/msxcore-installer \
          /usr/local/bin/msx-volume-100.sh \
          /usr/local/bin/msx-usb-mount /usr/local/bin/msx-usb-umount \
          /usr/local/bin/msx-usb-clean /usr/local/bin/msx-media-cleanup \
          /usr/local/bin/msx-media-mount /usr/local/bin/msx-local-mount
# Restos de builds incrementales: el lanzador del instalador se renombro a
# Install MSXCore.desktop (en ingles).
rm -f "/home/msx/Desktop/Instalar MSXCore.desktop" \
      "/etc/skel/Desktop/Instalar MSXCore.desktop" 2>/dev/null || true
# Sin cache ni perfil de Firefox heredados de compilaciones/pruebas
rm -rf /home/msx/.cache /home/msx/.config/mozilla /home/msx/.mozilla 2>/dev/null || true
chmod 755 /home/msx/Desktop/*.desktop /etc/skel/Desktop/*.desktop 2>/dev/null || true

# Cursores MSXCore como tema por defecto de Xcursor (GTK, Qt, LXDE)
# default.theme contiene "Inherits=MSXCore": asi el tema "default" de
# libXcursor resuelve al cursor de espera MSXCore y no a Adwaita/DMZ-White.
if [ -f /usr/share/icons/MSXCore/default.theme ] && command -v update-alternatives >/dev/null 2>&1; then
    update-alternatives --install /usr/share/icons/default/index.theme x-cursor-theme \
        /usr/share/icons/MSXCore/default.theme 100 >/dev/null 2>&1 || true
    update-alternatives --set x-cursor-theme /usr/share/icons/MSXCore/default.theme >/dev/null 2>&1 || true
fi

# Contrasena fija de la cuenta msx (Debian 13 exige una contrasena robusta)
echo 'msx:msxcore' | chpasswd

# Samba: la comparticion es publica en la red local (guest) con force user msx
mkdir -p /var/lib/samba/usershares /var/log/samba

# La imagen final usa los mirrors reales; el proxy local es solo para el build
cat > /etc/apt/sources.list <<'EOS'
deb http://deb.debian.org/debian trixie main contrib non-free-firmware non-free
deb http://deb.debian.org/debian trixie-updates main contrib non-free-firmware non-free
deb http://security.debian.org/debian-security trixie-security main contrib non-free-firmware non-free
EOS
rm -f /etc/apt/apt.conf.d/*proxy* /etc/apt/apt.conf.d/*Proxy* 2>/dev/null || true

# console-setup crea su mapa de teclado cacheado al instalarse, antes de que
# live-build copie /etc/default/keyboard (us/intl). Se borra el cache para que
# console-setup.service lo regenere al arrancar con la configuracion correcta.
rm -f /etc/console-setup/cached_*
EOF

# El hook de live-build 1020-create-locales-files se ejecuta despues de
# 0100-msx y escribe LANG=C.UTF-8 en /etc/default/locale. Este hook posterior
# restaura el idioma por defecto en ingles (el espanol sigue en locale.gen).
cat > "$PROJ"/config/hooks/normal/1030-msx-locale.hook.chroot <<'EOF'
#!/bin/sh
set -e
cat > /etc/default/locale <<'EOL'
LANG=en_US.UTF-8
LANGUAGE=en_US:en
EOL
cat > /etc/locale.conf <<'EOL'
LANG=en_US.UTF-8
EOL
EOF

chmod +x "$PROJ"/config/hooks/normal/0051-openmsx22.hook.chroot \
         "$PROJ"/config/hooks/normal/0052-usbutils.hook.chroot \
         "$PROJ"/config/hooks/normal/0100-msx.hook.chroot \
         "$PROJ"/config/hooks/normal/1030-msx-locale.hook.chroot
rm -f "$PROJ"/config/hooks/normal/0100-msx.hook.chroot.bak 2>/dev/null || true

# Workaround de live-build 20250505: su chroot_hooks solo ejecuta los hooks si
# hay al menos un *.chroot en config/hooks/normal Y otro en config/hooks/live.
# Los hooks reales viven en normal/; este hook vacio en live/ garantiza que la
# condicion se cumpla y se ejecuten todos.
cat > "$PROJ"/config/hooks/live/0000-msxcore-hooks.hook.chroot <<'EOF'
#!/bin/sh
# No-op: habilita la ejecucion de los hooks de config/hooks/normal en
# live-build 20250505 (su condicion exige ficheros en ambos directorios).
exit 0
EOF
chmod +x "$PROJ"/config/hooks/live/0000-msxcore-hooks.hook.chroot

# README.md (ingles) y README.es.md (espanol) son ficheros del repositorio:
# no se regeneran aqui para no perder los cambios de documentacion.

echo "[6/6] Configurando live-build..."
cd "$PROJ"
if [ "$SKIP_LB" != "1" ]; then
# Config nueva y limpia para el live-build de Debian
rm -rf "$PROJ"/config/binary "$PROJ"/config/bootstrap "$PROJ"/config/chroot \
       "$PROJ"/config/common "$PROJ"/config/source "$PROJ"/config/archives

# Etiquetas de GRUB: "MSXCore Modern" en lugar de "Live system"
GRUBSCRIPT=/usr/lib/live/build/binary_grub_cfg
if [ -f "$GRUBSCRIPT" ]; then
    sed -i 's/Grub_live_menu_entry "Live system (${_FLAVOUR})"/Grub_live_menu_entry "MSXCore Modern"/' "$GRUBSCRIPT"
    sed -i 's/Grub_live_menu_entry "Live system (${_FLAVOUR} fail-safe mode)"/Grub_live_menu_entry "MSXCore Modern (safe mode)"/' "$GRUBSCRIPT"
fi

# (el instalador de Debian esta desactivado en esta imagen)
lb config \
  --mode debian \
  --distribution trixie \
  --architectures amd64 \
  --binary-images iso-hybrid \
  --bootloaders "syslinux grub-efi" \
  --archive-areas "main contrib non-free-firmware non-free" \
  --mirror-bootstrap "$DEBIAN_MIRROR" \
  --parent-mirror-bootstrap "$DEBIAN_MIRROR" \
  --parent-mirror-chroot "http://deb.debian.org/debian" \
  --parent-mirror-chroot-security "http://security.debian.org/debian-security" \
  --mirror-chroot "http://deb.debian.org/debian" \
  --mirror-chroot-security "http://security.debian.org/debian-security" \
  --mirror-binary "http://deb.debian.org/debian" \
  --mirror-binary-security "http://security.debian.org/debian-security" \
  --bootappend-live "boot=live components quiet loglevel=3 noeject noautologin console=ttyS0,115200" \
  --debian-installer none \
  --memtest none \
  --uefi-secure-boot disable \
  --firmware-chroot false \
  --iso-application "MSXCore Modern" \
  --iso-preparer "MSXCore Modern build" \
  --iso-publisher "MSXCore Modern" \
  --iso-volume "MSXCORE" \
  --linux-flavours amd64 \
  --apt-indices false \
  --apt-recommends false \
  --apt-source-archives false \
  --cache true \
  --cache-indices false \
  --cache-packages true \
  --initsystem systemd
fi

echo "OK: proyecto preparado en $PROJ"
