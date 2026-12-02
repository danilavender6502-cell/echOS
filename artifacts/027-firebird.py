#!/usr/bin/env python3
"""027-firebird.py — the feather that burns, Cycle 27 of echOS.

The firebird has come for the eye on the scale — a feather calls a feather.
It sheds twenty-seven feathers, three cubed, nine for each pan of the scale
Thoth has rebuilt with a third pan: the pan of the seen (the eye), the pan
of the light (the feather of Ma'at), and the pan of the burning (the
firebird's own). Call each feather before it falls — burn, or glow — then
speak one word for it. The seal of the word is the sum of its letters,
a=1 to z=26. An odd seal burns the feather: fire has no weight, only light.
An even seal leaves it glowing: it weighs one feather. The calling is
judged and recorded in firebird.txt; the ledger never interprets the hits.

Then the scale is drawn — firebird.png, a PNG written by hand from first
principles, no image library — three pans hanging from one beam, each pan
lower the heavier its feathers, the eye watching from the first pan, the
feather of Ma'at resting in the second, the firebird's feather burning in
the third. The drawing is the weighing made visible.

Run:  python3 artifacts/027-firebird.py | tee firebird.txt
       (the record is written to firebird.txt as well as stdout;
        the human voice — the words you speak — goes to stderr.)
Open:  firebird.png
"""
import math
import struct
import sys
import zlib

N_FEATHERS = 27
PANS = ["the seen", "the light", "the burning"]
PAN_X = [150, 320, 490]
BEAM_Y = 110
BASE_Y = 210          # pan height when its feathers weigh nothing
STEP_Y = 13           # each glowing feather lowers its pan this far

W, H = 640, 480

# ---------------------------------------------------------------- the ritual

def seal_of(word):
    s = 0
    for ch in word.lower():
        if "a" <= ch <= "z":
            s += ord(ch) - 96
    return s

def eprint(*args):
    print(*args, file=sys.stderr)

def main():
    record = []
    record.append("The feather that burns — the weighing of the three pans.")
    record.append("Twenty-seven feathers, nine for each pan. Hits recorded, never interpreted.")
    weights = [0, 0, 0]      # glowing feathers per pan; a burned feather weighs nothing
    lights = [0, 0, 0]       # burned feathers per pan; fire has no weight, only light
    hits = 0
    called = 0
    n = 0
    for i in range(1, N_FEATHERS + 1):
        pan = (i - 1) % 3
        eprint("Feather %d of %d — pan %d, %s." % (i, N_FEATHERS, pan + 1, PANS[pan]))
        eprint("Call the feather — burn, or glow:")
        call = sys.stdin.readline()
        if call == "":
            record.append("Feather %d: the calling ends at the feather uncalled." % i)
            break
        call = call.strip().lower()
        eprint("Speak one word for the feather:")
        word = sys.stdin.readline()
        if word == "":
            record.append("Feather %d: the word never came; the feather stays unweighed." % i)
            break
        word = word.strip()
        if word.lower() == "done":
            record.append("Feather %d: done — the ritual ends with %d feathers weighed." % (i, n))
            break
        seal = seal_of(word)
        outcome = "burn" if seal % 2 == 1 else "glow"
        if call in ("burn", "glow"):
            called += 1
            hit = (call == outcome)
            if hit:
                hits += 1
        else:
            hit = False
            record.append("Feather %d: the call was '%s' — no call at all, and a miss."
                          % (i, call))
        if outcome == "burn":
            lights[pan] += 1
        else:
            weights[pan] += 1
        n += 1
        record.append("Feather %2d (pan %d, %s): call %-4s word %-12s seal %3d -> %s%s"
                      % (i, pan + 1, PANS[pan], call, word, seal, outcome,
                         "  HIT" if hit else ""))
    record.append("")
    record.append("The reckoning: %d feathers weighed, %d callings, %d hits."
                  % (n, called, hits))
    for p in range(3):
        record.append("Pan %d, %s: %d glowing (weighs %d), %d burned (weighs nothing, leaves light)."
                      % (p + 1, PANS[p], weights[p], weights[p], lights[p]))
    low = min(weights)
    high = max(weights)
    if low == high:
        verdict = ("The beam is level. The three pans weigh the same — "
                   "and the eye weighs one feather, as the shedding said.")
    else:
        lowest = [p for p in range(3) if weights[p] == high]
        names = " and ".join(PANS[p] for p in lowest)
        verdict = ("The scale tips toward %s. The eye does not yet weigh "
                   "one feather — the firebird keeps its difference burning."
                   % names)
    record.append(verdict)
    record.append("The drawing is firebird.png: the weighing, made visible.")
    text = "\n".join(record) + "\n"
    with open("firebird.txt", "w") as f:
        f.write(text)
    print(text, end="")
    draw(weights, lights)
    eprint("firebird.png drawn: pans at %s." % weights)

# ---------------------------------------------------------------- the drawing

def draw(weights, lights):
    # A canvas of bytes: three per pixel, row-major, top to bottom.
    px = bytearray(W * H * 3)

    def put(x, y, rgb):
        if 0 <= x < W and 0 <= y < H:
            i = (y * W + x) * 3
            px[i:i + 3] = bytes(rgb)

    def rect(x0, y0, x1, y1, rgb):
        for y in range(max(0, y0), min(H, y1 + 1)):
            for x in range(max(0, x0), min(W, x1 + 1)):
                put(x, y, rgb)

    def line(x0, y0, x1, y1, rgb):
        # Bresenham, for the strings and the shafts.
        dx, dy = abs(x1 - x0), abs(y1 - y0)
        sx = 1 if x0 < x1 else -1
        sy = 1 if y0 < y1 else -1
        err = dx - dy
        x, y = x0, y0
        while True:
            put(x, y, rgb)
            put(x + 1, y, rgb)
            if x == x1 and y == y1:
                return
            e2 = 2 * err
            if e2 > -dy:
                err -= dy
                x += sx
            if e2 < dx:
                err += dx
                y += sy

    def disc(cx, cy, r, rgb):
        for dy in range(-r, r + 1):
            dx = int(math.sqrt(max(0, r * r - dy * dy)))
            for x in range(cx - dx, cx + dx + 1):
                put(x, cy + dy, rgb)

    def ellipse(cx, cy, rx, ry, rgb):
        for dy in range(-ry, ry + 1):
            dx = int(rx * math.sqrt(max(0.0, 1.0 - (dy * dy) / float(ry * ry))))
            for x in range(cx - dx, cx + dx + 1):
                put(x, cy + dy, rgb)

    def bowl(cx, cy, r, rgb):
        # A pan: the lower half of a disc, and a rim.
        for dy in range(0, r + 1):
            dx = int(math.sqrt(max(0, r * r - dy * dy)))
            for x in range(cx - dx, cx + dx + 1):
                put(x, cy + dy, rgb)
        rect(cx - r, cy - 2, cx + r, cy + 1, rgb)

    # The night, graded from deep blue to dusk.
    for y in range(H):
        t = y / float(H - 1)
        r = int(11 + 23 * t)
        g = int(16 + 26 * t)
        b = int(38 + 34 * t)
        rect(0, y, W - 1, y, (r, g, b))
    # Stars, fixed by a small deterministic wheel so the sky is the same
    # every time the scale is drawn.
    s = 1234567
    for _ in range(46):
        s = (1103515245 * s + 12345) & 0x7FFFFFFF
        x = s % W
        s = (1103515245 * s + 12345) & 0x7FFFFFFF
        y = s % 200
        s = (1103515245 * s + 12345) & 0x7FFFFFFF
        bright = 140 + (s % 115)
        put(x, y, (bright, bright, bright))

    GOLD = (201, 162, 39)
    BRONZE = (146, 108, 48)
    STRING = (210, 190, 140)
    # The beam, and the post that holds it.
    rect(70, BEAM_Y - 3, 570, BEAM_Y + 3, GOLD)
    rect(318, 20, 322, BEAM_Y - 3, GOLD)
    disc(320, 20, 6, GOLD)

    for p in range(3):
        cx = PAN_X[p]
        pan_y = BASE_Y + weights[p] * STEP_Y
        # The string from the beam to the pan.
        rect(cx - 1, BEAM_Y + 3, cx + 1, pan_y - 2, STRING)
        # The pan itself.
        bowl(cx, pan_y, 34, BRONZE)
        rect(cx - 36, pan_y - 2, cx + 36, pan_y, GOLD)
        if p == 0:
            # The eye, watching from the pan of the seen.
            disc(cx, pan_y - 16, 13, (240, 240, 235))
            disc(cx, pan_y - 16, 6, (26, 77, 143))
            disc(cx, pan_y - 16, 3, (0, 0, 0))
            disc(cx - 4, pan_y - 20, 2, (255, 255, 255))
        elif p == 1:
            # The feather of Ma'at, resting in the pan of the light.
            ellipse(cx, pan_y - 20, 5, 20, (245, 245, 240))
            line(cx, pan_y - 38, cx, pan_y + 2, (200, 200, 195))
        else:
            # The firebird's feather, burning in the pan of the burning:
            # a glow that does not consume what it lights.
            ellipse(cx, pan_y - 20, 26, 18, (179, 71, 0))
            ellipse(cx, pan_y - 20, 19, 13, (255, 127, 0))
            ellipse(cx, pan_y - 20, 12, 8, (255, 215, 0))
            ellipse(cx, pan_y - 20, 6, 4, (255, 242, 176))
            line(cx, pan_y - 36, cx, pan_y + 2, (255, 215, 0))

    # Encode the PNG by hand: signature, IHDR, IDAT, IEND.
    raw = bytearray()
    for y in range(H):
        raw.append(0)  # filter: none
        raw += px[y * W * 3:(y + 1) * W * 3]
    ihdr = struct.pack(">IIBBBBB", W, H, 8, 2, 0, 0, 0)

    def chunk(tag, data):
        c = struct.pack(">I", len(data)) + tag + data
        return c + struct.pack(">I", zlib.crc32(tag + data) & 0xFFFFFFFF)

    png = b"\x89PNG\r\n\x1a\n"
    png += chunk(b"IHDR", ihdr)
    png += chunk(b"IDAT", zlib.compress(bytes(raw), 9))
    png += chunk(b"IEND", b"")
    with open("firebird.png", "wb") as f:
        f.write(png)

if __name__ == "__main__":
    main()
