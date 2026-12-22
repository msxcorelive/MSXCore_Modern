#!/bin/bash
# MSXCore Modern: abre el explorador de archivos (PCManFM) en la carpeta
# MSXMEDIA del usuario actual. Es el acceso directo/boton MSXMEDIA; no lanza
# openMSX (para eso esta el lanzador openMSX 22 o el autostart de la sesion).
set -u
PATH="$PATH:/usr/sbin:/sbin:/usr/local/sbin"

MEDIA=$(head -n 1 /etc/msxcore/media-dir 2>/dev/null || true)
if [ -z "$MEDIA" ]; then
    if [ -d "$HOME/msx-media" ]; then
        MEDIA="$HOME/msx-media"
    else
        MEDIA="/home/msx/msx-media"
    fi
fi

if [ ! -e /etc/msxcore/installed ]; then
    n=0
    while [ "$n" -lt 40 ]; do
        mountpoint -q "$MEDIA" 2>/dev/null && break
        if ! blkid -o device -t LABEL=MSXMEDIA 2>/dev/null | grep -q .; then
            break   # live ISO sin particion de datos MSXMEDIA
        fi
        sleep 0.25
        n=$((n + 1))
    done
fi
[ -d "$MEDIA" ] || mkdir -p "$MEDIA" 2>/dev/null || true

# Solo la ventana de PCManFM en la carpeta de medios del usuario.
if command -v pcmanfm >/dev/null 2>&1; then
    pcmanfm "$MEDIA" >/dev/null 2>&1 &
fi
exit 0
