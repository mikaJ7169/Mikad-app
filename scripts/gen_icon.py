#!/usr/bin/env python3
"""Génère l'icône Mikadé : cœur vert foncé sur fond jaune clair.
Sorties : icône app (1024), foreground adaptative, et tailles PWA (192/512)."""
import struct, zlib, os

SCALE = 1.7  # plus grand = cœur plus petit

def heart(x, y, size):
    X = (x / size) * 2.4 - 1.2
    Y = 1.2 - (y / size) * 2.4
    X *= 1.15 * SCALE
    Y *= 1.1 * SCALE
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

def icon_pixel(size):
    def px(x, y):
        if heart(x, y, size):
            edge = not heart(x + size // 200 + 1, y + size // 200 + 1, size) \
                or not heart(x - size // 200 - 1, y - size // 200 - 1, size)
            c = HEART_EDGE if edge else HEART
            return (*c, 255)
        return (*BG, 255)
    return px

def fg_pixel(size):
    def px(x, y):
        if heart(x, y, size):
            return (*HEART, 255)
        return (0, 0, 0, 0)
    return px

root = os.path.join(os.path.dirname(__file__), '..')
icon_dir = os.path.join(root, 'assets', 'icon')
pwa_dir = os.path.join(root, 'web', 'icons')
os.makedirs(icon_dir, exist_ok=True)
os.makedirs(pwa_dir, exist_ok=True)

write_png(os.path.join(icon_dir, 'mikade_icon.png'), 1024, icon_pixel(1024))
write_png(os.path.join(icon_dir, 'mikade_icon_fg.png'), 1024, fg_pixel(1024))
write_png(os.path.join(pwa_dir, 'icon-192.png'), 192, icon_pixel(192))
write_png(os.path.join(pwa_dir, 'icon-512.png'), 512, icon_pixel(512))
print('icons ok')
