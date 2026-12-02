import random, sys
from PIL import Image

OUT = sys.argv[1]
SCALE = 4


def save_scaled(px, w, h, name):
    img = Image.new("RGBA", (w * SCALE, h * SCALE), (0, 0, 0, 0))
    for (x, y), c in px.items():
        for sy in range(SCALE):
            for sx in range(SCALE):
                img.putpixel((x * SCALE + sx, y * SCALE + sy), c + (255,))
    img.save(f"{OUT}/{name}")


# card panel: black outline, slate face, light top edge, darker bottom edge
N = 12
FACE, HI, SHADOW = (44, 48, 68), (74, 79, 94), (28, 30, 44)
panel = {}
for y in range(N):
    for x in range(N):
        if x in (0, N - 1) and y in (0, N - 1):
            continue
        if x in (0, N - 1) or y in (0, N - 1):
            panel[x, y] = (0, 0, 0)
        elif y == 1:
            panel[x, y] = HI
        elif y >= N - 3:
            panel[x, y] = SHADOW
        else:
            panel[x, y] = FACE
save_scaled(panel, N, N, "panel.png")

# tiling background: dark navy with faint stars, like the intro's space
random.seed(7)
T = 64
BG, DIM, MID = (18, 17, 34), (32, 30, 56), (48, 46, 80)
tile = {(x, y): BG for y in range(T) for x in range(T)}
for _ in range(26):
    tile[random.randrange(T), random.randrange(T)] = DIM
for _ in range(4):
    x, y = random.randrange(1, T - 1), random.randrange(1, T - 1)
    tile[x, y] = MID
    for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
        tile[x + dx, y + dy] = DIM
save_scaled(tile, T, T, "shop_bg.png")
