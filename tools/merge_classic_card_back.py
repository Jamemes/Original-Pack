"""Copy the 128x180 classic DXT5 card back into the supplied modern atlas.

Usage: python merge_classic_card_back.py classic.dds modern.dds merged.texture
No recompression, including the modern skin card pixels.
"""
import hashlib
import struct
from pathlib import Path
import sys

HEADER = 128
BLOCK = 16
CARD_W, CARD_H = 128, 180


def check_dds(data, width, height):
    if len(data) != HEADER + width * height or data[:4] != b"DDS ":
        raise ValueError("Expected complete, single-level DXT5 DDS")
    if struct.unpack_from("<II", data, 12) != (height, width):
        raise ValueError("Unexpected atlas dimensions")
    if data[84:88] != b"DXT5" or struct.unpack_from("<I", data, 28)[0] not in (0, 1):
        raise ValueError("Unsupported DDS encoding or mipmap layout")


def regions():
    for y in range(CARD_H // 4):
        src = HEADER + y * (512 // 4) * BLOCK
        dst = HEADER + y * (1024 // 4) * BLOCK
        yield src, dst, CARD_W // 4 * BLOCK


def merge(classic, modern):
    check_dds(classic, 512, 512)
    check_dds(modern, 1024, 512)
    out = bytearray(modern)
    for src, dst, size in regions():
        out[dst:dst+size] = classic[src:src+size]
    return bytes(out)


def nonback(data):
    out = bytearray(data)
    for _, dst, size in regions():
        out[dst:dst+size] = bytes(size)
    return bytes(out)


if __name__ == "__main__":
    if len(sys.argv) != 4:
        raise SystemExit(__doc__)
    c, m, o = map(Path, sys.argv[1:])
    modern = m.read_bytes()
    merged = merge(c.read_bytes(), modern)
    assert nonback(merged) == nonback(modern)
    o.write_bytes(merged)
    print("Merged DDS:", hashlib.sha256(merged).hexdigest())
