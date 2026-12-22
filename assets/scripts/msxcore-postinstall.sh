#!/bin/sh
# MSXCore Modern: ajustes finales en el sistema instalado por Calamares.
# Lo ejecuta el modulo shellprocess dentro del chroot destino como root.
set -eu

export DEBIAN_FRONTEND=noninteractive

# Usuario creado por el instalador (UID normal; el 1000 esta reservado para la
# cuenta msx de la imagen live). Si el usuario eligio "msx", Calamares lo
# rechaza con forbidden_names en users.conf y nunca llega hasta aqui.
USER_NAME=$(awk -F: '$1 != "msx" && $3 >= 1000 && $3 < 60000 { u=$1 } END { print u }' /etc/passwd)
if [ -z "$USER_NAME" ]; then
    echo "ERROR: user created by the installer not found" >&2
    exit 1
fi
echo "MSXCore postinstall: installed system user = $USER_NAME"

# Grupo y autologin de LightDM en la sesion LXDE
groupadd -f autologin || true
usermod -aG autologin "$USER_NAME"
mkdir -p /etc/lightdm/lightdm.conf.d
cat > /etc/lightdm/lightdm.conf.d/50-msxcore.conf <<EOF
[Seat:*]
autologin-user=$USER_NAME
autologin-user-timeout=0
autologin-session=LXDE
user-session=LXDE
greeter-session=lightdm-gtk-greeter
display-setup-script=/usr/local/bin/msx-mirror-displays
EOF

# El sistema instalado arranca en el escritorio grafico
systemctl enable lightdm.service >/dev/null 2>&1 || true
systemctl set-default graphical.target >/dev/null 2>&1 || true
systemctl enable NetworkManager.service >/dev/null 2>&1 || true
systemctl enable msxweb.service >/dev/null 2>&1 || true
systemctl enable msx-media-cleanup.service >/dev/null 2>&1 || true
systemctl enable smbd.service >/dev/null 2>&1 || true
systemctl enable nmbd.service >/dev/null 2>&1 || true
systemctl enable avahi-daemon.service >/dev/null 2>&1 || true
systemctl enable getty@tty2.service >/dev/null 2>&1 || true

# Escritorio, cursores y fondo: garantizar en el usuario instalado y en msx
# los mismos ajustes que en /etc/skel (por si el home venia de una version
# anterior o Calamares no copio algun fichero oculto).
for home in /home/msx "/home/$USER_NAME" /etc/skel; do
    [ -d "$home" ] || continue
    [ -f "$home/.gtkrc-2.0" ] || cp /etc/skel/.gtkrc-2.0 "$home/.gtkrc-2.0" 2>/dev/null || true
    [ -f "$home/.Xresources" ] || cp /etc/skel/.Xresources "$home/.Xresources" 2>/dev/null || true
    dc="$home/.config/lxsession/LXDE/desktop.conf"
    if [ ! -f "$dc" ] && [ -f /etc/skel/.config/lxsession/LXDE/desktop.conf ]; then
        mkdir -p "$(dirname "$dc")"
        cp /etc/skel/.config/lxsession/LXDE/desktop.conf "$dc"
    fi
    if [ -f "$dc" ]; then
        sed -i -e '/^sNet\/CursorThemeName=/d' \
               -e 's/^sGtk\/CursorThemeName=.*/sGtk\/CursorThemeName=MSXCore/' "$dc" 2>/dev/null || true
        if ! grep -q '^sGtk/CursorThemeName=' "$dc" 2>/dev/null; then
            sed -i '/^\[GTK\]/a sGtk/CursorThemeName=MSXCore' "$dc" 2>/dev/null || true
        fi
    fi
    cfg="$home/.config/pcmanfm/LXDE"
    if ! grep -qF 'wallpaper=/usr/share/backgrounds/msxcore-wallpaper.png' \
            "$cfg/desktop-items-0.conf" 2>/dev/null; then
        mkdir -p "$cfg"
        cp /etc/skel/.config/pcmanfm/LXDE/desktop-items-0.conf \
           "$cfg/desktop-items-0.conf" 2>/dev/null || true
    fi
    if ! grep -qF 'wallpaper=/usr/share/backgrounds/msxcore-wallpaper.png' \
            "$cfg/pcmanfm.conf" 2>/dev/null; then
        cp /etc/skel/.config/pcmanfm/LXDE/pcmanfm.conf \
           "$cfg/pcmanfm.conf" 2>/dev/null || true
    fi
done
chown -R msx:msx /home/msx/.config /home/msx/.gtkrc-2.0 \
    /home/msx/.Xresources 2>/dev/null || true

# El usuario elegido comparte MSXMEDIA y la configuracion de openMSX con la
# cuenta msx (la usan el montaje udev, Samba y el servidor web).
if [ "$USER_NAME" != "msx" ]; then
    # msx deja de tener contrasena y sudo; solo ejecuta los servicios
    passwd -l msx >/dev/null 2>&1 || true
    rm -f /etc/sudoers.d/msx
    chmod 0777 /home/msx /home/msx/msx-media 2>/dev/null || true
    chmod -R a+rwX /home/msx/.openMSX 2>/dev/null || true
    if [ ! -e "/home/$USER_NAME/msx-media" ] && [ ! -L "/home/$USER_NAME/msx-media" ]; then
        ln -s /home/msx/msx-media "/home/$USER_NAME/msx-media"
    fi
    if [ ! -e "/home/$USER_NAME/.openMSX" ]; then
        ln -s /home/msx/.openMSX "/home/$USER_NAME/.openMSX"
    fi
    chown -h "$USER_NAME:$USER_NAME" "/home/$USER_NAME/msx-media" "/home/$USER_NAME/.openMSX" 2>/dev/null || true
    chown -R "$USER_NAME:$USER_NAME" "/home/$USER_NAME"
fi

# El instalador no hace falta en el sistema instalado (Calamares ya se quito
# con el modulo packages). Se limpian sus lanzadores del escritorio y del panel.
rm -f /usr/share/applications/msxcore-install.desktop
rm -rf /etc/calamares /usr/share/calamares 2>/dev/null || true
for home in /home/msx "/home/$USER_NAME" /etc/skel; do
    rm -f "$home/Desktop/Install MSXCore.desktop" \
          "$home/Desktop/Instalar MSXCore.desktop" 2>/dev/null || true
    p="$home/.config/lxpanel/LXDE/panels/panel"
    [ -f "$p" ] || continue
    python3 - "$p" <<'PY' 2>/dev/null || true
import re, sys
path = sys.argv[1]
with open(path, encoding="utf-8") as f:
    text = f.read()
text = re.sub(r'\n[ \t]*Button\s*\{\s*\n[ \t]*id=msxcore-install\.desktop\s*\n[ \t]*\}', '', text)
with open(path, "w", encoding="utf-8") as f:
    f.write(text)
PY
done

# Caches de escritorio
update-mime-database /usr/share/mime >/dev/null 2>&1 || true
update-desktop-database /usr/share/applications >/dev/null 2>&1 || true

echo "MSXCore postinstall: done"
exit 0
