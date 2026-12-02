import sys, random
from PIL import Image
random.seed(7)
OUT=sys.argv[1]
W,H=480,320; CX,CY=240,160
ASPH=(78,80,88,255); ASPH2=(70,72,80,255); CURB=(46,47,54,255)
WALK=(158,156,144,255); WALKD=(132,130,120,255); LINE=(214,186,92,255)
HALF=11  # asphalt half-width
im=Image.new('RGBA',(W,H),(0,0,0,0))
def px(x,y,c):
    if 0<=x<W and 0<=y<H: im.putpixel((x,y),c)
VX=[CX-150,CX+150]; HY=[CY+80]
def on_road(x,y):
    return any(abs(x-v)<=HALF for v in VX) or any(abs(y-h)<=HALF for h in HY)
def dist(x,y):
    d=min([abs(x-v) for v in VX]+[abs(y-h) for h in HY]); return d
# sidewalks first, then curb, then asphalt
for y in range(H):
    for x in range(W):
        d=dist(x,y)
        if d<=HALF:
            px(x,y, ASPH2 if random.random()<0.12 else ASPH)
        elif d==HALF+1:
            px(x,y,CURB)
        elif d<=HALF+5:
            # sidewalk slabs with seams every 8px
            seam = (x%8==0) if any(abs(y-h)<=HALF+5 for h in HY) and not any(abs(x-v)<=HALF+5 for v in VX) else (y%8==0)
            px(x,y, WALKD if seam or d==HALF+5 else WALK)
# yellow dashes, skipping intersections
for v in VX:
    for y in range(H):
        if y%12<6 and all(abs(y-h)>HALF+6 for h in HY): px(v,y,LINE)
for h in HY:
    for x in range(W):
        if x%12<6 and all(abs(x-v)>HALF+6 for v in VX): px(x,h,LINE)
# front walkway from the house door to the sidewalk
for y in range(CY+11, HY[0]-HALF-5):
    for x in range(CX-3, CX+4):
        px(x,y, WALKD if x in (CX-3,CX+3) or y%6==0 else WALK)
# side walkways from each lot (centres at +-80, +-42) out to the side streets
for ly in (CY-42, CY+42):
    for side in (-1, 1):
        for i in range(92, 150-HALF-5):
            x=CX+side*i
            for y in range(ly-3, ly+4):
                px(x,y, WALKD if y in (ly-3,ly+3) or x%6==0 else WALK)
im.save(OUT+'/roads.png')

# ---- empty lot: dirt patch with corner stakes ----
LW,LH=28,24
DIRT=(150,118,78,255); DIRTD=(128,98,62,255); DIRTL=(170,138,96,255)
POST=(120,80,44,255); K=(0,0,0,255)
lot=Image.new('RGBA',(LW,LH),(0,0,0,0))
for y in range(2,LH-2):
    for x in range(2,LW-2):
        c=DIRT
        if x==2 or y==2 or x==LW-3 or y==LH-3: c=DIRTD
        lot.putpixel((x,y),c)
for i in range(12):
    x=random.randrange(4,LW-4); y=random.randrange(4,LH-4)
    lot.putpixel((x,y), random.choice((DIRTD,DIRTL)))
for (x,y) in ((1,0),(LW-4,0),(1,LH-5),(LW-4,LH-5)):
    for dx in range(3):
        for dy in range(5):
            edge = dx in (0,2) or dy in (0,4)
            lot.putpixel((x+dx,y+dy), K if edge else POST)
lot.save(OUT+'/lot.png')
