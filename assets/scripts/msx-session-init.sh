#!/bin/bash
# MSXCore Modern: reafirma al iniciar la sesion LXDE (y al cerrar openMSX)
#   - el tema de cursores MSXCore para aplicaciones X11 clasicas (xrdb)
#   - la configuracion y la aplicacion real del fondo de pantalla.
# Si el escritorio PCManFM perdio el fondo (config borrada por un usuario
# nuevo, resolucion cambiada, etc.) lo vuelve a aplicar en caliente.
set -u

WALL="/usr/share/backgrounds/msxcore-wallpaper.png"
CFG="$HOME/.config/pcmanfm/LXDE"

# 1) Recursos X para cursores (los GTK usan gtkrc-2.0 / settings.ini / XSETTINGS)
if [ -f "$HOME/.Xresources" ] && command -v xrdb >/dev/null 2>&1; then
    xrdb -merge "$HOME/.Xresources" >/dev/null 2>&1 || true
fi

# 2) Asegurar la configuracion del escritorio del usuario actual
if [ -f "$WALL" ]; then
    mkdir -p "$CFG" 2>/dev/null || true
    if ! grep -qF 'wallpaper=/usr/share/backgrounds/msxcore-wallpaper.png' \
            "$CFG/desktop-items-0.conf" 2>/dev/null; then
        cat > "$CFG/desktop-items-0.conf" <<'EOF'
[*]
wallpaper_mode=stretch
wallpaper_common=1
wallpaper=/usr/share/backgrounds/msxcore-wallpaper.png
desktop_bg=#101820
desktop_fg=#ffffff
desktop_shadow=#000000
show_wm_menu=0
sort=mtime;ascending;
show_documents=0
show_trash=0
show_mounts=0
EOF
    fi
fi

# 3) Cuando el demonio PCManFM del escritorio este listo, forzar el fondo
# (tambien corrige configuraciones antiguas o cambios de resolucion).
if [ -f "$WALL" ] && command -v pcmanfm >/dev/null 2>&1; then
    (
        uid="$(id -u)"
        for _ in $(seq 1 80); do
            if pgrep -u "$uid" -f 'pcmanfm.*--desktop' >/dev/null 2>&1; then
                sleep 1
                # Reintentos por si PCManFM aun no ha terminado de crear el
                # escritorio o de fijar el mapa de fondo en la pantalla.
                for _ in 1 2 3; do
                    pcmanfm --set-wallpaper "$WALL" --wallpaper-mode=stretch \
                        >/dev/null 2>&1 || true
                    sleep 1
                done
                exit 0
            fi
            sleep 0.25
        done
    ) >/dev/null 2>&1 &
fi
exit 0
