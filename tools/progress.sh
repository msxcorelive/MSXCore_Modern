#!/bin/bash
# Utilidades de barra de progreso para la compilacion/despliegue en local.
# Se cargan con: . tools/progress.sh
# Si la salida no es un terminal (CI, log redirigido) muestran lineas simples.

# Ancho de barra segun el ancho de la terminal (se acorta en terminales justas)
progress_bar_width() {
    local c="${COLUMNS:-0}"
    if [ "$c" -eq 0 ] 2>/dev/null && [ -t 1 ]; then
        c=$(tput cols 2>/dev/null || echo 80)
    fi
    [ "$c" -gt 0 ] 2>/dev/null || c=80
    if [ "$c" -lt 60 ]; then
        echo 14
    elif [ "$c" -lt 80 ]; then
        echo 18
    else
        echo 24
    fi
}

# Dibuja la barra en la linea actual, sin salto de linea.
# Uso: progress_draw <actual> <total> <texto> [ancho]
progress_draw() {
    local cur="$1" total="$2" label="${3:-}" width="${4:-$(progress_bar_width)}"
    local pct=0 filled=0 i bar=""
    if [ "$total" -gt 0 ]; then
        pct=$(( cur * 100 / total ))
    fi
    [ "$pct" -gt 100 ] && pct=100
    [ "$pct" -lt 0 ] && pct=0
    filled=$(( pct * width / 100 ))
    for (( i = 0; i < filled; i++ )); do bar+="#"; done
    for (( i = filled; i < width; i++ )); do bar+="-"; done
    printf '\r[%s] %3d%% %s\033[K' "$bar" "$pct" "$label"
}

progress_clear() {
    if [ -t 1 ]; then
        printf '\r\033[K'
    fi
    return 0
}

# Indicador indeterminado (spinner) para fases sin total conocido.
# Uso: progress_spinner <indice> <texto>
progress_spinner() {
    local frames='|/-\\'
    local idx=$(( ${1:-0} % 4 ))
    printf '\r[%s] %s\033[K' "${frames:$idx:1}" "${2:-}"
}

# Convierte "12.3 MB", "1,234 kB", "512 B" a bytes (base 1000, como apt)
progress_to_bytes() {
    local s="$1" num unit mult
    s="${s//,/}"
    s="${s// /}"
    num="${s%%[A-Za-z]*}"
    unit="${s#"$num"}"
    [ -n "$num" ] || { echo 0; return; }
    case "$unit" in
        B|b|"") mult=1 ;;
        kB|KB|k|K) mult=1000 ;;
        MB|M|m) mult=1000000 ;;
        GB|G|g) mult=1000000000 ;;
        TB|T|t) mult=1000000000000 ;;
        *) mult=1 ;;
    esac
    LC_ALL=C awk -v n="$num" -v m="$mult" 'BEGIN { printf "%d", n * m }'
}

# Formato legible de bytes
progress_human_bytes() {
    local b="${1:-0}"
    LC_ALL=C awk -v b="$b" 'BEGIN {
        if (b >= 1000000000) printf "%.1f GB", b / 1000000000;
        else if (b >= 1000000) printf "%.1f MB", b / 1000000;
        else if (b >= 1000) printf "%.1f kB", b / 1000;
        else printf "%d B", b;
    }'
}

# Filtro interno: lee la salida de "apt-get install" (o dpkg -i) y muestra
# barra de descarga (por bytes) e instalacion (unpack + setup).
# Uso: ... | _apt_render_progress <total_paquetes>
_apt_render_progress() {
    local total_pkgs="${1:-0}"
    local total_bytes=0 got_bytes=0 downloaded=0
    local unpacked=0 configured=0
    local phase="preparando" line tty=0 spinner_idx=0
    local last_milestone=-1
    [ -t 1 ] && tty=1

    _apt_draw() {
        if [ "$tty" = 1 ]; then
            if [ "$phase" = "descargando" ] && [ "$total_bytes" -gt 0 ]; then
                progress_draw "$got_bytes" "$total_bytes" \
                    "Descargando $(progress_human_bytes "$got_bytes") / $(progress_human_bytes "$total_bytes")"
            elif [ "$phase" = "instalando" ] && [ "$total_pkgs" -gt 0 ]; then
                local cur=$(( unpacked + configured ))
                local tot=$(( total_pkgs * 2 ))
                local sub="descomp."
                [ "$unpacked" -ge "$total_pkgs" ] && sub="config."
                progress_draw "$cur" "$tot" \
                    "Instalando $unpacked/$total_pkgs paq. ($sub)"
            else
                progress_spinner "$spinner_idx" "Preparando paquetes... (${downloaded} descargados)"
            fi
        else
            local cur=0 tot=1 have=0 pct ms
            if [ "$phase" = "descargando" ] && [ "$total_bytes" -gt 0 ]; then
                cur=$got_bytes; tot=$total_bytes; have=1
            elif [ "$phase" = "instalando" ] && [ "$total_pkgs" -gt 0 ]; then
                cur=$(( unpacked + configured )); tot=$(( total_pkgs * 2 )); have=1
            fi
            if [ "$have" = 1 ] && [ "$tot" -gt 0 ]; then
                pct=$(( cur * 100 / tot ))
                ms=$(( pct / 25 ))
                while [ "$last_milestone" -lt "$ms" ]; do
                    last_milestone=$(( last_milestone + 1 ))
                    case "$last_milestone" in
                        1) echo "  ... $phase 25%" ;;
                        2) echo "  ... $phase 50%" ;;
                        3) echo "  ... $phase 75%" ;;
                    esac
                done
            fi
        fi
    }

    while IFS= read -r line || [ -n "$line" ]; do
        line="${line%$'\r'}"
        case "$line" in
            "Need to get "*)
                local size_part="${line#Need to get }"
                size_part="${size_part%% of archives*}"
                total_bytes=$(progress_to_bytes "$size_part")
                got_bytes=0
                downloaded=0
                phase="descargando"
                last_milestone=-1
                _apt_draw
                ;;
            "Get:"*)
                local sz="${line##*\[}"
                if [ "$sz" != "$line" ]; then
                    sz="${sz%%\]*}"
                    got_bytes=$(( got_bytes + $(progress_to_bytes "$sz") ))
                fi
                downloaded=$(( downloaded + 1 ))
                phase="descargando"
                _apt_draw
                ;;
            "Fetched "*)
                [ "$total_bytes" -gt 0 ] && got_bytes=$total_bytes
                _apt_draw
                ;;
            "Unpacking "*)
                if [ "$phase" != "instalando" ]; then
                    phase="instalando"
                    last_milestone=-1
                fi
                unpacked=$(( unpacked + 1 ))
                spinner_idx=$unpacked
                _apt_draw
                ;;
            "Setting up "*)
                configured=$(( configured + 1 ))
                spinner_idx=$configured
                _apt_draw
                ;;
        esac
    done

    if [ "$tty" = 1 ]; then
        if [ "$phase" = "descargando" ] && [ "$total_bytes" -gt 0 ] && [ "$got_bytes" -ge "$total_bytes" ] && [ "$unpacked" -eq 0 ]; then
            progress_draw "$total_bytes" "$total_bytes" "Descarga completada"
        elif [ "$total_pkgs" -gt 0 ] && [ "$unpacked" -gt 0 ]; then
            progress_draw $(( total_pkgs * 2 )) $(( total_pkgs * 2 )) "Paquetes instalados"
        fi
        printf '\n'
    fi
    return 0
}

# apt-get update con indicador de listas/indices descargados.
apt_progress_update() {
    local out rc=0 restore_e=0
    case $- in *e*) restore_e=1 ;; esac
    out=$(mktemp)
    set +e
    LC_ALL=C apt-get update 2>&1 | tee "$out" | _apt_update_render
    rc=${PIPESTATUS[0]}
    if [ "$restore_e" = 1 ]; then set -e; fi
    if [ "$rc" -ne 0 ]; then
        echo "ERROR: apt-get update fallo (codigo $rc)" >&2
        tail -n 40 "$out" >&2
        rm -f "$out"
        return "$rc"
    fi
    rm -f "$out"
    return 0
}

_apt_update_render() {
    local line count=0 bytes=0 tty=0 sz
    [ -t 1 ] && tty=1
    while IFS= read -r line || [ -n "$line" ]; do
        line="${line%$'\r'}"
        case "$line" in
            "Get:"*)
                count=$(( count + 1 ))
                sz="${line##*\[}"
                if [ "$sz" != "$line" ]; then
                    sz="${sz%%\]*}"
                    bytes=$(( bytes + $(progress_to_bytes "$sz") ))
                fi
                if [ "$tty" = 1 ]; then
                    progress_spinner "$count" \
                        "Actualizando indices apt: ${count} listas, $(progress_human_bytes "$bytes")"
                fi
                ;;
            "Hit:"*|"Ign:"*)
                count=$(( count + 1 ))
                if [ "$tty" = 1 ]; then
                    progress_spinner "$count" "Actualizando indices apt: ${count} listas"
                fi
                ;;
        esac
    done
    if [ "$tty" = 1 ]; then
        printf '\r\033[K'
    fi
    return 0
}

# apt-get install con barra de descarga e instalacion.
# Calcula el total con una simulacion (apt-get -s) y oculta la salida normal;
# si falla muestra el log completo de apt en stderr.
apt_progress_install() {
    local sim total=0 out rc=0 had_tty=0 restore_e=0
    case $- in *e*) restore_e=1 ;; esac
    sim=$(mktemp)
    out=$(mktemp)
    [ -t 1 ] && had_tty=1
    LC_ALL=C apt-get -s install -y --no-install-recommends "$@" >"$sim" 2>&1 || true
    total=$(grep -c '^Inst ' "$sim" || true)
    rm -f "$sim"

    set +e
    LC_ALL=C apt-get install -y --no-install-recommends \
        -o Dpkg::Progress-Fancy=0 "$@" 2>&1 \
        | tee "$out" | _apt_render_progress "$total"
    rc=${PIPESTATUS[0]}
    if [ "$restore_e" = 1 ]; then set -e; fi

    if [ "$rc" -ne 0 ]; then
        if [ "$had_tty" = 1 ]; then printf '\n'; fi
        echo "ERROR: apt-get install fallo (codigo $rc)" >&2
        tail -n 60 "$out" >&2
        rm -f "$out"
        return "$rc"
    fi
    rm -f "$out"
    [ "$had_tty" = 1 ] || echo "  instalados $total paquetes"
    return 0
}

# dpkg -i con la misma barra (para paquetes .deb locales)
dpkg_progress_install() {
    local deb="$1" out rc=0 had_tty=0 restore_e=0
    case $- in *e*) restore_e=1 ;; esac
    out=$(mktemp)
    [ -t 1 ] && had_tty=1
    set +e
    LC_ALL=C dpkg -i "$deb" 2>&1 | tee "$out" | _apt_render_progress 1
    rc=${PIPESTATUS[0]}
    if [ "$restore_e" = 1 ]; then set -e; fi
    if [ "$rc" -ne 0 ]; then
        if [ "$had_tty" = 1 ]; then printf '\n'; fi
        echo "ERROR: dpkg -i fallo (codigo $rc)" >&2
        tail -n 60 "$out" >&2
        rm -f "$out"
        return "$rc"
    fi
    rm -f "$out"
    return 0
}

# Descarga con curl mostrando barra integrada de curl (solo si hay terminal).
# Uso: download_progress <url> <destino> <texto>
download_progress() {
    local url="$1" dest="$2" label="${3:-Descargando}"
    if [ -t 2 ]; then
        echo "$label"
        curl -fL --progress-bar -o "$dest" "$url"
    else
        curl -fsSL -o "$dest" "$url"
    fi
}
