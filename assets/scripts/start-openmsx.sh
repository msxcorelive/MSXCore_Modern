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

MEDIA="${MSX_MEDIA_DIR:-}"
if [ -z "$MEDIA" ] && [ -r /etc/msxcore/media-dir ]; then
    IFS= read -r MEDIA < /etc/msxcore/media-dir || MEDIA=""
fi
[ -n "$MEDIA" ] || MEDIA="${HOME:-/home/msx}/msx-media"
MEDIA="${MEDIA%/}"
[ -n "$MEDIA" ] || MEDIA="/"
SHARE="${OPENMSX_USER_DATA:-${HOME:-/home/msx}/.openMSX/share}"
MARKER_FILE="$MEDIA/SYSBIOS/default-machine.txt"

# 1 si la carpeta dada esta en almacenamiento persistente (sistema instalado,
# particion MSXMEDIA/USB montada o overlay de live-boot con persistencia).
is_persistent_dir() {
    local dir="$1" tgt fstype src opts upper depth=0
    [ -e /etc/msxcore/installed ] && return 0
    [ -d "$dir" ] || return 1
    while [ "$depth" -lt 5 ]; do
        depth=$((depth + 1))
        tgt=$(findmnt -rn -o TARGET -T "$dir" 2>/dev/null | head -n 1) || return 1
        [ -n "$tgt" ] || return 1
        fstype=$(findmnt -rn -o FSTYPE -M "$tgt" 2>/dev/null | head -n 1)
        src=$(findmnt -rn -o SOURCE -M "$tgt" 2>/dev/null | head -n 1)
        opts=$(findmnt -rn -o OPTIONS -M "$tgt" 2>/dev/null | head -n 1)
        case "$fstype" in
            overlay|overlayfs)
                upper=$(printf '%s\n' "$opts" | tr ',' '\n' | \
                        sed -n 's/^upperdir=//p' | head -n 1)
                if [ -n "$upper" ] && [ -d "$upper" ]; then
                    dir="$upper"
                    continue
                fi
                case "$upper" in
                    /run/live/overlay*)
                        dir="/run/live/overlay"
                        continue
                        ;;
                esac
                if [ -d /run/live/overlay ] \
                   && mountpoint -q /run/live/overlay 2>/dev/null; then
                    dir="/run/live/overlay"
                    continue
                fi
                return 1
                ;;
            tmpfs|ramfs|rootfs|devtmpfs|squashfs|iso9660|proc|sysfs|devpts|mqueue|configfs|debugfs|tracefs|cgroup|cgroup2)
                return 1
                ;;
            *)
                case "$src" in
                    /dev/*|UUID=*|PARTUUID=*|LABEL=*) return 0 ;;
                esac
                return 1
                ;;
        esac
    done
    return 1
}

# Lee default-machine.txt: una linea util con el ID (se admiten comentarios #
# y lineas vacias, CR y espacios; .xml opcional). No evalua el contenido.
read_marker_file() {
    local file="$1" line id="" useful=0
    [ -f "$file" ] && [ -r "$file" ] || return 1
    while IFS= read -r line || [ -n "$line" ]; do
        line=${line%$'\r'}
        line="${line#"${line%%[![:space:]]*}"}"
        line="${line%"${line##*[![:space:]]}"}"
        [ -z "$line" ] && continue
        case "$line" in \#*) continue ;; esac
        [ "$useful" -eq 0 ] || return 1
        id="$line"
        useful=1
    done < "$file"
    [ "$useful" -eq 1 ] || return 1
    [ -n "$id" ] && [ "${#id}" -le 64 ] || return 1
    case "$id" in *.xml) id="${id%.xml}" ;; esac
    [ -n "$id" ] && [ "${#id}" -le 64 ] || return 1
    case "$id" in
        [A-Za-z0-9]*) ;;
        *) return 1 ;;
    esac
    case "$id" in
        *[!A-Za-z0-9_.-]*) return 1 ;;
    esac
    printf '%s\n' "$id"
    return 0
}

CHECK_DIR="$MEDIA/SYSBIOS"
[ -d "$CHECK_DIR" ] || CHECK_DIR="$MEDIA"
PERSISTENT=0
if is_persistent_dir "$CHECK_DIR"; then
    PERSISTENT=1
fi

DEFAULT_MACHINE="MSX1_MSXCore"
MARKER_SOURCE=""
for sysdir in "$MEDIA/SYSBIOS" "$MEDIA"/USB-MSXMEDIA*/SYSBIOS; do
    [ -d "$sysdir" ] || continue
    f="$sysdir/default-machine.txt"
    if [ -e "$f" ] || [ -L "$f" ]; then
        MARKER_SOURCE="$f"
        if id=$(read_marker_file "$f"); then
            if [ -f "$SHARE/machines/$id.xml" ] \
               || [ -f "$SHARE/machines/$id/hardwareconfig.xml" ]; then
                DEFAULT_MACHINE="$id"
                say "default-machine: $DEFAULT_MACHINE (desde $f)"
            else
                say "default-machine: maquina '$id' no disponible ($f); usando MSX1_MSXCore"
            fi
        else
            say "default-machine: contenido invalido en $f; usando MSX1_MSXCore"
        fi
        break
    fi
done
if [ -z "$MARKER_SOURCE" ]; then
    say "default-machine: no existe; usando MSX1_MSXCore"
fi
if [ "$PERSISTENT" -eq 1 ]; then
    say "persistencia: si (instalado, live-boot o MSXMEDIA montado)"
else
    say "persistencia: no (live volatil; el valor no sobrevivira al reinicio)"
fi

# El menu F8 lee estas variables para guardar la maquina predeterminada.
export MSX_DEFAULT_MACHINE="$DEFAULT_MACHINE"
export MSX_DEFAULT_MACHINE_FILE="$MARKER_FILE"
export MSX_DEFAULT_MACHINE_SOURCE="$MARKER_SOURCE"
export MSX_DEFAULT_MACHINE_PERSISTENT="$PERSISTENT"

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
say "Maquina por defecto: $DEFAULT_MACHINE"
run_om -machine "$DEFAULT_MACHINE" -command "$CMD"
RC=$?
if [ "$RC" -ne 0 ] && [ "$DEFAULT_MACHINE" != "MSX1_MSXCore" ]; then
    say "La maquina predeterminada $DEFAULT_MACHINE fallo (codigo $RC); usando MSX1_MSXCore"
    run_om -machine MSX1_MSXCore -command "$CMD"
    RC=$?
fi
if [ "$RC" -ne 0 ]; then
    say "MSX1_MSXCore termino con codigo $RC; probando C-BIOS_MSX1"
    run_om -machine C-BIOS_MSX1 -command "$CMD"
    RC=$?
fi
say "openMSX termino con codigo $RC"
# Al salir de openMSX se reafirma el fondo de pantalla del escritorio.
/usr/local/bin/msx-session-init >/dev/null 2>&1 || true
exit $RC
