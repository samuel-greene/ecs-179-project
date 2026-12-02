import sys
from PIL import Image
OUT = sys.argv[1]
K=(0,0,0,255)
def outline(img, fill):
    w,h=img.size
    for (x,y) in list(fill):
        for dx,dy in ((1,0),(-1,0),(0,1),(0,-1)):
            p=(x+dx,y+dy)
            if p not in fill and 0<=p[0]<w and 0<=p[1]<h:
                img.putpixel(p,K)

# ---- hand (34x32) ----
HL=(255,242,204,255); SK=(249,203,156,255); SH=(201,154,106,255)
f=set()
def rect(x0,x1,y0,y1):
    for x in range(x0,x1+1):
        for y in range(y0,y1+1): f.add((x,y))
rect(0,1,3,10); rect(3,4,0,10); rect(6,7,1,10); rect(9,10,4,10)
rect(0,10,9,16); rect(1,9,17,17)
rect(-3,-2,7,9); rect(-3,-1,10,11); rect(-2,-1,12,13); f.add((-1,14))
ox,oy=12,7
hand=set((x+ox,y+oy) for x,y in f)
img=Image.new('RGBA',(34,32),(0,0,0,0))
for (x,y) in hand:
    c=SK
    if (x-1,y) not in hand or (x,y-1) not in hand: c=HL
    if (x+1,y) not in hand or (x,y+1) not in hand or y>=oy+15: c=SH
    img.putpixel((x,y),c)
# knuckle creases
for x in (2,5,8): img.putpixel((x+ox,10+oy),SH)
outline(img,hand)
img.save(OUT+'/knockback.png')

# ---- bomb (21x21) ----
D=(36,36,52,255); M=(64,66,88,255); L=(140,146,172,255)
CAP=(110,112,134,255); FUSE=(150,100,50,255)
G1=(255,243,166,255); G2=(255,201,51,255); G3=(196,127,0,255)
img=Image.new('RGBA',(21,21),(0,0,0,0))
cx,cy=10,13
body=set((x,y) for x in range(21) for y in range(21) if (x-cx)**2+(y-cy)**2<=4.6**2)
cap=set((x,y) for x in range(9,12) for y in range(7,9))
fuse={(11,6),(12,5),(12,4),(13,3)}
outline(img,body|cap|fuse)
for p in body:
    x,y=p
    img.putpixel(p, D if (x-cx)+(y-cy)>=3 else M)
for p in [(7,11),(8,10),(7,12),(9,10)]: img.putpixel(p,L)
for p in cap: img.putpixel(p,CAP)
for p in fuse: img.putpixel(p,FUSE)
img.putpixel((14,2),G1)
for p in [(13,2),(15,2),(14,1),(14,3)]: img.putpixel(p,G2)
for p in [(16,1),(12,1),(16,3)]: img.putpixel(p,G3)
img.save(OUT+'/bomb.png')
