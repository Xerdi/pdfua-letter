#!/usr/bin/env python3
"""Count the ink in a rectangle of a page, in millimetres from the top left.

Some of what this class puts on the paper is not text and not in the structure
tree -- fold marks, the rule under the running head, the proof's frame -- so
neither pdftotext nor show-pdf-tags can see it.  This renders the page and
counts black pixels, which is the only way left to ask whether something was
printed where it was supposed to be, or printed at all where it was not.

    ink.py letter.pdf --page 2 --x 4 10 --y 0 297

prints the number of black pixels in that rectangle.  Rendering is pdftoppm
-mono, whose PBM output is a header and packed bits, so no imaging library is
needed here either.
"""

import argparse
import subprocess
import sys

DPI = 150
MM = DPI / 25.4


def render(path, page):
    out = subprocess.run(
        ["pdftoppm", "-mono", "-r", str(DPI), "-f", str(page), "-l", str(page),
         path],
        stdout=subprocess.PIPE, check=True).stdout
    if not out.startswith(b"P4"):
        sys.exit(f"{path}: page {page} did not render")
    # P4 header: the magic, the width and the height, then one byte of
    # whitespace and the packed bits.
    fields, pos = [], 2
    while len(fields) < 2:
        while out[pos:pos + 1].isspace():
            pos += 1
        if out[pos:pos + 1] == b"#":
            while out[pos:pos + 1] not in (b"\n", b""):
                pos += 1
            continue
        start = pos
        while not out[pos:pos + 1].isspace():
            pos += 1
        fields.append(out[start:pos])
    width, height = int(fields[0]), int(fields[1])
    return width, height, out[pos + 1:]


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("pdf")
    ap.add_argument("--page", type=int, default=1)
    ap.add_argument("--x", type=float, nargs=2, metavar=("LEFT", "RIGHT"),
                    required=True, help="millimetres from the left edge")
    ap.add_argument("--y", type=float, nargs=2, metavar=("TOP", "BOTTOM"),
                    required=True, help="millimetres from the top edge")
    args = ap.parse_args(argv)

    width, height, bits = render(args.pdf, args.page)
    stride = (width + 7) // 8
    x0, x1 = (max(0, int(v * MM)) for v in args.x)
    y0, y1 = (max(0, int(v * MM)) for v in args.y)
    x1, y1 = min(x1, width), min(y1, height)

    count = 0
    for y in range(y0, y1):
        row = bits[y * stride:(y + 1) * stride]
        for x in range(x0, x1):
            # A set bit is black in PBM, which is the opposite of everything
            # else about this format.
            if row[x >> 3] >> (7 - (x & 7)) & 1:
                count += 1
    print(count)


if __name__ == "__main__":
    main()
