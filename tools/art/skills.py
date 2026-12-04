import sys
from PIL import Image
OUT = sys.argv[1]
K=(0,0,0,255)

def grid(rows, pal, name):
    img=Image.new('RGBA',(len(rows[0]),len(rows)),(0,0,0,0))
    for y,row in enumerate(rows):
        assert len(row)==img.width, (name,y)
        for x,c in enumerate(row):
            if c!='.': img.putpixel((x,y),pal[c])
    img.save(OUT+'/'+name)

PAL={
 'K':K,
 'H':(197,202,214,255),'M':(138,144,163,255),'D':(74,79,94,255),      # metal
 'W':(235,238,245,255),                                               # bolt shine
 'G':(157,255,138,255),'g':(49,238,53,255),'s':(0,141,0,255),        # alien green
 'Y':(255,243,166,255),'y':(255,201,51,255),'o':(196,127,0,255),     # coin yellow
 'e':(40,44,62,255),'E':(58,63,84,255),                               # empty slot
}

# ---- scrap: metal hex nut with a glowing alien core (11x11, about coin.png's size) ----
grid([
 "...KKKKK...",
 "..KWHHHMK..",
 ".KWHHHHMMK.",
 "KHHHKKKMMDK",
 "KHHKGGgKMDK",
 "KHMKGgsKDDK",
 "KMMKgssKDDK",
 "KMMMKKKDDDK",
 ".KMMDDDDDK.",
 "..KDDDDDK..",
 "...KKKKK...",
], PAL, 'scrap.png')

# ---- level pips (7x7) ----
grid([
 ".KKKKK.",
 "KEEEEeK",
 "KEeeeeK",
 "KEeeeeK",
 "KEeeeeK",
 "KeeeeeK",
 ".KKKKK.",
], PAL, 'pip_empty.png')
grid([
 ".KKKKK.",
 "KGGGGgK",
 "KGggggK",
 "KGggggK",
 "KGgggsK",
 "KgggssK",
 ".KKKKK.",
], PAL, 'pip_lit.png')

# ---- capstone diamond (11x11) ----
DIAMOND=[
 ".....K.....",
 "....KAK....",
 "...KAABK...",
 "..KAABBBK..",
 ".KAABBBBBK.",
 "KAABBBBBBCK",
 ".KBBBBBBCK.",
 "..KBBBBCK..",
 "...KBBCK...",
 "....KCK....",
 ".....K.....",
]
def diamond(a,b,c,name):
    grid([r.replace('A','1').replace('B','2').replace('C','3') for r in DIAMOND],
         dict(PAL,**{'1':PAL[a],'2':PAL[b],'3':PAL[c]}), name)
diamond('E','e','e','capstone_empty.png')
diamond('Y','y','o','capstone_lit.png')

# ---- lock (9x11) ----
grid([
 "..KKKKK..",
 ".KHMMMDK.",
 ".KMK.KDK.",
 ".KMK.KDK.",
 "KKKKKKKKK",
 "KYYyyyyoK",
 "KYyyKyyoK",
 "KyyyKyyoK",
 "KyyyyyooK",
 "KyooooooK",
 "KKKKKKKKK",
], PAL, 'lock.png')
