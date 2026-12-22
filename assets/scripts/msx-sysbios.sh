#!/bin/bash
# MSXCore Modern: enlaza las maquinas y ROMs de MSXMEDIA/SYSBIOS dentro de
# ~/.openMSX/share para que openMSX las encuentre como maquinas de usuario.
# Se llama desde start-openmsx.sh, msx-open.sh y el autostart de LXDE.
set -u

MEDIA=$(head -n 1 /etc/msxcore/media-dir 2>/dev/null || true)
[ -n "$MEDIA" ] || MEDIA="$HOME/msx-media"
[ -d "$MEDIA" ] || MEDIA="/home/msx/msx-media"
MACHINES="$HOME/.openMSX/share/machines"
SYSTEMROMS="$HOME/.openMSX/share/systemroms"

# En el arranque, udev puede tardar un momento en montar MSXMEDIA. Se espera
# como maximo ~5 s para no retrasar el lanzador cuando no hay SYSBIOS.
n=0
while [ ! -d "$MEDIA/SYSBIOS" ] && [ "$n" -lt 20 ]; do
    sleep 0.25
    n=$((n + 1))
done
[ -d "$MEDIA/SYSBIOS" ] || exit 0

mkdir -p "$MACHINES" "$SYSTEMROMS"

if [ -d "$MEDIA/SYSBIOS/machines" ]; then
    for f in "$MEDIA/SYSBIOS/machines"/*.xml; do
        [ -f "$f" ] || continue
        name=$(basename "$f")
        rm -f "$MACHINES/$name"
        ln -s "$f" "$MACHINES/$name" 2>/dev/null || true
    done
    for d in "$MEDIA/SYSBIOS/machines"/*/; do
        [ -d "$d" ] || continue
        name=$(basename "$d")
        rm -rf "$MACHINES/$name"
        ln -s "${d%/}" "$MACHINES/$name" 2>/dev/null || true
    done
fi

if [ -d "$MEDIA/SYSBIOS/systemroms" ]; then
    rm -f "$SYSTEMROMS/SYSBIOS"
    ln -s "$MEDIA/SYSBIOS/systemroms" "$SYSTEMROMS/SYSBIOS" 2>/dev/null || true
fi

exit 0
