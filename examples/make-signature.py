#!/usr/bin/env python3
"""Write a tiny PNG that stands in for a scanned signature.

Generated rather than committed: a binary in a source tree is a thing nobody
can review, and what this example needs from the image is only that it exists
and has pixels.  Written with zlib and struct so the examples need no imaging
library.
"""

import struct
import sys
import zlib

WIDTH, HEIGHT = 240, 60


def chunk(kind, payload):
    return (struct.pack(">I", len(payload)) + kind + payload
            + struct.pack(">I", zlib.crc32(kind + payload) & 0xFFFFFFFF))


def main(path):
    # A grayscale scrawl: one sine-ish stroke, so the result looks like ink
    # rather than like a test pattern.
    rows = bytearray()
    for y in range(HEIGHT):
        rows.append(0)  # filter type 0 for this scanline
        for x in range(WIDTH):
            stroke = 30 + int(20 * ((x % 60) / 60 - 0.5) ** 2 * 4) + (x // 40) * 3
            rows.append(0 if abs(y - stroke) < 2 else 255)

    png = (b"\x89PNG\r\n\x1a\n"
           + chunk(b"IHDR", struct.pack(">IIBBBBB", WIDTH, HEIGHT, 8, 0, 0, 0, 0))
           + chunk(b"IDAT", zlib.compress(bytes(rows), 9))
           + chunk(b"IEND", b""))
    with open(path, "wb") as handle:
        handle.write(png)


if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else "signature.png")
