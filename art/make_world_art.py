"""Nightfall original vector architecture and compound assets. Python standard library."""
from pathlib import Path
from random import Random

DIR=Path("assets/world")
DIR.mkdir(exist_ok=True)
v=[]

def put(s): v.append(s)
def box(x,y,w,h,c,s='none',sw=1,rx=0): put(f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="{rx}" fill="{c}" stroke="{s}" stroke-width="{sw}"/>')
def line(x,y,a,b,c,w=1): put(f'<path d="M{x} {y}L{a} {b}" fill="none" stroke="{c}" stroke-width="{w}" stroke-linecap="round"/>')
def poly(ps,c,s='none',sw=1): put(f'<polygon points="{" ".join(f"{x},{y}" for x,y in ps)}" fill="{c}" stroke="{s}" stroke-width="{sw}" stroke-linejoin="round"/>')
def ellipse(x,y,a,b,c): put(f'<ellipse cx="{x}" cy="{y}" rx="{a}" ry="{b}" fill="{c}"/>')
def group(translate=None):
    if translate: put(f'<g transform="translate({translate[0]} {translate[1]})">')
    else: put('<g>')
def end(): put('</g>')

def save(name,w,h,draw):
    v.clear()
    put(f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" viewBox="0 0 {w} {h}">')
    draw()
    put('</svg>')
    (DIR/(name+".svg")).write_text(''.join(v)+'\n')

def timber(x,y,w,h,col="#5b483e"):
    box(x,y,w,h,col,"#241e24",1.3)
    for q in range(1,int(w/6)): line(x+q*6,y+1,x+q*6,y+h-1,"#423038",.58)

def shoji(x,y,w,h,c="#f5cc8c",sx=5,sy=4):
    box(x-2,y-2,w+4,h+4,"#322729","#251c23",1.1)
    box(x,y,w,h,c)
    for i in range(1,sx): line(x+i*w/sx,y,x+i*w/sx,y+h,"#816049",1.0)
    for i in range(1,sy): line(x,y+i*h/sy,x+w,y+i*h/sy,"#9c784f",.8)
    line(x,y+h,x+w,y+h,"#1d1c24",1.6)

def lantern(x,y,light="#efaf63"):
    line(x,y-6,x,y-3,"#30222a",1)
    ellipse(x,y+1,3,4.4,"#8f5440")
    ellipse(x,y+.5,2.2,3.35,light)
    line(x-2.1,y-2,x+2.1,y-2,"#694339",.8)
    line(x-2.1,y+3,x+2.1,y+3,"#694339",.8)

def tiled_roof(left,right,eave,crest,tone="#45545a",high="#68767a"):
    mid=(left+right)/2
    width=right-left
    dx=width*.18
    pts=[(left-6,eave),(left+7,eave-7),(left+dx,crest),(right-dx,crest),
         (right-7,eave-7),(right+6,eave),(right-4,eave+6),(left+4,eave+6)]
    poly(pts,tone,"#20292f",2.4)
    for i in range(1,10):
        t=i/10
        y=crest+(eave-crest)*t
        lo=left+dx*(1-t); hi=right-dx*(1-t)
        line(lo,y,hi,y,high,.65)
        for j in range(1,19):
            x=lo+(hi-lo)*(j+(i%2)*.32)/19.5
            line(x,y,x+(x-mid)*.015,y+(eave-crest)/11,"#303d45",.75)
    line(left+dx,crest,right-dx,crest,"#31303a",4.2)
    ellipse(left+dx,crest,3.1,2.75,"#a0a093")
    ellipse(right-dx,crest,3.1,2.75,"#a0a093")
    line(left-6,eave,right+6,eave,"#272a32",4.1)
    line(left-6,eave-2,right+6,eave-2,"#8e9080",.8)
    for j in range(18):
        x=left+(right-left)*j/17
        line(x,eave,x,eave+5,"#9d7460",1.05)

def storefront(i):
    themes=[
        ("#7c6655","#3b4a55","#65737a","#eccb93"),
        ("#a08265","#51574c","#818571","#f4deb1"),
        ("#796254","#4d4856","#776f80","#eebd8a"),
        ("#89634e","#3e5559","#63777a","#f1c477"),
    ]
    wood,roof,high,lit=themes[i]
    ellipse(94,130,82,10,"#273438")
    timber(23,70,142,53,wood)
    box(21,119,145,8,"#57534d","#242b30",1.6)
    for i2 in range(10): line(22+i2*16,119,26+i2*16,126,"#898278",.8)
    tiled_roof(12,176,76,36,roof,high)
    for n in [24,56,100,137,162]: line(n,83,n,119,"#332929",2.2)
    if i==1:
        box(29,88,53,25,"#d8c1a0","#3e2c2a",1.4)
        box(115,87,40,26,"#c6b197","#3e2c2a",1.4)
        shoji(89,87,15,29,"#bd9c71",2,4)
        line(30,112,153,112,"#493329",4)
    else:
        shoji(30,90,31,21,lit,4,3)
        shoji(117,90,35,21,lit,5,3)
        shoji(77,87,24,34,lit,3,5)
    for n in [67,108]: lantern(n,91,lit)
    if i in (0,2):
        for n in [14,177]:
            box(n-3,113,8,9,"#514230","#2b2b28",.8)
            for k in range(3): ellipse(n-3+k*3,111-(k%2)*2,3,3.8,("#8c9068" if i==0 else "#8b6c62"))
    if i==3:
        for n in range(5):
            x=63+n*12
            poly([(x,85),(x+10,85),(x+10,99),(x+7,97),(x+3,100),(x,99)],"#91685a","#492f31",.6)
        line(63,85,121,85,"#47312b",1.6)

def house_atlas():
    for i in range(4):
        group(((i%2)*192,(i//2)*144)); storefront(i); end()

def floor(x,y,w,h):
    box(x,y,w,h,"#877266","#403342",2)
    for n in range(1,12): line(x,y+n*h/12,x+w,y+n*h/12,"#59494a",.85)
    for n in range(1,5): line(x+n*w/5,y,x+n*w/5,y+h,"#675358",.75)

def tatami(x,y,w,h):
    box(x,y,w,h,"#b8a37c","#51414a",1.3)
    for j in range(4): line(x+1,y+2+j*(h-4)/4,x+w-1,y+2+j*(h-4)/4,"#a79470",.55)

def table(x,y):
    ellipse(x+19,y+14,21,7,"#685654")
    box(x,y,39,18,"#785340","#392d2e",1.4,3)
    ellipse(x+15,y+8,6,4,"#c1a489")
    ellipse(x+15,y+8,4,2.3,"#876448")
    ellipse(x+24,y+8,3,2.6,"#d5bc93")
    box(x+29,y+6,5,5,"#514850","#292832",.8,1)

def barrel(x,y):
    box(x-4,y-10,8,12,"#8e6b50","#493732",1.4,2)
    ellipse(x,y-10,4.5,2.2,"#a08a6c")
    for a in (y-7,y-1):line(x-4,a,x+4,a,"#45383a",.9)

def compound_base():
    ellipse(195,208,166,16,"#273637")
    box(31,181,328,28,"#595450","#332a34",2,1)
    for i in range(16): line(35+i*20,185,38+i*20,206,"#79716a",.66)
    floor(44,77,302,110)
    box(37,146,316,37,"#816252","#3a2e35",1.6)
    for i in range(1,37): line(37+i*8.7,147,37+i*8.7,184,"#5f4750",.7)
    # Three legible rooms: tatami sitting room, supply corridor, and workshop/kitchen.
    for row in range(2):
        for col in range(2): tatami(57+col*46,87+row*25,45,24)
    table(77,101)
    box(123,121,15,3,"#ddaa70","#593e36",.7,1)
    box(125,114,10,5,"#bf7f65","#593e36",.7,1)
    for i in range(2):
        box(154+i*13,92,11,13,"#765941","#504041",.7,1)
        line(154+i*13,98,165+i*13,98,"#c89c6a",.8)
    shoji(152,130,44,12,"#a48b6b",5,2)
    for x in [214,247,280,313]:
        box(x,91,22,22,"#665252","#403438",1)
        box(x+2,93,18,4,"#b08063")
        ellipse(x+10,103,6,3,"#8f7670")
    box(225,122,100,10,"#6c4f42","#3b2c2f",1.1)
    for i in range(6): line(228+i*15,124,231+i*15,129,"#b6946a",.7)
    for i in range(3): barrel(293+i*16,149)
    # Low rails and illuminated front shoji.
    for a,b in [(42,151),(198,349)]:
        line(a,146,b,146,"#372b2e",2.1)
    for x in [41,147,203,349]:
        line(x,80 if x in [41,349] else 84,x,184,"#3d2b30",2.6)
    for x in [52,100,208,256,304]:
        shoji(x,153,35,23,"#efca95",5,3)
    shoji(162,151,29,34,"#f5d396",3,5)
    for x in [91,146,198,297,345]: lantern(x,152)
    for i in range(3): box(157-i*4,184+i*5,39+i*8,4,"#968075","#3f3740",.8)
    for x in [40,349]:
        box(x-5,181,11,9,"#514638","#372c34",1.2)
        ellipse(x,180,7,3,"#857c61")
        for i in range(5): ellipse(x+i*2-4,176+(i%2)*2,3,3.6,"#798568")

def compound_roof():
    tiled_roof(25,362,150,51,"#394b56","#667380")
    tiled_roof(72,315,99,24,"#4a5861","#889196")
    poly([(25,150),(32,153),(99,151),(72,138),(44,107)],"#354451","#242832",1.5)
    poly([(290,151),(354,153),(362,150),(340,107),(317,139)],"#3d4c57","#252832",1.5)
    for x in [83,116,156,198,238,276,305]:
        line(x,123,x-2,143,"#566171",1.0)

def village_rooms():
    for i in range(4):
        group(((i%2)*192,(i//2)*144))
        ellipse(94,130,82,10,"#273438")
        floor(25,55,143,72)
        line(24,54,169,54,"#493a41",4)
        line(25,54,25,126,"#46383c",2.5)
        line(168,54,168,126,"#46383c",2.5)
        box(27,119,139,8,"#746b5f","#342d37",1.2)
        if i==0:
            for y in (62,82):
                tatami(35,y,31,18)
                tatami(68,y,30,18)
            table(51,79)
            shoji(124,70,30,33,"#d5bd8c",4,4)
            box(113,91,5,13,"#804e43","#392c31",.7,1)
        elif i==1:
            for x in [41,62,123,142]:
                for y in [69,96]:
                    box(x,y,14,17,"#8f6a4f","#473b39",1.4,2)
                    line(x+2,y+4,x+12,y+13,"#b68e68",.8)
            for y in [86,103]: barrel(101,y)
        elif i==2:
            for x in [42,58]:
                box(x,66,14,34,"#7f665d","#493940",1.1,3)
                box(x+2,68,10,7,"#c4af9b",rx=2)
                box(x+2,77,10,19,"#9d7e74",rx=2)
            floor(103,64,48,29)
            for x in [108,134]: box(x,67,11,20,"#625459","#3a3440",1.0,1)
            ellipse(125,106,13,7,"#9e886f")
        else:
            box(34,68,71,17,"#71534a","#41303a",1.5,2)
            for x in [41,58,75,92]:
                ellipse(x,76,5,3,"#d1bd96")
                ellipse(x,76,3,1.6,"#a08a6a")
                ellipse(x,91,5,4,"#624844")
            for x in [122,141]:
                box(x,64,12,36,"#735a50","#3e3038",1.1)
                for y in [71,80,89]: ellipse(x+6,y,3,2,"#bb9975")
        for x in [37,159]: lantern(x,61)
        shoji(87,111,17,14,"#edc888",3,3)
        end()

def props():
    # Each cell is 96 px. 4×2 atlas, with transparent gutters.
    for n in range(8):
        group(((n%4)*96,(n//4)*96))
        if n==0:
            for i in range(7):
                box(11,23+i*8,72,7,"#886756","#4b433b",.6,1)
                for x in [14,76]:ellipse(x,26+i*8,1.2,1.0,"#393844")
            for x in [15,80]:line(x,23,x,77,"#a88962",1)
        if n==1:
            ellipse(48,52,37,24,"#52514f")
            ellipse(48,50,33,21,"#83908d")
            ellipse(48,50,29,17,"#405d68")
            ellipse(41,51,15,8,"#527279")
            line(34,47,57,46,"#7c9d9a",1.2)
            line(46,55,65,54,"#68989e",1.0)
            for i in range(10):
                a= i/10*6.2832
                from math import cos,sin
                ellipse(48+cos(a)*33,51+sin(a)*20,4.8,3.5,"#aa9c88")
            for x,y in [(33,49),(54,55),(61,45)]:
                ellipse(x,y,4,2,"#85966e")
                ellipse(x+1,y-1,2,1.5,"#cfb5a6")
        if n==2:
            box(11,28,74,39,"#6d5446","#302b30",1.8,3)
            box(16,32,64,31,"#504c39")
            for y in [39,47,54]:
                for x in range(22,78,9):
                    ellipse(x,y,3.9,2.4,"#7d8a5c")
                    ellipse(x+2,y-1,2.2,1.8,"#a3a373")
            for x in [13,81]: line(x,30,x,64,"#b18b64",1.0)
        if n==3:
            for x,y in [(20,73),(34,74),(68,70),(75,71)]:ellipse(x,y,12,3,"#2d3435")
            for x in [20,35,66,75]:
                box(x-7,51-(x%2)*4,14,16,"#795745","#443036",1,2)
                ellipse(x,51-(x%2)*4,7,3,"#a58262")
                for j in range(5):
                    ellipse(x+(j-2)*2,44-(j%2)*3,3.8,4.2,["#73856c","#8d9775"][j%2])
        if n==4:
            for x,h in [(28,23),(48,30),(67,25)]:
                box(x-8,67-h,16,h,"#725344","#332f37",1.7,3)
                ellipse(x,67-h,8,4,"#a2876f")
                line(x-7,60-h+11,x+7,60-h+11,"#44333a",1.3)
                line(x-7,60-h+17,x+7,60-h+17,"#44333a",1.3)
        if n==5:
            for pa,pb in [(24,69),(72,69)]:
                box(pa-2,37,5,39,"#5a4545","#372f38",1)
                lantern(pa,49)
            line(22,42,75,39,"#544048",1.4)
            poly([(31,42),(60,42),(60,58),(55,56),(52,59),(48,56),(44,58),(41,56),(37,58),(31,56)],"#86605e","#372e36",.9)
        if n==6:
            ellipse(46,66,29,6,"#34413d")
            line(45,66,46,36,"#66564a",3.5)
            for j in range(3):
                poly([(17+j*5,49-j*9),(46,27-j*9),(76-j*5,49-j*9),(55,47-j*9)],["#3d5454","#4a6760","#5d7467"][j],"#344342",.8)
        if n==7:
            for i in range(5):
                theta=(i-2)*4
                poly([(17+i*11,58+theta),(20+i*11,51+theta),(31+i*11,51+theta),(38+i*11,55+theta),(34+i*11,62+theta),(20+i*11,64+theta)],["#7e8074","#939285","#8f877b"][i%3],"#555453",.9)
        end()

save('village_facades',384,288,house_atlas)
save('village_rooms',384,288,village_rooms)
save('compound_rooms',390,226,compound_base)
save('compound_roof',390,226,compound_roof)
save('courtyard_props',384,192,props)
