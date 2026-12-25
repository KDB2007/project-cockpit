"""Draw the app icon (the silver mark on black) as a PNG, with no dependencies."""
import math
import struct
import sys
import zlib

SIZE = 1024
SAMPLES = 3

# The rounded square of the macOS icon grid.
INSET, RADIUS = 100.0, 185.0

# The mark from art.blood, in its own 48 x 40 space.
MARK = [
    (((24, 2), (2, 36), (12, 36)), (0xF5, 0xF5, 0xF7)),
    (((24, 2), (12, 36), (24, 18)), (0xC4, 0xC6, 0xCE)),
    (((24, 2), (46, 36), (36, 36)), (0x71, 0x73, 0x7C)),
    (((24, 2), (36, 36), (24, 18)), (0x9A, 0x9C, 0xA6)),
]
SCALE = 11.5
OFFSET = (SIZE / 2 - 24 * SCALE, SIZE / 2 - 20 * SCALE)


def in_square(x, y):
    low, high = INSET + RADIUS, SIZE - INSET - RADIUS
    dx = max(low - x, 0.0, x - high)
    dy = max(low - y, 0.0, y - high)
    return dx * dx + dy * dy <= RADIUS * RADIUS


def in_triangle(x, y, t):
    signs = []
    for (ax, ay), (bx, by) in ((t[0], t[1]), (t[1], t[2]), (t[2], t[0])):
        signs.append((bx - ax) * (y - ay) - (by - ay) * (x - ax))
    return all(s >= 0 for s in signs) or all(s <= 0 for s in signs)


TRIANGLES = [
    (tuple((OFFSET[0] + px * SCALE, OFFSET[1] + py * SCALE) for px, py in t), c)
    for t, c in MARK
]


def sample(x, y):
    if not in_square(x, y):
        return None
    for t, colour in TRIANGLES:
        if in_triangle(x, y, t):
            return colour
    # Black, a little lighter at the top.
    shade = round(30 - 24 * (y - INSET) / (SIZE - 2 * INSET))
    return (shade, shade, shade + 2)


def edges(y):
    """Every x where the row at height y can pass from one colour to another."""
    xs = [INSET, SIZE - INSET]
    low, high = INSET + RADIUS, SIZE - INSET - RADIUS
    dy = max(low - y, 0.0, y - high)
    if 0.0 < dy <= RADIUS:
        reach = math.sqrt(RADIUS * RADIUS - dy * dy)
        xs += [low - reach, high + reach]
    for t, _ in TRIANGLES:
        for (ax, ay), (bx, by) in ((t[0], t[1]), (t[1], t[2]), (t[2], t[0])):
            if ay != by and min(ay, by) <= y <= max(ay, by):
                xs.append(ax + (y - ay) * (bx - ax) / (by - ay))
    return xs


def sample_row(y):
    """sample() for every sample point across the row at height y.

    Colour only changes at an edge, so samples beside an edge are tested one
    by one and each run between them is tested once.
    """
    count = SIZE * SAMPLES
    cuts = {0, count}
    for x in edges(y):
        near = int(x * SAMPLES)
        cuts.update(k for k in range(near - 2, near + 3) if 0 <= k <= count)
    row = []
    cuts = sorted(cuts)
    for start, end in zip(cuts, cuts[1:]):
        x = start // SAMPLES + (start % SAMPLES + 0.5) / SAMPLES
        row += [sample(x, y)] * (end - start)
    return row


def blend(samples):
    """Average one pixel's samples; the ones outside the icon are clear."""
    total, hits = [0, 0, 0], 0
    for c in samples:
        if c:
            hits += 1
            total = [a + b for a, b in zip(total, c)]
    if not hits:
        return bytes(4)
    return bytes((*(v // hits for v in total), 255 * hits // (SAMPLES * SAMPLES)))


def pixel_row(py):
    rows = [sample_row(py + (j + 0.5) / SAMPLES) for j in range(SAMPLES)]
    # Most pixels in a row are alike, so each mix is averaged once.
    seen, out = {}, []
    for k in range(0, SIZE * SAMPLES, SAMPLES):
        key = tuple(c for row in rows for c in row[k : k + SAMPLES])
        if key not in seen:
            seen[key] = blend(key)
        out.append(seen[key])
    return b"".join(out)


def chunk(tag, data):
    return struct.pack(">I", len(data)) + tag + data + struct.pack(">I", zlib.crc32(tag + data))


def main(path):
    rows = b"".join(b"\x00" + pixel_row(y) for y in range(SIZE))
    with open(path, "wb") as f:
        f.write(b"\x89PNG\r\n\x1a\n")
        f.write(chunk(b"IHDR", struct.pack(">IIBBBBB", SIZE, SIZE, 8, 6, 0, 0, 0)))
        f.write(chunk(b"IDAT", zlib.compress(rows, 9)))
        f.write(chunk(b"IEND", b""))


if __name__ == "__main__":
    main(sys.argv[1])
