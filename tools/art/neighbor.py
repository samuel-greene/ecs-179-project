import sys
from PIL import Image
OUT = sys.argv[1]
K=(0,0,0,255)

# ---- Tom, the lawnmower neighbor (20x21), faces right ----
# His head is the Henchman's head (same face, eyes and shading) so he matches the other allies;
# a blue ball cap, a cigarette, a white tank top and a red riding mower make him the crazy neighbor.
PAL={
 'K':K,
 'a':(201,154,106,255),'b':(249,203,156,255),'c':(255,242,204,255),   # skin, as friendly.png
 'G':(120,170,240,255),'C':(66,120,210,255),'d':(28,69,135,255),   # blue ball cap, as the Henchman's blue
 'T':(240,240,248,255),'t':(190,192,210,255),                         # white tank top, as the wizard's beard
 'L':(255,128,110,255),'R':(235,70,60,255),'r':(178,34,40,255),'D':(110,18,28,255),         # red mower
 'M':(197,202,214,255),'m':(138,144,163,255),'n':(74,79,94,255),      # metal, project palette
 'O':(255,140,40,255),                                                # cigarette ember
 'Y':(255,243,166,255),                                               # headlight
}
TOM=[
 "....KKKKKKK.........",
 "...KGCCCCCCK........",
 "..KGCCCCCCCCK.......",
 "..KdddddddddddddK...",
 "...KKabcccccKKKKK...",
 "...KabcKccKccK......",
 "...KabcKccKccK....t.",
 "...KabcKccKccK...t..",
 "...KabbccccccKKKKK..",
 "...KaabbbbbbbKTTOK..",
 "...KKaaaaaaaKKKKKK..",
 "...KabKTTTTKbK.KnK..",
 "...KabKTTTTtbbbKnK..",
 "...KaKtTTTTtKKKmK...",
 ".KKKKKKKKKKKKKKmKKK.",
 "KLLLLLLLLLLLLLLLLLYK",
 "KrRRRRRRRRRRRRRRRRRK",
 "KDrrrrrrrrrrrrrrrrrK",
 "KKKKMMMMMMMMMMMMKKKK",
 "KnnKmmmmmmmmmmmmKnnK",
 ".KKK.KKKKKKKKKK.KKK.",
]
w=max(len(r) for r in TOM)
img=Image.new('RGBA',(w,len(TOM)),(0,0,0,0))
for y,row in enumerate(TOM):
    for x,c in enumerate(row):
        if c!='.': img.putpixel((x,y),PAL[c])
img.save(OUT+'/mower.png')
