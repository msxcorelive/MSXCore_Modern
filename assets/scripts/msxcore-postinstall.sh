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
USER_HOME="/home/$USER_NAME"
USER_GROUP=$(id -gn "$USER_NAME")
echo "MSXCore postinstall: installed system user = $USER_NAME ($USER_GROUP)"

# El usuario creado administra el sistema; la cuenta msx de la imagen live
# deja de tener privilegios y acceso.
groupadd -f autologin || true
for g in autologin cdrom floppy sudo audio dip video plugdev netdev lpadmin scanner bluetooth input render users; do
    getent group "$g" >/dev/null 2>&1 && usermod -aG "$g" "$USER_NAME" || true
done
rm -f /etc/sudoers.d/msx
if id msx >/dev/null 2>&1; then
    msx_primary=$(id -gn msx 2>/dev/null || echo msx)
    for g in $(id -nG msx 2>/dev/null | tr ' ' '\n'); do
        [ -n "$g" ] || continue
        [ "$g" = "$msx_primary" ] && continue
        gpasswd -d msx "$g" >/dev/null 2>&1 || true
    done
    # Quitar tambien de cualquier grupo adicional que no aparezca en id -nG
    for g in sudo adm autologin cdrom floppy dialout audio dip video plugdev netdev lpadmin scanner bluetooth input render users; do
        getent group "$g" >/dev/null 2>&1 && gpasswd -d msx "$g" >/dev/null 2>&1 || true
    done
fi
passwd -l msx >/dev/null 2>&1 || true
usermod -L -s /usr/sbin/nologin msx >/dev/null 2>&1 || true

# Grupo y autologin de LightDM en la sesion LXDE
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
for home in /home/msx "$USER_HOME" /etc/skel; do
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

# MSXMEDIA, LOCALDISK y los datos de openMSX pasan a ser carpetas propias del
# usuario instalado (contenido real, no enlaces a /home/msx).
if [ -L "$USER_HOME/msx-media" ]; then
    rm -f "$USER_HOME/msx-media"
fi
mkdir -p "$USER_HOME/msx-media"
if [ -d /home/msx/msx-media ]; then
    # Copiar el contenido real de la particion/carpeta MSXMEDIA en live. Se
    # omite LOCALDISK y cualquier subcarpeta que sea un punto de montaje
    # (memorias USB o discos locales): esos se montan de nuevo en el sistema
    # instalado y no deben duplicarse dentro de la carpeta local.
    for src in /home/msx/msx-media/* /home/msx/msx-media/.[!.]* /home/msx/msx-media/..?*; do
        [ -e "$src" ] || [ -L "$src" ] || continue
        base="${src##*/}"
        [ "$base" = "LOCALDISK" ] && continue
        if mountpoint -q "$src" 2>/dev/null; then
            continue
        fi
        cp -a "$src" "$USER_HOME/msx-media/" 2>/dev/null || true
    done
fi
# Garantizar el esqueleto completo aunque la plantilla live no traiga alguna
# carpeta (MSXMEDIA debe funcionar igual en live y en instalado).
mkdir -p "$USER_HOME/msx-media/ROM" \
         "$USER_HOME/msx-media/CAS" \
         "$USER_HOME/msx-media/DSK" \
         "$USER_HOME/msx-media/UTILES" \
         "$USER_HOME/msx-media/SYSBIOS/machines" \
         "$USER_HOME/msx-media/SYSBIOS/extensions" \
         "$USER_HOME/msx-media/SYSBIOS/systemroms" \
         "$USER_HOME/msx-media/LOCALDISK"

if [ -L "$USER_HOME/.openMSX" ]; then
    rm -f "$USER_HOME/.openMSX"
fi
mkdir -p "$USER_HOME/.openMSX"
if [ -d /home/msx/.openMSX ]; then
    cp -a /home/msx/.openMSX/. "$USER_HOME/.openMSX/" 2>/dev/null || true
fi

chown -R "$USER_NAME:$USER_GROUP" "$USER_HOME/msx-media" "$USER_HOME/.openMSX"
chmod 755 "$USER_HOME/msx-media" "$USER_HOME/msx-media/LOCALDISK" 2>/dev/null || true

# El usuario instalado pasa a ser el usuario activo de MSXCore (media,
# montajes udev, Samba y gestor web).
mkdir -p /etc/msxcore
printf '%s\n' "$USER_HOME/msx-media" > /etc/msxcore/media-dir
printf '%s\n' "$USER_NAME" > /etc/msxcore/user
: > /etc/msxcore/installed
chmod 644 /etc/msxcore/media-dir /etc/msxcore/user /etc/msxcore/installed

# Samba: la comparticion expone la carpeta MSXMEDIA del usuario instalado y
# exige autenticacion con ese usuario (la contrasena de Samba la crea el
# modulo de Calamares msxcore-network con la misma clave del instalador).
cat > /etc/samba/smb.conf <<EOF
# MSXCore Modern: comparticion SMB de MSXMEDIA del usuario instalado.
[global]
   workgroup = WORKGROUP
   netbios name = MSXCORE
   server string = MSXCore Modern (MSXMEDIA)
   security = user
   map to guest = never
   passdb backend = tdbsam
   dns proxy = no
   log file = /var/log/samba/log.%m
   max log size = 1000
   server role = standalone server
   pam password change = yes
   usershare allow guests = no
   multicast dns register = yes

[MSXMEDIA]
   comment = MSXMEDIA (ROM, CAS, DSK, UTILES, SYSBIOS, LOCALDISK)
   path = $USER_HOME/msx-media
   browseable = yes
   read only = no
   guest ok = no
   valid users = $USER_NAME
   force user = $USER_NAME
   force group = $USER_GROUP
   create mask = 0664
   directory mask = 0775
EOF

# Gestor web: se ejecuta como el usuario instalado, sirve su carpeta y valida
# la contrasena de sistema con PAM (misma cuenta que el escritorio).
cat > /etc/pam.d/msxweb <<'PAMEOF'
auth required pam_unix.so
account required pam_unix.so
session required pam_permit.so
PAMEOF
cat > /etc/systemd/system/msxweb.service <<EOF
[Unit]
Description=MSXCore Modern: gestor web de MSXMEDIA
After=network-online.target local-fs.target
Wants=network-online.target

[Service]
Type=simple
User=$USER_NAME
Group=$USER_GROUP
Environment=HOME=$USER_HOME
Environment=MSXWEB_ROOT=$USER_HOME/msx-media
Environment=MSXWEB_HOST=0.0.0.0
Environment=MSXWEB_PORT=80
Environment=MSXWEB_USER=$USER_NAME
Environment=MSXWEB_PAM=1
Environment=MSXWEB_PAM_SERVICE=msxweb
AmbientCapabilities=CAP_NET_BIND_SERVICE
CapabilityBoundingSet=CAP_NET_BIND_SERVICE
ProtectSystem=full
ProtectHome=read-only
ReadWritePaths=$USER_HOME/msx-media
PrivateTmp=yes
Restart=always
RestartSec=3
ExecStart=/usr/bin/python3 /usr/local/bin/msxweb.py

[Install]
WantedBy=multi-user.target
EOF

# Marcadores del explorador (PCManFM/GTK) apuntan a la carpeta del usuario.
for bm in "$USER_HOME/.gtk-bookmarks" "$USER_HOME/.config/gtk-3.0/bookmarks" \
          /etc/skel/.gtk-bookmarks /etc/skel/.config/gtk-3.0/bookmarks; do
    if [ -f "$bm" ]; then
        sed -i "s#file:///home/msx/msx-media#file://$USER_HOME/msx-media#g" "$bm" 2>/dev/null || true
    fi
done

# El home del usuario instalado queda a su nombre; /home/msx ya no es
# accesible para la cuenta nueva.
chmod 700 /home/msx 2>/dev/null || true
chown -R "$USER_NAME:$USER_GROUP" "$USER_HOME"

# El instalador no hace falta en el sistema instalado (Calamares ya se quito
# con el modulo packages). Se limpian sus lanzadores del escritorio y del panel.
rm -f /usr/share/applications/msxcore-install.desktop
rm -rf /etc/calamares /usr/share/calamares 2>/dev/null || true
for home in /home/msx "$USER_HOME" /etc/skel; do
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
