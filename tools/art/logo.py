import sys
from PIL import Image

OUT = sys.argv[1]
GLYPHS = {
    "A": [".####.", "##..##", "##..##", "######", "##..##", "##..##", "##..##"],
    "L": ["##....", "##....", "##....", "##....", "##....", "######", "######"],
    "I": ["##"] * 7,
    "E": ["######", "##....", "##....", "#####.", "##....", "##....", "######"],
    "N": ["##...##", "###..##", "####.##", "##.####", "##..###", "##...##", "##...##"],
    "V": ["##..##", "##..##", "##..##", "##..##", "##..##", ".####.", "..##.."],
    "S": [".#####", "##....", "##....", ".####.", "....##", "....##", "#####."],
    "H": ["##..##", "##..##", "##..##", "######", "##..##", "##..##", "##..##"],
    "P": ["#####.", "##..##", "##..##", "#####.", "##....", "##....", "##...."],
    "O": [".####.", "##..##", "##..##", "##..##", "##..##", "##..##", ".####."],
}
GREEN = [(157, 255, 138), (49, 238, 53), (0, 141, 0)]
WHITE = [(255, 255, 255), (230, 234, 244), (197, 202, 214)]
SHADOW = {"g": (0, 70, 20), "w": (74, 79, 94)}


def word_mask(word, block):
    cells = []
    x = 0
    for ch in word:
        g = GLYPHS[ch]
        for gy, row in enumerate(g):
            for gx, c in enumerate(row):
                if c == "#":
                    cells.append((x + gx, gy))
        x += len(g[0]) + 1
    width = (x - 1) * block
    pixels = {}
    for cx, cy in cells:
        for by in range(block):
            for bx in range(block):
                pixels[cx * block + bx, cy * block + by] = (cy, by)
    return pixels, width, 7 * block


def shade(cols, gy, by, block):
    c = cols[0] if gy < 2 else (cols[1] if gy < 5 else cols[2])
    if by == block - 1:
        c = tuple(int(v * 0.72) for v in c)
    return c


top, tw, th = word_mask("ALIEN", 4)
bot, bw, bh = word_mask("INVASION", 3)
DEPTH, PAD, GAP = 2, 2, 5
W = max(tw, bw) + DEPTH + PAD * 2
H = th + GAP + bh + DEPTH + PAD * 2
layers = [(top, (W - DEPTH - tw) // 2, PAD, GREEN, "g", 4),
          (bot, (W - DEPTH - bw) // 2, PAD + th + GAP, WHITE, "w", 3)]

img = {}
for pixels, ox, oy, cols, key, block in layers:
    for d in range(DEPTH, 0, -1):
        for (x, y) in pixels:
            img[ox + x + d, oy + y + d] = SHADOW[key]
for pixels, ox, oy, cols, key, block in layers:
    for (x, y), (gy, by) in pixels.items():
        img[ox + x, oy + y] = shade(cols, gy, by, block)

out = Image.new("RGBA", (W, H), (0, 0, 0, 0))
for (x, y), c in img.items():
    out.putpixel((x, y), c + (255,))
for y in range(H):
    for x in range(W):
        if (x, y) not in img and any((x + a, y + b) in img for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1))):
            out.putpixel((x, y), (0, 0, 0, 255))
out.save(f"{OUT}/title_logo.png")
print(out.size)

# single green word, used for the shop header
word, ww, wh = word_mask("SHOP", 2)
SW, SH = ww + DEPTH + PAD * 2, wh + DEPTH + PAD * 2
simg = {}
for d in range(DEPTH, 0, -1):
    for (x, y) in word:
        simg[PAD + x + d, PAD + y + d] = SHADOW["g"]
for (x, y), (gy, by) in word.items():
    simg[PAD + x, PAD + y] = shade(GREEN, gy, by, 2)
sout = Image.new("RGBA", (SW, SH), (0, 0, 0, 0))
for (x, y), c in simg.items():
    sout.putpixel((x, y), c + (255,))
for y in range(SH):
    for x in range(SW):
        if (x, y) not in simg and any((x + a, y + b) in simg for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1))):
            sout.putpixel((x, y), (0, 0, 0, 255))
sout.save(f"{OUT}/shop_logo.png")
print(sout.size)
