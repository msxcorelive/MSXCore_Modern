#!/bin/bash
# MSXCore Modern: abre el explorador de archivos (PCManFM) en MSXMEDIA.
# Se lanza desde el autostart de LXDE; espera un instante a que udev monte la
# particion MSXMEDIA para que la ventana no se quede con la carpeta vacia.
set -u

BASE="/home/msx/msx-media"
n=0
while [ "$n" -lt 12 ]; do
    if mountpoint -q "$BASE" 2>/dev/null || [ -n "$(ls -A "$BASE" 2>/dev/null)" ]; then
        break
    fi
    sleep 0.25
    n=$((n + 1))
done

# Si no hay particion MSXMEDIA montada pero existe la carpeta en /, se usa.
[ -d "$BASE" ] || mkdir -p "$BASE" 2>/dev/null || true

# Aviso en el puerto serie (util para las pruebas automaticas en QEMU)
if [ -w /dev/ttyS0 ]; then
    echo "MSXCORE_LXDE_READY" > /dev/ttyS0 2>/dev/null || true
fi

exec pcmanfm "$BASE"
