#!/bin/bash
# MSXCore Modern: al iniciar la sesion LXDE duplica la pantalla en todos los
# monitores conectados (misma imagen y misma resolucion). Con un solo monitor
# no cambia nada. Despues se puede ajustar con lxrandr.
set -u

export PATH=/usr/sbin:/usr/bin:/sbin:/bin
command -v xrandr >/dev/null 2>&1 || exit 0

# No bloquear nunca el arranque de LightDM o de la sesion si X no responde
run_xrandr() {
    if command -v timeout >/dev/null 2>&1; then
        timeout 5 xrandr "$@"
    else
        xrandr "$@"
    fi
}

QUERY="$(run_xrandr --query 2>/dev/null)" || exit 0
[ -n "$QUERY" ] || exit 0

names=()
primaries=()
modes=()
while IFS=$'\t' read -r name primary mlist; do
    [ -n "$name" ] || continue
    names+=("$name")
    primaries+=("$primary")
    modes+=("$mlist")
done < <(printf '%s\n' "$QUERY" | awk '
    function flush() {
        if (out != "" && mode != "") printf "%s\t%s\t%s\n", out, prim, mode
        out = ""
        prim = 0
        mode = ""
    }
    function add_mode(m) {
        if (m != "" && index(" " mode " ", " " m " ") == 0)
            mode = (mode == "" ? m : mode " " m)
    }
    /^[^[:space:]]/ {
        if ($2 == "connected") {
            flush()
            out = $1
            for (i = 3; i <= NF; i++)
                if ($i == "primary") prim = 1
        } else {
            flush()
        }
        next
    }
    out != "" && /^[[:space:]]+[0-9]+x[0-9]+[[:space:]]/ {
        m = $1
        if (m !~ /^[0-9]+x[0-9]+$/) next
        add_mode(m)
    }
    END { flush() }
')

count=${#names[@]}
[ "$count" -ge 2 ] || exit 0

# Salida principal: la marcada como primary, si no la interna, si no la primera
primary=-1
for ((i = 0; i < count; i++)); do
    if [ "${primaries[$i]}" = "1" ]; then
        primary=$i
        break
    fi
done
if [ "$primary" -lt 0 ]; then
    for ((i = 0; i < count; i++)); do
        case "${names[$i]}" in
            eDP*|LVDS*|DSI*|lvds*) primary=$i; break ;;
        esac
    done
fi
[ "$primary" -ge 0 ] || primary=0
primary_name="${names[$primary]}"

# Mejor modo comun a todas las salidas (mayor area, sin escalar el escritorio)
best=""
best_area=0
for m in ${modes[$primary]}; do
    [[ "$m" =~ ^[0-9]+x[0-9]+$ ]] || continue
    common=1
    for ((i = 0; i < count; i++)); do
        if [[ " ${modes[$i]} " != *" $m "* ]]; then
            common=0
            break
        fi
    done
    [ "$common" -eq 1 ] || continue
    w="${m%x*}"
    h="${m#*x}"
    area=$((10#$w * 10#$h))
    if [ "$area" -gt "$best_area" ]; then
        best="$m"
        best_area=$area
    fi
done

if [ -n "$best" ]; then
    args=(--output "$primary_name" --mode "$best" --pos 0x0 --primary)
    for ((i = 0; i < count; i++)); do
        [ "$i" -eq "$primary" ] && continue
        args+=(--output "${names[$i]}" --mode "$best" --same-as "$primary_name")
    done
    if run_xrandr "${args[@]}" >/dev/null 2>&1; then
        exit 0
    fi
fi

# Sin modo comun: al menos alinea el resto con la salida principal
args=(--output "$primary_name" --auto --primary)
for ((i = 0; i < count; i++)); do
    [ "$i" -eq "$primary" ] && continue
    args+=(--output "${names[$i]}" --same-as "$primary_name")
done
run_xrandr "${args[@]}" >/dev/null 2>&1 || true
exit 0
