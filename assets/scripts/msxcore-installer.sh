#!/bin/bash
# MSXCore Modern: lanza Calamares como root desde la sesion del usuario msx.
# No usa pkexec/polkit (sin agente de autenticacion pkexec no arranca); la
# cuenta msx tiene sudo sin contrasena. La salida queda en ~/calamares.log.
set -u

LOG="${HOME:-/home/msx}/calamares.log"
CALAMARES=/usr/bin/calamares

log() {
    echo "$(date '+%F %T') $*" >> "$LOG" 2>&1
}

fail() {
    log "ERROR: $*"
    if command -v notify-send >/dev/null 2>&1; then
        notify-send -i dialog-error "Install MSXCore Modern" "$* (see $LOG)" || true
    fi
    echo "msxcore-installer: $*" >&2
    exit 1
}

[ -x "$CALAMARES" ] || fail "$CALAMARES not found"

SUDO=""
[ "$(id -u)" = "0" ] || SUDO="sudo -n"

# Antes de abrir el instalador se desmontan los discos locales que se hayan
# podido montar en MSXMEDIA/LOCALDISK durante la sesion live, para que
# Calamares pueda reparticionar sin dispositivos ocupados.
unmount_localdisks() {
    local media ldir m
    media=$(head -n 1 /etc/msxcore/media-dir 2>/dev/null || true)
    [ -n "$media" ] || media="/home/msx/msx-media"
    ldir="$media/LOCALDISK"
    [ -d "$ldir" ] || return 0
    $SUDO findmnt -rn -o TARGET 2>/dev/null | grep -F "$ldir/" | sort -r | \
    while IFS= read -r m; do
        [ -n "$m" ] || continue
        $SUDO umount "$m" >/dev/null 2>&1 || $SUDO umount -l "$m" >/dev/null 2>&1 || true
    done
}
unmount_localdisks

if [ "$(id -u)" = "0" ]; then
    exec "$CALAMARES"
fi

log "=== start (user=$(id -un) DISPLAY=${DISPLAY:-?} XAUTHORITY=${XAUTHORITY:-})"

[ -n "${DISPLAY:-}" ] || fail "no graphical session (DISPLAY is empty)"

# Cookie X de la sesion de msx (LightDM puede guardarlo en .Xauthority o en
# un fichero por display). Sin XAUTHORITY root no puede abrir la ventana.
if [ -z "${XAUTHORITY:-}" ]; then
    for f in "$HOME/.Xauthority" "/home/msx/.Xauthority" \
             "/run/lightdm/root/${DISPLAY#:}" \
             "/run/user/$(id -u)/xauth_${DISPLAY#:}"; do
        if [ -f "$f" ]; then
            XAUTHORITY="$f"
            break
        fi
    done
fi
XAUTHORITY="${XAUTHORITY:-$HOME/.Xauthority}"
log "using XAUTHORITY=$XAUTHORITY"

# sudo -n: msx has NOPASSWD in /etc/sudoers.d/msx
sudo -n env HOME=/home/msx DISPLAY="$DISPLAY" XAUTHORITY="$XAUTHORITY" \
    LANG="${LANG:-en_US.UTF-8}" LC_ALL="${LC_ALL:-}" \
    QT_QPA_PLATFORM=xcb "$CALAMARES" >> "$LOG" 2>&1
RC=$?
log "=== end code=$RC"
if [ "$RC" -ne 0 ]; then
    fail "Calamares exited with code $RC"
fi
exit 0
