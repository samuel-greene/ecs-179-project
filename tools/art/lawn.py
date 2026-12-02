import sys, random
from PIL import Image
random.seed(179)
N=144
BASE=(63,110,54,255); DARK=(52,93,45,255); LIGHT=(75,127,64,255)
PET=(222,214,186,255); MID=(214,178,82,255); PET2=(196,150,170,255)
ROCK=(124,128,112,255); ROCKD=(94,98,86,255)
im=Image.new('RGBA',(N,N),BASE)
used=[]
def free(x,y,r):
    for (ux,uy,ur) in used:
        dx=min(abs(x-ux),N-abs(x-ux)); dy=min(abs(y-uy),N-abs(y-uy))
        if dx<r+ur+3 and dy<r+ur+3: return False
    used.append((x,y,r)); return True
def put(x,y,c): im.putpixel((x%N,y%N),c)
def spot(r):
    while True:
        x,y=random.randrange(N),random.randrange(N)
        if free(x,y,r): return x,y
for i in range(6):
    x,y=spot(2); p=PET if i%2 else PET2
    for dx,dy in ((0,-1),(-1,0),(1,0),(0,1)): put(x+dx,y+dy,p)
    put(x,y,MID)
for i in range(4):
    x,y=spot(2)
    put(x,y,ROCK); put(x+1,y,ROCK); put(x,y+1,ROCKD); put(x+1,y+1,ROCKD)
for i in range(30):
    x,y=spot(1); c=random.choice((DARK,LIGHT))
    put(x-1,y,c); put(x+1,y,c); put(x,y+1,c)
for i in range(30):
    x,y=spot(0); put(x,y,DARK)
im.save(sys.argv[1] + '/lawn.png')
