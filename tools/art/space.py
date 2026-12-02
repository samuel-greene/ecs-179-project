import math, random, sys
from PIL import Image

OUT = sys.argv[1]
W, H = 256, 144
random.seed(179)
BLACK = (0, 0, 0, 255)

def rgba(c, a=255):
    return (c[0], c[1], c[2], a)

# ---------- value noise ----------
def make_noise(cell, seed):
    rnd = random.Random(seed)
    gw = gh = W // cell + 40
    g = [[rnd.random() for _ in range(gw)] for _ in range(gh)]
    def f(x, y):
        gx, gy = x / cell, y / cell
        x0, y0 = int(gx), int(gy)
        tx, ty = gx - x0, gy - y0
        tx = tx * tx * (3 - 2 * tx); ty = ty * ty * (3 - 2 * ty)
        a = g[y0][x0] * (1 - tx) + g[y0][x0 + 1] * tx
        b = g[y0 + 1][x0] * (1 - tx) + g[y0 + 1][x0 + 1] * tx
        return a * (1 - ty) + b * ty
    return f

n1, n2 = make_noise(24, 1), make_noise(8, 2)

# ---------- background + nebula ----------
BG = (14, 12, 36)
NEB = [(26, 22, 58), (40, 32, 84), (58, 46, 112)]
img = Image.new("RGBA", (W, H), rgba(BG))
px = img.load()
for y in range(H):
    for x in range(W):
        # diagonal band from bottom-left to top-right
        d = abs((y - H * 0.85) + (x * 0.55)) / 40.0
        v = (n1(x, y) * 0.7 + n2(x, y) * 0.3) - d * 0.55
        if (x + y) % 2 == 0:
            v += 0.03
        if v > 0.62:
            px[x, y] = rgba(NEB[2])
        elif v > 0.5:
            px[x, y] = rgba(NEB[1])
        elif v > 0.38:
            px[x, y] = rgba(NEB[0])

# ---------- stars ----------
STAR_COLORS = [(255, 255, 255), (255, 242, 204), (190, 210, 255), (255, 243, 166)]
for _ in range(170):
    x, y = random.randrange(W), random.randrange(H)
    c = random.choice(STAR_COLORS)
    dim = random.random() < 0.5
    px[x, y] = rgba(tuple(int(v * (0.55 if dim else 1)) for v in c))

def plus_star(p, x, y, c):
    p[x, y] = rgba((255, 255, 255))
    for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
        if 0 <= x + dx < W and 0 <= y + dy < H:
            p[x + dx, y + dy] = rgba(c)

PLUS_COLORS = [(255, 201, 51), (255, 120, 150), (157, 255, 138), (190, 210, 255)]
for _ in range(8):
    plus_star(px, random.randrange(4, W - 4), random.randrange(4, H - 4), random.choice(PLUS_COLORS))

twinkle = Image.new("RGBA", (W, H), (0, 0, 0, 0))
tp = twinkle.load()
for _ in range(14):
    plus_star(tp, random.randrange(4, W - 4), random.randrange(4, H - 4), random.choice(PLUS_COLORS))

# ---------- planets ----------
def planet(cx, cy, r, shade_fn, outline=True):
    for y in range(int(cy - r - 2), int(cy + r + 3)):
        for x in range(int(cx - r - 2), int(cx + r + 3)):
            if not (0 <= x < W and 0 <= y < H):
                continue
            dx, dy = x + 0.5 - cx, y + 0.5 - cy
            dist = math.hypot(dx, dy)
            if dist <= r:
                nx, ny = dx / r, dy / r
                nz = math.sqrt(max(0.0, 1 - nx * nx - ny * ny))
                light = -nx * 0.55 - ny * 0.5 + nz * 0.65
                px[x, y] = rgba(shade_fn(x, y, light, dist / r))
            elif outline and dist <= r + 1.2:
                px[x, y] = BLACK

def shaded(cols):
    light, mid, dark, deep = cols
    def f(x, y, l, d):
        if l > 0.78 and d < 0.75:
            return light
        if l > 0.35:
            return mid
        if l > -0.05:
            return dark
        return deep
    return f

def gas_giant(x, y, l, d):
    band = math.sin((y + math.sin(x * 0.25) * 1.5) * 0.55)
    base = [(255, 201, 51), (240, 130, 40), (196, 72, 34), (120, 34, 36)]
    i = 1 if band > 0.2 else 2
    if band > 0.85:
        i = 0
    if l > 0.8 and d < 0.7:
        i = max(0, i - 1)
    elif l < 0.15:
        i = min(3, i + 1)
    if l < -0.2:
        i = 3
    return base[i]

land = make_noise(10, 7)
EARTH = (270, 168, 72)
def earth(x, y, l, d):
    # light is shifted so Earth's shaded side shows in the part that's on screen
    cx, cy, r = EARTH
    nx, ny = (x + 0.5 - cx) / r, (y + 0.5 - cy) / r
    l = -nx * 0.8 - ny * 0.6 - 0.62
    is_land = land(x * 1.0, y * 1.0) > 0.56
    cloud = land(y * 1.7 + 40, x * 0.6) > 0.72
    if cloud:
        if l > 0.1:
            return (255, 255, 255)
        return (190, 210, 255) if l > -0.12 else (110, 130, 190)
    if is_land:
        cols = [(157, 255, 138), (49, 190, 53), (0, 120, 40), (0, 70, 40)]
    else:
        cols = [(130, 200, 255), (50, 120, 230), (28, 69, 135), (18, 36, 90)]
    if l > 0.3:
        return cols[0]
    if l > 0.05:
        return cols[1]
    if l > -0.14:
        return cols[2]
    return cols[3]

planet(46, 78, 26, gas_giant)
planet(98, 44, 7, shaded([(255, 150, 120), (226, 70, 60), (163, 23, 42), (90, 16, 36)]))
planet(212, 22, 10, shaded([(225, 205, 255), (165, 135, 235), (105, 80, 175), (60, 44, 110)]))
planet(182, 100, 6, shaded([(200, 225, 255), (110, 150, 245), (60, 80, 180), (36, 44, 110)]))
planet(176, 34, 4, shaded([(255, 230, 150), (255, 160, 60), (196, 90, 30), (120, 50, 30)]))
planet(146, 128, 5, shaded([(170, 240, 255), (80, 180, 230), (40, 110, 170), (24, 60, 110)]))
planet(*EARTH, earth)

img.save(f"{OUT}/space.png")
twinkle.save(f"{OUT}/space_twinkle.png")

# ---------- UFO (2 frames, lights alternate) ----------
UW, UH = 29, 15
GLASS = [(255, 255, 255), (157, 255, 138), (49, 238, 53), (0, 141, 0)]
METAL = [(197, 202, 214), (138, 144, 163), (74, 79, 94)]
LIGHTS = [(255, 243, 166), (255, 201, 51), (196, 127, 0)]
ufo = Image.new("RGBA", (UW * 2, UH), (0, 0, 0, 0))
for frame in range(2):
    fp = {}
    for y in range(UH):
        for x in range(UW):
            # dome
            dx, dy = (x + 0.5 - 14.5) / 6.5, (y + 0.5 - 7) / 5.5
            if dx * dx + dy * dy <= 1 and y <= 6:
                if (x, y) in ((11, 3), (12, 2), (11, 4)):
                    fp[x, y] = GLASS[0]
                elif dx < -0.35 and dy < -0.1:
                    fp[x, y] = GLASS[1]
                elif dx > 0.45:
                    fp[x, y] = GLASS[3]
                else:
                    fp[x, y] = GLASS[2]
            # saucer
            dx, dy = (x + 0.5 - 14.5) / 13.0, (y + 0.5 - 9.5) / 3.2
            if dx * dx + dy * dy <= 1:
                fp[x, y] = METAL[0] if y <= 8 else (METAL[1] if y <= 10 else METAL[2])
            # bottom hatch
            if y == 12 and 11 <= x <= 17:
                fp[x, y] = METAL[2]
        for i, lx in enumerate((4, 8, 12, 16, 20, 24)):
            on = (i + frame) % 2 == 0
            fp[lx, 10] = LIGHTS[0] if on else LIGHTS[2]
    for (x, y), c in fp.items():
        ufo.putpixel((frame * UW + x, y), rgba(c))
    for y in range(UH):
        for x in range(UW):
            if (x, y) in fp:
                continue
            if any((x + ox, y + oy) in fp for ox, oy in ((1, 0), (-1, 0), (0, 1), (0, -1))):
                ufo.putpixel((frame * UW + x, y), BLACK)
ufo.save(f"{OUT}/ufo.png")
