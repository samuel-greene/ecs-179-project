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

# ---- wizard (18x23), same face and outline style as friendly.png ----
PAL={
 'K':K,
 'Q':(130,96,220,255),'P':(86,56,176,255),'p':(52,30,112,255),        # robe and hat
 'Y':(255,201,51,255),'y':(196,127,0,255),                            # gold star, band, belt
 'H':(255,242,204,255),'S':(249,203,156,255),'s':(201,154,106,255),   # skin
 'W':(240,240,248,255),'w':(190,192,210,255),                         # beard
 'T':(150,100,50,255),                                                # staff
 'O':(190,235,255,255),'o':(80,150,255,255),'b':(35,70,200,255),     # staff orb
}
WIZARD=[
 "........K.........",
 ".......KQK........",
 "......KQPK........",
 "......KQPpK.......",
 ".....KQPPpK...KKK.",
 ".....KQPYpK..KOooK",
 "....KQPYYYpK.KoobK",
 "....KQPPYPpK.KobbK",
 "..KKyYYYYYYyKKKTK.",
 ".KQQPPPPPPPPppKTK.",
 "..KsSHHHHHHHKKKTK.",
 "..KsSHKHHKHHK.KTK.",
 "..KsSHKHHKHHK.KTK.",
 "..KWWWWWWWWwKKKTK.",
 ".KQPWWWWWWWwPpSTK.",
 ".KQPPWWWWWwPPpKTK.",
 ".KQPPPWWWwPPPpKTK.",
 ".KyYYYYYYYYYyKTK..",
 ".KQPPPPPPPPPPpKTK.",
 "KQQPPPPPPPPPppKTK.",
 "KQPPPPPPPPPPppKTK.",
 "KpppppppppppppKTK.",
 ".KKKKKKKKKKKKKKKK.",
]
img=Image.new('RGBA',(18,len(WIZARD)),(0,0,0,0))
for y,row in enumerate(WIZARD):
    for x,c in enumerate(row):
        if c!='.': img.putpixel((x,y),PAL[c])
img.save(OUT+'/Wizard.png')

# ---- fireball (13x9), faces right since the projectile rotates to its direction ----
L=(235,250,255,255); O=PAL['O']; M=PAL['o']; D=PAL['b']
img=Image.new('RGBA',(13,9),(0,0,0,0))
cx,cy=8.5,4
head=set((x,y) for x in range(13) for y in range(9) if (x-cx)**2+(y-cy)**2<=3.3**2)
tail=set()
for x in range(1,7):
    half=(x-1)*0.45
    for y in range(9):
        if abs(y-cy)<=half: tail.add((x,y))
tail|={(2,2),(3,6)}
ball=head|tail
outline(img,ball)
for p in ball:
    x,y=p
    d=((x-cx-0.7)**2+(y-cy+0.6)**2)**0.5
    img.putpixel(p, L if d<1.3 else O if d<2.4 else M if d<3.6 or x>4 else D)
img.save(OUT+'/WizardFireball.png.png')
