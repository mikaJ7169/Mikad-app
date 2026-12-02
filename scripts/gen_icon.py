#!/usr/bin/env python3
"""Génère l'icône Mikadé : cœur vert foncé sur fond jaune clair."""
import struct, zlib, math, os

SIZE = 1024

def heart(x, y):
    # coordonnées normalisées [-1.2, 1.2]
    X = (x / SIZE) * 2.4 - 1.2
    Y = 1.2 - (y / SIZE) * 2.4
    X *= 1.15
    Y *= 1.1
    return (X * X + Y * Y - 0.55) ** 3 - X * X * Y * Y * Y < 0

def write_png(path, size, pixel_fn):
    rows = []
    for y in range(size):
        row = bytearray([0])
        for x in range(size):
            r, g, b, a = pixel_fn(x, y)
            row += bytes([r, g, b, a])
        rows.append(bytes(row))
    raw = b''.join(rows)
    def chunk(tag, data):
        c = struct.pack('>I', len(data)) + tag + data
        c += struct.pack('>I', zlib.crc32(tag + data) & 0xffffffff)
        return c
    png = b'\x89PNG\r\n\x1a\n'
    png += chunk(b'IHDR', struct.pack('>IIBBBBB', size, size, 8, 6, 0, 0, 0))
    png += chunk(b'IDAT', zlib.compress(raw, 9))
    png += chunk(b'IEND', b'')
    with open(path, 'wb') as f:
        f.write(png)

BG = (253, 230, 138)     # jaune clair FDE68A
HEART = (20, 61, 43)      # vert foncé 143D2B
HEART_EDGE = (11, 46, 32) # bord 0B2E20

def icon_pixel(x, y):
    if heart(x, y):
        # léger dégradé + bord plus sombre
        edge = not heart(x + 6, y + 6) or not heart(x - 6, y - 6)
        c = HEART_EDGE if edge else HEART
        return (*c, 255)
    return (*BG, 255)

def fg_pixel(x, y):
    if heart(x, y):
        return (*HEART, 255)
    return (0, 0, 0, 0)

out = os.path.join(os.path.dirname(__file__), '..', 'assets', 'icon')
os.makedirs(out, exist_ok=True)
write_png(os.path.join(out, 'mikade_icon.png'), SIZE, icon_pixel)
write_png(os.path.join(out, 'mikade_icon_fg.png'), SIZE, fg_pixel)
print('icons ok')
