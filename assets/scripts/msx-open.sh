#!/bin/bash
# MSXCore Modern: abre un fichero MSX con openMSX 22.
# Lo usan las asociaciones de PCManFM/LXDE y se puede invocar a mano:
#   msx-open /home/msx/msx-media/ROM/juego.rom
set -u

FILE="${1:-}"
if [ -z "$FILE" ] || [ ! -f "$FILE" ]; then
    MSG="MSX file not found: ${FILE:-<empty>}"
    command -v notify-send >/dev/null 2>&1 && notify-send -i dialog-error "MSXCore Modern" "$MSG" || true
    echo "$MSG" >&2
    exit 1
fi
case "$FILE" in
    /*) ;;
    *) FILE="$PWD/$FILE" ;;
esac

# Maquinas, extensiones y ROMs alternativas de MSXMEDIA/SYSBIOS
[ -x /usr/local/bin/msx-sysbios ] && /usr/local/bin/msx-sysbios || true

EXT="${FILE##*.}"
EXT="${EXT,,}"

MACHINE="MSX1_MSXCore"
ARGS=()
case "$EXT" in
    mx2)
        MACHINE="MSX2_MSXCore"
        ARGS=(-cart "$FILE")
        ;;
    mx1|rom|ri|gam|bin)
        ARGS=(-cart "$FILE")
        ;;
    cas|tsx)
        ARGS=(-cassetteplayer "$FILE")
        ;;
    dsk|dmk|fdi)
        # C-BIOS Disk 0.34 (libre) aporta controladora WD2793 sobre MSX1_MSXCore
        ARGS=(-ext C-BIOS_Disk -diska "$FILE")
        ;;
    hda|hdd|hd)
        ARGS=(-hda "$FILE")
        ;;
    *)
        # El resto de extensiones reconocidas por openMSX se autodetectan.
        ARGS=("$FILE")
        ;;
esac

# Al abrir desde el escritorio pasa a pantalla completa a los 5 s. El cambio
# retardado equivale a F11 y evita una capa negra si SDL aun no tiene ventana.
CMD='set fullscreen off; set pause_on_lost_focus off; set scanline 0; after realtime 5 {set fullscreen on}'

if command -v glxinfo >/dev/null 2>&1 && glxinfo -B >/dev/null 2>&1; then
    exec openmsx -machine "$MACHINE" "${ARGS[@]}" -command "$CMD"
else
    LIBGL_ALWAYS_SOFTWARE=1 exec openmsx -machine "$MACHINE" "${ARGS[@]}" -command "$CMD"
fi
