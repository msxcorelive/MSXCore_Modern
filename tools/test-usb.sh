#!/bin/bash
# Prueba rapida de arranque de la imagen USB (msxcore-modern-amd64.img) en QEMU:
# comprueba que arranca LightDM + LXDE (marca MSXCORE_LXDE_READY por el puerto
# serie), guarda una captura del escritorio y detecta un kernel panic.
# Uso: tools/test-usb.sh bios | uefi | stop
set -uo pipefail

MODE="${1:-bios}"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
# La imagen puede estar en otra ruta: IMG=/ruta/msxcore-modern-amd64.img
IMG="${IMG:-$ROOT/msxcore-modern-amd64.img}"
BASE="${MSX_TEST_DIR:-$ROOT/.test}"
OUT="$BASE/usb-$MODE"

if [ "$MODE" = "stop" ]; then
    for d in "$BASE/usb-bios" "$BASE/usb-uefi"; do
        [ -f "$d/qemu.pid" ] && kill "$(cat "$d/qemu.pid")" 2>/dev/null
        rm -f "$d/qemu.pid"
    done
    pkill -9 -f '[q]emu-system-x86_64' 2>/dev/null
    echo "VMs detenidas"; exit 0
fi

[ -f "$IMG" ] || { echo "ERROR: falta $IMG"; exit 1; }
rm -rf "$OUT"; mkdir -p "$OUT"

FW=""
if [ "$MODE" = "uefi" ]; then
    cp -f /usr/share/OVMF/OVMF_VARS_4M.fd "$OUT/OVMF_VARS.fd"
    FW="-drive if=pflash,format=raw,readonly=on,file=/usr/share/OVMF/OVMF_CODE_4M.fd -drive if=pflash,format=raw,file=$OUT/OVMF_VARS.fd"
fi

qemu-system-x86_64 -m 2048 -smp 2 -accel tcg,thread=multi -cpu max -snapshot $FW \
    -device qemu-xhci,id=xhci \
    -drive id=usbdisk,if=none,format=raw,file="$IMG" \
    -device usb-storage,drive=usbdisk,bootindex=1 \
    -boot order=c -vga std -display none \
    -audiodev none,id=snd0 -device intel-hda -device hda-duplex,audiodev=snd0 \
    -monitor unix:"$OUT/monitor.sock",server,nowait \
    -serial pty -net none -no-reboot > "$OUT/qemu.out" 2>&1 &
QPID=$!
echo "$QPID" > "$OUT/qemu.pid"

PTS=""
for i in $(seq 1 40); do
    PTS=$(grep -o '/dev/pts/[0-9]*' "$OUT/qemu.out" 2>/dev/null | head -1)
    [ -n "$PTS" ] && break; sleep 1
done
echo "QEMU $MODE pid=$QPID serial=$PTS [$(date +%H:%M:%S)]"
[ -n "$PTS" ] || { echo "ERROR: sin pty serie"; kill "$QPID" 2>/dev/null; exit 1; }

say() { echo "$*" | socat - UNIX-CONNECT:"$OUT/monitor.sock" >/dev/null 2>&1; }
capall() { timeout "${1:-2}" cat "$PTS" >> "$OUT/serial.txt" 2>/dev/null; }

echo "--- esperando LightDM + LXDE (MSXCORE_LXDE_READY) ---"
ready=0
for i in $(seq 1 120); do
    capall 2
    if grep -qa 'MSXCORE_LXDE_READY' "$OUT/serial.txt"; then ready=1; break; fi
    if grep -qa 'Kernel panic' "$OUT/serial.txt"; then break; fi
    kill -0 "$QPID" 2>/dev/null || break
done
echo "lxde_ready=$ready [$(date +%H:%M:%S)]"
sleep 4

say "screendump $OUT/desktop.ppm"; sleep 1
if [ -s "$OUT/desktop.ppm" ]; then
    convert "$OUT/desktop.ppm" -resize 1200x "$OUT/desktop.png" 2>/dev/null
    rm -f "$OUT/desktop.ppm"
    echo "captura: $OUT/desktop.png"
    if command -v tesseract >/dev/null 2>&1; then
        tesseract "$OUT/desktop.png" stdout 2>/dev/null | tr -s '\n ' ' ' | cut -c1-200
        echo
    fi
fi

say "system_powerdown"
for i in $(seq 1 45); do kill -0 "$QPID" 2>/dev/null || break; sleep 2; done
kill -0 "$QPID" 2>/dev/null && { say "quit"; sleep 2; kill -9 "$QPID" 2>/dev/null; }
wait "$QPID" 2>/dev/null || true
rm -f "$OUT/qemu.pid"

echo "=== serial (filtrado) ==="
tr -d '\r' < "$OUT/serial.txt" | grep -aE 'MSXCORE_LXDE_READY|Kernel panic|lightdm|LXDE' | tail -20
if [ "$ready" -eq 1 ]; then
    echo "OK: escritorio LXDE arrancado ($MODE)"
else
    echo "ERROR: no se detecto el escritorio LXDE ($MODE)" >&2
    exit 1
fi
echo "=== fin $MODE ==="
