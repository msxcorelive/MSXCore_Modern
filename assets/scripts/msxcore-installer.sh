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
        notify-send -i dialog-error "Instalar MSXCore Modern" "$* (ver $LOG)" || true
    fi
    echo "msxcore-installer: $*" >&2
    exit 1
}

[ -x "$CALAMARES" ] || fail "no se encontro $CALAMARES"

if [ "$(id -u)" = "0" ]; then
    exec "$CALAMARES"
fi

log "=== inicio (usuario=$(id -un) DISPLAY=${DISPLAY:-?} XAUTHORITY=${XAUTHORITY:-})"

[ -n "${DISPLAY:-}" ] || fail "no hay sesion grafica (DISPLAY vacio)"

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
log "usando XAUTHORITY=$XAUTHORITY"

# sudo -n: msx tiene NOPASSWD en /etc/sudoers.d/msx
sudo -n env HOME=/home/msx DISPLAY="$DISPLAY" XAUTHORITY="$XAUTHORITY" \
    LANG="${LANG:-es_ES.UTF-8}" LC_ALL="${LC_ALL:-}" \
    QT_QPA_PLATFORM=xcb "$CALAMARES" >> "$LOG" 2>&1
RC=$?
log "=== fin codigo=$RC"
if [ "$RC" -ne 0 ]; then
    fail "Calamares termino con codigo $RC"
fi
exit 0
