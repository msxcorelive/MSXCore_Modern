#!/bin/bash
# MSXCore Modern: tareas del autostart de la sesion LXDE.
#   - Avisa por el puerto serie de que LXDE esta listo (pruebas automaticas).
#   - Si se arranco desde la entrada "Install MSXCore Modern" del menu de
#     arranque (parametro msxcore.installer=1), abre Calamares.
#   - En arranque normal solo lanza openMSX 22 a pantalla completa; no abre
#     la carpeta MSXMEDIA (el acceso directo MSXMEDIA la abre por separado).
set -u
PATH="$PATH:/usr/sbin:/sbin:/usr/local/sbin"

MEDIA=$(head -n 1 /etc/msxcore/media-dir 2>/dev/null || true)
[ -n "$MEDIA" ] || MEDIA="/home/msx/msx-media"

if [ ! -e /etc/msxcore/installed ]; then
    # En live, si la imagen/medio trae una particion MSXMEDIA, esperar a que
    # udev la monte antes de abrir openMSX (para que el menu Media la vea).
    if mountpoint -q "$MEDIA" 2>/dev/null; then
        :
    elif blkid -o device -t LABEL=MSXMEDIA 2>/dev/null | grep -q .; then
        n=0
        while [ "$n" -lt 60 ]; do
            mountpoint -q "$MEDIA" 2>/dev/null && break
            sleep 0.25
            n=$((n + 1))
        done
    fi
fi
[ -d "$MEDIA" ] || mkdir -p "$MEDIA" 2>/dev/null || true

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

# Arranque normal: solo openMSX 22 a pantalla completa si no hay ya una
# instancia del usuario actual.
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
    setsid /usr/local/bin/start-openmsx.sh >/dev/null 2>&1 &
fi
exit 0
