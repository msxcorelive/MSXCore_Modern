#!/bin/bash
# MSXCore Modern: abre el explorador de archivos (PCManFM) en MSXMEDIA y,
# justo despues, carga openMSX 22 a pantalla completa. Se lanza desde el
# autostart de LXDE y desde los accesos directos de la carpeta MSXMEDIA.
# Si se arranco desde la entrada "Instalar MSXCore Modern" del menu de
# arranque (parametro msxcore.installer=1), abre Calamares en su lugar.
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

# Entrada de instalacion del menu de arranque: Calamares a pantalla completa
if grep -qw 'msxcore\.installer=1' /proc/cmdline 2>/dev/null; then
    if [ -w /dev/ttyS0 ]; then
        echo "MSXCORE_INSTALLER_MODE" > /dev/ttyS0 2>/dev/null || true
    fi
    exec /usr/local/bin/msxcore-installer
fi

# 1) Abrir la carpeta MSXMEDIA (la ventana queda disponible en el escritorio)
pcmanfm "$BASE" >/dev/null 2>&1 &
sleep 1

# 2) Cargar openMSX 22 a pantalla completa si no hay ya una instancia
openmsx_running() {
    local p u
    u="$(id -u)"
    for p in /proc/[0-9]*; do
        [ "$(cat "$p/comm" 2>/dev/null)" = "openmsx" ] || continue
        [ "$(stat -c %u "$p" 2>/dev/null)" = "$u" ] && return 0
    done
    return 1
}
if ! openmsx_running; then
    setsid /home/msx/.local/bin/start-openmsx.sh >/dev/null 2>&1 &
fi
exit 0
