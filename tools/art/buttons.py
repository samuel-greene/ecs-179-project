import sys
from PIL import Image

OUT = sys.argv[1]
N, SCALE = 12, 4
BLACK = (0, 0, 0)
COLORS = {
    "green": {"face": (0, 141, 0), "hi": (49, 238, 53), "shadow": (0, 70, 20),
              "hover_face": (20, 185, 30), "hover_hi": (157, 255, 138)},
    "silver": {"face": (138, 144, 163), "hi": (197, 202, 214), "shadow": (74, 79, 94),
               "hover_face": (165, 171, 190), "hover_hi": (230, 234, 244)},
}


def frame(face, hi, shadow, pressed):
    top = 1 if pressed else 0
    px = {}
    for y in range(top, N):
        for x in range(N):
            if (x in (0, N - 1)) and y in (top, N - 1):
                continue
            if x in (0, N - 1) or y in (top, N - 1):
                px[x, y] = BLACK
            elif y == top + 1:
                px[x, y] = hi
            elif y >= (N - 2 if pressed else N - 3):
                px[x, y] = shadow
            else:
                px[x, y] = face
    return px


for name, c in COLORS.items():
    frames = [frame(c["face"], c["hi"], c["shadow"], False),
              frame(c["hover_face"], c["hover_hi"], c["shadow"], False),
              frame(c["face"], c["hi"], c["shadow"], True)]
    img = Image.new("RGBA", (N * SCALE * len(frames), N * SCALE), (0, 0, 0, 0))
    for i, f in enumerate(frames):
        for (x, y), col in f.items():
            for sy in range(SCALE):
                for sx in range(SCALE):
                    img.putpixel(((i * N + x) * SCALE + sx, y * SCALE + sy), col + (255,))
    img.save(f"{OUT}/button_{name}.png")
