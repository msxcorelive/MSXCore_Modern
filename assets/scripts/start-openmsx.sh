#!/bin/bash
# Arranca openMSX 22 y pasa a pantalla completa automaticamente (menu F8).
LOG="$HOME/openmsx.log"
exec >>"$LOG" 2>&1

say() {
    echo "$*"
    if [ -w /dev/ttyS0 ]; then echo "OPENMSX: $*" > /dev/ttyS0; fi
}

# El sistema al 100% (los portatiles suenan muy bajo); openMSX sigue a 75%
/usr/local/bin/msx-volume-100.sh || true

# Maquinas, extensiones y ROMs extra de MSXMEDIA/SYSBIOS
/usr/local/bin/msx-sysbios || true

MENU="$HOME/.openMSX/share/scripts/msx_menu.tcl"
# Pantalla completa a los 5 s (equivale a F11 y evita una capa negra si SDL
# aun no tiene la ventana lista)
CMD="set fullscreen off; set pause_on_lost_focus off; set scanline 0; after realtime 5 {set fullscreen on}; source $MENU"

run_om() {
    if command -v glxinfo >/dev/null 2>&1 && glxinfo -B >/dev/null 2>&1; then
        openmsx "$@"
    else
        LIBGL_ALWAYS_SOFTWARE=1 openmsx "$@"
    fi
}

say "=== $(date '+%F %T') arrancando openMSX 22 (DISPLAY=${DISPLAY:-?}) ==="
run_om -machine MSX1_MSXCore -command "$CMD"
RC=$?
if [ "$RC" -ne 0 ]; then
    say "MSX1_MSXCore termino con codigo $RC; probando C-BIOS_MSX1"
    run_om -machine C-BIOS_MSX1 -command "$CMD"
    RC=$?
fi
say "openMSX termino con codigo $RC"
# Al salir de openMSX se reafirma el fondo de pantalla del escritorio.
/usr/local/bin/msx-session-init >/dev/null 2>&1 || true
exit $RC
