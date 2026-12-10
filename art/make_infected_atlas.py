"""Generate Nightfall's original directional infected atlas (stdlib only; rasterize SVG with Inkscape at native size for runtime)."""
from math import cos,sin,pi
from pathlib import Path

SIZE=72
COLS=13
PALETTES=(
    ("#5b726a","#394d52","#94aea0","#8da68a","#b8c6a1","#d5c286","#263f45"),
    ("#69565f","#3d364e","#ae8391","#b19a83","#d4b399","#e0876d","#414057"),
    ("#795f46","#443a39","#cf9d66","#968577","#ba9d80","#f1b562","#513d3c"),
)

def psvg(points,fill,stroke="none",width=1):
    xy=" ".join(f"{a:.2f},{b:.2f}" for a,b in points)
    return f'<polygon points="{xy}" fill="{fill}" stroke="{stroke}" stroke-width="{width}" stroke-linejoin="round"/>'
def line(points,stroke,width,alpha=1):
    xy=" ".join(f"{a:.2f},{b:.2f}" for a,b in points)
    return f'<polyline points="{xy}" fill="none" stroke="{stroke}" stroke-width="{width}" stroke-opacity="{alpha}" stroke-linecap="round" stroke-linejoin="round"/>'
def rect(x,y,w,h,fill):
    return f'<rect x="{x:.2f}" y="{y:.2f}" width="{w:.2f}" height="{h:.2f}" fill="{fill}"/>'
def ellipse(x,y,rx,ry,fill):
    return f'<ellipse cx="{x:.2f}" cy="{y:.2f}" rx="{rx:.2f}" ry="{ry:.2f}" fill="{fill}"/>'

def render(kind,frame):
    main,shade,trim,skin,pale,eye,pants=PALETTES[kind]
    gait=frame in range(1,7)
    attack=frame in range(7,10)
    dead=frame>=10
    cycle=(frame-1)*pi/3 if gait else 0.
    roll = [0,0,0,0,0,0,0,0,-4,-2,17,58,81][frame]
    wide=[1.,.79,1.40][kind]
    stride=[6.5,11.4,4.8][kind]
    lift=[3.7,7.2,2.5][kind]
    drive=sin(cycle)*stride if gait else 0.
    bounce=(.8 if kind != 1 else 2.1)*cos(cycle*2) if gait else 0.
    lurch=[0,1,5][frame-7] if attack else 0
    if attack and frame==8: lurch=11
    # Walker has sagging shoulders, runner leads with the skull, and brute has a compact neck.
    lean=[4.5,9.,1.][kind]+lurch*.47
    shoulder=34+bounce-[0,1,5][kind]
    hip=47+bounce
    head_x=36+lean
    head_y=shoulder-[8.0,9.0,3.4][kind]
    hx=34+lean*.54
    outline="#211d29"
    body=[]
    for j in (0,1):
        q=-1 if j==0 else 1
        x=35+q*4*wide
        dx=drive*q
        # Trailing foot drags on walker. Runners distinctly lift rear knees.
        fy=63-max(0,cos(cycle+pi*j)) * lift if gait else 62+q
        if kind==0 and j==0: fy+=1.1
        foot=(x+dx+lean*.09,fy)
        knee=(x+dx*.54+2.0+max(0,cos(cycle+pi*j))*(1.5 if gait else 0),54+bounce*.45)
        paths=[(x,hip-1),knee,foot,(foot[0]+4.2*wide,foot[1])]
        body.append(line(paths,outline,8.1*wide if kind==2 else 7.2*wide))
        body.append(line(paths,pants if j else shade,5.6*wide if kind==2 else 4.8*wide))
        body.append(line([knee,(knee[0]+(foot[0]-knee[0])*.64,knee[1]+(foot[1]-knee[1])*.63)],trim,.8,.58))
        body.append(line([foot,(foot[0]+4.6*wide,foot[1]-.6)],outline,3.7*wide))
    # Far arm, with walker reaching and runner pumping; brute swings a low, heavy fist.
    arm_s=[8.,1.,4.][kind]
    arm_x=37+lean+arm_s-lurch*.13
    arm_y=shoulder+9.+[1,1,4][kind]-lurch*.19
    far_wrist=(arm_x+sin(cycle)*3.8+(lurch*.57),arm_y+2.4)
    far=[(hx+4*wide,shoulder),((hx+far_wrist[0])*.53,shoulder+5),far_wrist]
    body.append(line(far,outline,7.4*wide))
    body.append(line(far[:2],shade,5.2*wide))
    body.append(line(far[1:],skin,3.6*wide))
    body.append(ellipse(far_wrist[0],far_wrist[1],3.1*wide,2.4*wide,skin))
    body.append(psvg([(hx-9*wide,shoulder-2),(hx+7*wide,shoulder-5),(hx+10*wide,shoulder+3),(hx+7*wide,hip-1),(hx+3*wide,hip+1),(hx+1*wide,hip-1),(hx-4*wide,hip+2),(hx-8*wide,hip-1)],main,outline,1.5))
    body.append(psvg([(hx-9*wide,shoulder-2),(hx-3*wide,shoulder),(hx-2*wide,hip-1),(hx-4*wide,hip+2),(hx-8*wide,hip-1)],shade))
    body.append(line([(hx-7*wide,shoulder-3),(hx+4*wide,shoulder-4.1),(hx+8*wide,shoulder-.7)],trim,1.45,.86))
    body.append(line([(hx-7*wide,hip-4),(hx+4*wide,hip-1)],outline,1.4,.84))
    if kind==0:
        body.append(psvg([(hx-1,shoulder-2),(hx+6,shoulder-3),(hx+1,shoulder+6),(hx-4,shoulder+3)],"#d2c7ab"))
        body.append(line([(hx+2,shoulder+.5),(hx+.2,shoulder+8),(hx+2.2,shoulder+10.4)],"#594c55",1.35))
        body.append(rect(hx+3.5,shoulder+5.2,3.1,2.5,"#b4c4aa"))
    if kind==1:
        body.append(line([(hx-5.2,shoulder+.3),(hx-3,hip-1.6)],"#cba3b4",1.0,.9))
        body.append(line([(hx+1.0,shoulder-.2),(hx+3.5,shoulder+4.6),(hx+3.4,hip-2.6)],"#d1a17b",1.1,.84))
        if gait or attack:
            body.append(psvg([(hx-4,shoulder-3),(hx-15,shoulder-1.5+sin(cycle)),(hx-11,shoulder+1.7),(hx-.4,shoulder)],"#a75456",outline,.65))
    if kind==2:
        body.append(psvg([(hx-12,shoulder-4),(hx-3,shoulder-6),(hx-1,shoulder+1),(hx-10,shoulder+6)],"#aa805b",outline,1.05))
        body.append(psvg([(hx+3,shoulder-6),(hx+12,shoulder-7),(hx+15,shoulder-1),(hx+9,shoulder+4),(hx+2,shoulder+1)],"#9b7959",outline,1.0))
        for v in range(3): body.append(line([(hx-4+v,shoulder+4+v*2.2),(hx+6+v,shoulder+5+v*2.2)],trim,1.2,.68))
        body.append(line([(hx-8,shoulder-.5),(hx+6,hip-1)],"#382d31",1.9))
    # Near arm and exposed knuckles.
    arm_dx=[4.5,8.5,5.9][kind]*sin(cycle+.33) if gait else 0.
    wrist=(hx+[10.,5.,7.][kind]+lurch*.82+arm_dx,shoulder+[11.,13.,17.][kind]-lurch*.24)
    elbow=(hx+[-7.2,-4.7,-12.][kind]+lurch*.42+arm_dx*.3,shoulder+[7.,5.,8.][kind])
    near=[(hx-5.5*wide,shoulder-.7),elbow,wrist]
    body.append(line(near,outline,8.2*wide))
    body.append(line(near[:2],main,5.9*wide))
    body.append(line([elbow,(wrist[0]-2.,wrist[1]-1.3)],skin,4.65*wide))
    body.append(ellipse(wrist[0],wrist[1],3.2*wide,2.5*wide,skin))
    body.append(line([(wrist[0]+.5,wrist[1]-.5),(wrist[0]+3.2*wide,wrist[1]+.2)],pale,.85,.75))
    # Jaw, eye socket, flattened hair and the head's pale rim.
    fw=[1.,.84,1.10][kind]
    body.append(psvg([(head_x-6*fw,head_y-4),(head_x-2*fw,head_y-8),(head_x+4*fw,head_y-7),(head_x+6*fw,head_y-3),(head_x+8*fw,head_y+.4),(head_x+6*fw,head_y+2.2),(head_x+4*fw,head_y+6),(head_x-2*fw,head_y+5.5),(head_x-5*fw,head_y+2)],skin,outline,1.6))
    body.append(psvg([(head_x-6*fw,head_y-3),(head_x-2*fw,head_y-8),(head_x+5*fw,head_y-7),(head_x+6*fw,head_y-4),(head_x+1*fw,head_y-4),(head_x-1*fw,head_y),(head_x-4*fw,head_y+2)],"#3b3841"))
    body.append(line([(head_x+1*fw,head_y-4.1),(head_x+5*fw,head_y-3.7),(head_x+6*fw,head_y-1)],pale,1.15))
    body.append(line([(head_x+2*fw,head_y+.2),(head_x+5.3*fw,head_y)],outline,2.3))
    body.append(ellipse(head_x+5*fw,head_y-.2,1.04,.69,eye))
    body.append(line([(head_x+2,head_y+3.6),(head_x+5*fw,head_y+3.1)],outline,1.25))
    if kind==2:
        body.append(line([(head_x-5,head_y-3),(head_x+5,head_y-3)],trim,1.4))
    # The falling pose pitches into the floor; leave room to stay inside its atlas cell.
    trans=f'translate(7,-28) rotate({roll},35,62)' if dead else 'translate(0,0)'
    if frame==10: trans='translate(5,-6) rotate(17,35,62)'
    if frame==11: trans='translate(-4,-22) rotate(57,28,55)'
    if frame==12: trans='translate(-4,-21) rotate(81,28,55)'
    return f'<g transform="{trans}">'+''.join(body)+'</g>'

header=f'<svg xmlns="http://www.w3.org/2000/svg" width="{COLS*SIZE}" height="{3*SIZE}" viewBox="0 0 {COLS*SIZE} {3*SIZE}">'
content=[header]
for kind in range(3):
    for frame in range(COLS):
        content.append(f'<g transform="translate({frame*SIZE},{kind*SIZE})">'+render(kind,frame)+'</g>')
content.append('</svg>')
Path("assets/infected/infected_atlas.svg").write_text(''.join(content)+'\n')
