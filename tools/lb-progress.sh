#!/bin/bash
# Filtro de progreso para "lb build" en compilaciones locales.
# Lee la salida de live-build por stdin (build-msx.sh la guarda completa en
# build.log con tee) y muestra una barra con la etapa actual y el avance de
# descarga/instalacion de paquetes del chroot.
set -u

LIB="$(cd "$(dirname "$0")" && pwd)/progress.sh"
# shellcheck source=tools/progress.sh
. "$LIB"

stage="Inicio"
detail=""
phase="preparando"
total_bytes=0
got_bytes=0
total_pkgs=0
unpacked=0
configured=0
retrieved=0
base_unpacked=0
spinner_idx=0
tty=0
[ -t 1 ] && tty=1
last_milestone=-1

_draw() {
    if [ "$tty" = 1 ]; then
        local prefix="[$stage]"
        if [ "$phase" = "descargando" ] && [ "$total_bytes" -gt 0 ]; then
            progress_draw "$got_bytes" "$total_bytes" \
                "$prefix Descargando $(progress_human_bytes "$got_bytes") / $(progress_human_bytes "$total_bytes")"
        elif [ "$phase" = "instalando" ] && [ "$total_pkgs" -gt 0 ]; then
            local cur=$(( unpacked + configured ))
            local tot=$(( total_pkgs * 2 ))
            local sub="descomp."
            [ "$unpacked" -ge "$total_pkgs" ] && sub="config."
            progress_draw "$cur" "$tot" \
                "$prefix Instalando $unpacked/$total_pkgs paq. ($sub)"
        elif [ -n "$detail" ]; then
            local d="$detail"
            [ "${#d}" -gt 52 ] && d="${d:0:49}..."
            progress_spinner "$spinner_idx" "$prefix $d"
        else
            progress_spinner "$spinner_idx" "$prefix trabajando..."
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
                    1) echo "  [$stage] $phase 25%" ;;
                    2) echo "  [$stage] $phase 50%" ;;
                    3) echo "  [$stage] $phase 75%" ;;
                esac
            done
        fi
    fi
}

while IFS= read -r line || [ -n "$line" ]; do
    line="${line%$'\r'}"
    # Etapas principales de live-build (lineas "lb <etapa>" o "P: Begin ...")
    case "$line" in
        *" lb bootstrap"*|*"Begin debootstrapping"*)
            if [ "$stage" != "Bootstrap" ]; then
                stage="Bootstrap"; phase="preparando"
                total_bytes=0; got_bytes=0; total_pkgs=0; unpacked=0; configured=0
                retrieved=0; base_unpacked=0; last_milestone=-1
            fi
            detail="debootstrap"
            _draw
            continue
            ;;
        *" lb chroot"*|*"Begin copying chroot"*|*"Begin installing packages"*)
            if [ "$stage" != "Chroot" ]; then
                stage="Chroot"; phase="preparando"
                total_bytes=0; got_bytes=0; total_pkgs=0; unpacked=0; configured=0
                last_milestone=-1
            fi
            detail="preparando chroot"
            _draw
            continue
            ;;
        *" lb binary"*|*"Begin building binary"*|*"Begin creating"*)
            if [ "$stage" != "Binary" ]; then
                stage="Binary"; phase="preparando"
                total_bytes=0; got_bytes=0; total_pkgs=0; unpacked=0; configured=0
                last_milestone=-1
            fi
            detail="generando squashfs/ISO"
            _draw
            continue
            ;;
    esac

    case "$line" in
        *": Retrieving "*)
            retrieved=$(( retrieved + 1 ))
            spinner_idx=$retrieved
            detail="descargando paquetes base ($retrieved)"
            _draw
            ;;
        *": Validating "*)
            detail="validando paquetes base ($retrieved)"
            _draw
            ;;
        "Need to get "*)
            local_size="${line#Need to get }"
            local_size="${local_size%% of archives*}"
            total_bytes=$(progress_to_bytes "$local_size")
            got_bytes=0
            phase="descargando"
            last_milestone=-1
            _draw
            ;;
        "Get:"*)
            sz="${line##*\[}"
            if [ "$sz" != "$line" ]; then
                sz="${sz%%\]*}"
                got_bytes=$(( got_bytes + $(progress_to_bytes "$sz") ))
            fi
            phase="descargando"
            _draw
            ;;
        "Fetched "*)
            [ "$total_bytes" -gt 0 ] && got_bytes=$total_bytes
            _draw
            ;;
        *" upgraded, "*" newly installed"*)
            if [[ "$line" =~ ([0-9]+)\ upgraded,\ ([0-9]+)\ newly\ installed ]]; then
                up="${BASH_REMATCH[1]}"
                new="${BASH_REMATCH[2]}"
                re=0
                if [[ "$line" =~ ([0-9]+)\ reinstalled ]]; then
                    re="${BASH_REMATCH[1]}"
                fi
                total_pkgs=$(( up + new + re ))
                unpacked=0
                configured=0
                last_milestone=-1
                if [ "$total_pkgs" -gt 0 ]; then
                    phase="instalando"
                fi
                _draw
            fi
            ;;
        "Unpacking "*)
            if [ "$stage" = "Bootstrap" ] && [ "$phase" != "instalando" ]; then
                base_unpacked=$(( base_unpacked + 1 ))
                spinner_idx=$base_unpacked
                detail="instalando paquetes base ($base_unpacked)"
                _draw
            elif [ "$total_pkgs" -gt 0 ]; then
                if [ "$phase" != "instalando" ]; then
                    phase="instalando"
                    last_milestone=-1
                fi
                unpacked=$(( unpacked + 1 ))
                _draw
            fi
            ;;
        "Setting up "*)
            if [ "$total_pkgs" -gt 0 ] && [ "$phase" = "instalando" ]; then
                configured=$(( configured + 1 ))
                _draw
            fi
            ;;
        "P: Begin "*)
            detail="${line#P: Begin }"
            if [ "$phase" != "descargando" ] && [ "$phase" != "instalando" ]; then
                spinner_idx=$(( spinner_idx + 1 ))
                _draw
            fi
            ;;
    esac
done

if [ "$tty" = 1 ]; then
    progress_clear
    printf '\n'
fi
exit 0
