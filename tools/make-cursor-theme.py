#!/usr/bin/env python3
"""Genera el tema de cursores Xcursor MSXCore (solo cursores de espera).

El cursor de espera usa el icono aprobado MSXCore (MSX Pixel + Live Cursor):
el subrayado naranja parpadea como indicador de actividad.

  - wait / watch:                pulso lento (espera generica / segundo plano)
  - progress / left_ptr_watch:   pulso rapido (aplicacion trabajando)
  - half-busy:                   pulso rapido (actividad parcial)

Los nombres de cursor que no se generan aqui se heredan de Adwaita.
No usa dependencias externas: lee los PNG RGBA del repositorio y escribe el
formato binario Xcursor directamente.
"""

import os
import struct
import zlib
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
ICON_DIR = ROOT / "assets" / "icons" / "msxcore-live"
THEME_DIR = ROOT / "assets" / "cursors" / "MSXCore"
CURSORS_DIR = THEME_DIR / "cursors"

SIZES = [32, 48, 64, 128]

# Nombres de cursor y patron de parpadeo (factores de brillo del naranja).
SLOW_FRAMES = [(1.0, 650), (0.55, 120), (0.12, 550), (0.55, 120)]
FAST_FRAMES = [(1.0, 160), (0.55, 70), (0.12, 140), (0.55, 70)]

CURSORS = {
    "wait": SLOW_FRAMES,
    "watch": SLOW_FRAMES,
    "left_ptr_watch": FAST_FRAMES,
    "progress": FAST_FRAMES,
    "half-busy": FAST_FRAMES,
}

# Color de fondo del icono (azul marino) para atenuar el subrayado naranja.
NAVY = (11, 29, 58)


def read_png(path):
    """Lee un PNG de 8 bits (RGBA, RGB, gris, paleta) y devuelve (w, h, bytearray RGBA)."""
    data = Path(path).read_bytes()
    if data[:8] != b"\x89PNG\r\n\x1a\n":
        raise ValueError(f"{path}: no es un PNG")
    pos = 8
    idat = b""
    plte = trns = None
    while pos < len(data):
        ln, typ = struct.unpack_from(">I4s", data, pos)
        chunk = data[pos + 8:pos + 8 + ln]
        pos += 12 + ln
        if typ == b"IHDR":
            w, h, bd, ct, _comp, _filt, inter = struct.unpack(">IIBBBBB", chunk)
        elif typ == b"PLTE":
            plte = chunk
        elif typ == b"tRNS":
            trns = chunk
        elif typ == b"IDAT":
            idat += chunk
        elif typ == b"IEND":
            break
    if bd != 8 or inter != 0:
        raise ValueError(f"{path}: solo se admite PNG de 8 bits sin entrelazar")
    channels = {0: 1, 2: 3, 3: 1, 4: 2, 6: 4}[ct]
    stride = w * channels
    raw = zlib.decompress(idat)
    rows = []
    prev = bytearray(stride)
    p = 0
    for _y in range(h):
        ft = raw[p]
        p += 1
        cur = bytearray(raw[p:p + stride])
        p += stride
        for i in range(stride):
            a = cur[i - channels] if i >= channels else 0
            b = prev[i]
            c = prev[i - channels] if i >= channels else 0
            if ft == 1:
                cur[i] = (cur[i] + a) & 255
            elif ft == 2:
                cur[i] = (cur[i] + b) & 255
            elif ft == 3:
                cur[i] = (cur[i] + ((a + b) >> 1)) & 255
            elif ft == 4:
                pa, pb, pc = abs(b - c), abs(a - c), abs(a + b - 2 * c)
                pr = a if (pa <= pb and pa <= pc) else (b if pb <= pc else c)
                cur[i] = (cur[i] + pr) & 255
        rows.append(cur)
        prev = cur
    out = bytearray()
    for row in rows:
        for x in range(w):
            px = row[x * channels:(x + 1) * channels]
            if ct == 6:
                out += px
            elif ct == 2:
                out += px + b"\xff"
            elif ct == 3:
                idx = px[0]
                r, g, b = plte[idx * 3:idx * 3 + 3]
                a = trns[idx] if trns and idx < len(trns) else 255
                out += bytes((r, g, b, a))
            elif ct == 0:
                out += bytes((px[0], px[0], px[0], 255))
            elif ct == 4:
                out += bytes((px[0], px[0], px[0], px[1]))
    return w, h, out


def is_orange(r, g, b):
    """Detecta el subrayado naranja (incluye bordes suavizados sobre el azul)."""
    return r > 70 and r > g + 12 and g > b + 8 and r > b + 30


def blink_frames(rgba, w, h, factor):
    """Devuelve los pixeles RGBA con el naranja atenuado hacia el azul de fondo."""
    out = bytearray(rgba)
    for i in range(0, len(out), 4):
        r, g, b, a = out[i:i + 4]
        if not is_orange(r, g, b):
            continue
        nr = round(NAVY[0] + (r - NAVY[0]) * factor)
        ng = round(NAVY[1] + (g - NAVY[1]) * factor)
        nb = round(NAVY[2] + (b - NAVY[2]) * factor)
        out[i:i + 3] = bytes((nr, ng, nb))
    return out


def argb_pixels(rgba):
    """Convierte RGBA a XcursorPixel (0xAARRGGBB, little endian)."""
    out = bytearray(len(rgba))
    for i in range(0, len(rgba), 4):
        r, g, b, a = rgba[i:i + 4]
        out[i] = b
        out[i + 1] = g
        out[i + 2] = r
        out[i + 3] = a
    return bytes(out)


def write_xcursor(path, images):
    """images: lista de (nominal, w, h, xhot, yhot, delay_ms, argb_bytes)."""
    ntoc = len(images)
    header = struct.pack("<4sIII", b"Xcur", 16, 0x10000, ntoc)
    data_start = 16 + ntoc * 12
    toc = bytearray()
    chunks = bytearray()
    pos = data_start
    for nominal, w, h, xhot, yhot, delay, pixels in images:
        chunk = struct.pack(
            "<IIIIIIIII", 36, 0xFFFD0002, nominal, 1, w, h, xhot, yhot, delay
        ) + pixels
        toc += struct.pack("<III", 0xFFFD0002, nominal, pos)
        chunks += chunk
        pos += len(chunk)
    Path(path).parent.mkdir(parents=True, exist_ok=True)
    Path(path).write_bytes(header + bytes(toc) + bytes(chunks))


def main():
    CURSORS_DIR.mkdir(parents=True, exist_ok=True)
    icons = {size: read_png(ICON_DIR / f"msxcore-live-{size}.png") for size in SIZES}
    for name, pattern in CURSORS.items():
        images = []
        for size in SIZES:
            w, h, rgba = icons[size]
            if w != size or h != size:
                raise SystemExit(f"icono {size} inesperado: {w}x{h}")
            xhot, yhot = w // 2, h // 2
            for factor, delay in pattern:
                frame = blink_frames(rgba, w, h, factor)
                images.append((size, w, h, xhot, yhot, delay, argb_pixels(frame)))
        target = CURSORS_DIR / name
        write_xcursor(target, images)
        print(f"OK {target.relative_to(ROOT)} ({target.stat().st_size} bytes)")

    (THEME_DIR / "index.theme").write_text(
        "[Icon Theme]\n"
        "Name=MSXCore\n"
        "Comment=Cursores MSXCore Modern (espera con el icono MSXCore)\n"
        "Inherits=Adwaita,hicolor\n",
        encoding="utf-8",
    )
    (THEME_DIR / "cursor.theme").write_text(
        "[Icon Theme]\nInherits=Adwaita\n", encoding="utf-8"
    )
    print(f"OK {THEME_DIR.relative_to(ROOT)}")


if __name__ == "__main__":
    main()
