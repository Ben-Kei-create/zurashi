"""Render original ZURASHI-style two/three-ink material stones.
Dependencies: numpy, Pillow. Usage: python render_piece_skins.py <Assets.xcassets>.
The default InkBlack/InkWhite assets are not changed. The new sprites share
their flat paper/ink faces, thick keyline, cylinder silhouette and dot print.
"""
import sys,json
from pathlib import Path
import numpy as np
from PIL import Image,ImageDraw,ImageFont

W,H,S=384,304,3
yy,xx=np.mgrid[0:H*S,0:W*S].astype(np.float32)/S
X=(xx-192)/182
Y=(yy-108)/95
root=np.sqrt(np.maximum(0,1-X*X))
r=np.sqrt(X*X+Y*Y)
front=108+95*root
depth=88
u=(np.arcsin(np.clip(X,-1,1))+np.pi/2)/np.pi
v=(yy-front)/depth
def color(h):
    return np.array([int(h[i:i+2],16) for i in (0,2,4)],np.float32)
INK=color("27130F")
PAPER=color("F9E7C5")
PALE=color("F2D8B0")
def mix(a,b,t):
    return np.asarray(a)+(np.asarray(b)-np.asarray(a))*np.clip(t,0,1)[...,None]
def write_mask(a,mask,c):
    a[mask]=np.broadcast_to(c,a.shape)[mask]
# Ink grain is fixed in pixel space, not glossy lighting or smooth gradients.
rng=np.random.default_rng(20270101)
grain=np.repeat(np.repeat(rng.normal(0,1.0,(H,W)),S,axis=0),S,axis=1).astype(np.float32)
fine=rng.normal(0,1.0,xx.shape).astype(np.float32)
rough=.32*np.sin(xx*.47+yy*.12)+.24*np.sin(yy*.68-xx*.15)+.13*grain
top = r<1+rough*.004
body = (np.abs(X)<=1+rough*.002)&(yy>=108-95*root)&(yy<=front+depth+rough*1.0)
body |= top
def dots(x,y,step=8.2):
    # 45-degree original-comic screen, rather than smooth shading.
    a=(x+y)/np.sqrt(2); b=(y-x)/np.sqrt(2)
    return ((a+step/2)%step-step/2)**2+((b+step/2)%step-step/2)**2
dot=dots(xx,yy)
def screen(radius):
    return dot < np.maximum(0,radius+rough*.35)**2
def irregular_cells(x,y,seed=41):
    rng=np.random.default_rng(seed)
    m=np.full(x.shape,np.inf,np.float32); n=m.copy(); owner=np.zeros(x.shape,np.int16)
    for j in range(21):
        px=(j%7+rng.uniform(.04,.96))/7; py=(j//7+rng.uniform(.02,.98))/3
        d=((x-px)*2.5)**2+(y-py)**2
        win=d<m
        n=np.where(win,m,np.minimum(n,d));m=np.where(win,d,m)
        owner=np.where(win,j,owner)
    return owner, np.sqrt(n)-np.sqrt(m)
def art(style,black):
    # Complementary poster inks used throughout the game: vermilion,
    # old gold, indigo, rust, blue-green. No chrome/specular simulation.
    palette={"Obsidian":"F23B19","Metal":"EAA32A","Ceramic":"236B96",
             "Wood":"E96B27","Crystal":"239F9E",
             "Raijin":"EF3D19","Fujin":"45AE9C","Ryurin":"238754","Gesshoku":"7255A0","Fuji":"236B96"}
    spot=color(palette[style])
    side=np.broadcast_to(spot,(*xx.shape,3)).copy()
    if style=="Obsidian":
        owner,gap=irregular_cells(u,v)
        solid=(owner%5==0)|(owner%5==2)
        side=mix(side,INK,solid*.93)
        # angular shards have bold ink fractures, red lines over darkest facets;
        # on midtones the same fracture is dark.
        seam=gap<.021+rough*.006
        side=mix(side,INK,seam & ~solid)
        side=mix(side,spot,seam & solid)
        hatched=((xx*.72+yy*1.1)%9<2.3)&(owner%5==3)
        side=mix(side,INK,hatched)
    elif style=="Metal":
        # Engraved diamond/knurl pattern. Thick dark grooves; sparse highlights
        # are exposed paper ink rather than metallic glare.
        a=np.abs((u*19+v*3.3+.5)%1-.5)
        b=np.abs((u*19-v*3.3+.5)%1-.5)
        m=np.minimum(a,b)
        side=mix(side,INK,m<.087+rough*.022)
        side=mix(side,INK,((v<.065)|(v>.91)))
        side=mix(side,PAPER,((v>=.075)&(v<.106)|((v>.83)&(v<.865)))*.87)
    elif style=="Ceramic":
        # Hand-printed seigaiha on buff stoneware, with bold indigo ink.
        side=np.broadcast_to(PAPER,side.shape).copy()
        side=mix(side,spot,np.ones_like(u)*.95)
        for row in range(3):
            dy=(v-row*.36-.28)/.46
            dx=((u*7.4+row*.5+.5)%1-.5)/.64
            rad=np.sqrt(dx*dx+dy*dy)
            arc=(dy<0)&((np.abs(rad-.43)<.060)|(np.abs(rad-.67)<.058)|(np.abs(rad-.92)<.06))
            side=mix(side,PAPER,arc)
        side=mix(side,INK,(v<.065)|(v>.93))
        side=mix(side,PAPER,((v>.08)&(v<.106))|((v>.89)&(v<.92)))
    elif style=="Wood":
        # Carved flowing relief-print wood grain, not glossy timber shading.
        band=v*8+np.sin(u*13)*.46+np.sin(u*35+.7)*.21+np.sin(u*5+v*3)*.4
        m=(band+.5)%1-.5
        side=mix(side,INK,np.abs(m)<.12+rough*.016)
        side=mix(side,color("9B341D"),(m>.16)&(m<.34))
        side=mix(side,INK,(v<.055)|(v>.93))
    elif style=="Raijin":
        # Lightning in a sharp manga speed-line print, black silhouette and
        # mustard paper flashes against the signature vermilion.
        z=((u*4.8+.5)%1-.5)
        center=np.interp(np.clip(v,0,1),[0,.28,.32,.53,.56,1],[-.18,.08,-.06,.20,.03,-.19])
        width=np.interp(np.clip(v,0,1),[0,.45,.88,1],[.18,.115,.035,.005])
        bolt=np.abs(z-center)<width
        halo=np.abs(z-center)<width+.055
        side=mix(side,INK,halo)
        side=mix(side,color("FFD56B"),bolt)
        speed=((xx*.65+yy*1.28)%10<2.6)&~halo
        side=mix(side,INK,speed)
        side=mix(side,INK,v>.91)
    elif style=="Fujin":
        # Wind-god's curling gusts, a companion to Raijin's angular bolts.
        # Repeated broad spiral ribbons in cream ink with dark outlines.
        vx=((u*3.65+.5)%1-.5)/.47
        vy=(v-.51)/.49
        rr=np.sqrt(vx*vx+vy*vy)
        angle=np.arctan2(vy,vx)
        phase=(rr*1.45+angle/(2*np.pi)+.5)%1-.5
        ribbon=(np.abs(phase)<.12)&(rr<1.09)
        outline=(np.abs(phase)<.18)&(rr<1.12)
        swoosh=(np.abs(((v*5+np.sin(u*13.5)*.56)+.5)%1-.5)<.105)&(rr>1.04)
        side=mix(side,INK,swoosh|outline)
        side=mix(side,PAPER,ribbon)
        # Small broken speedlines give the curl a gust rather than a shell feel.
        side=mix(side,INK,((xx*.38-yy*1.05)%9<2.5)&(rr>1.05)&(v>.52))
        side=mix(side,INK,(v<.045)|(v>.94))
    elif style=="Ryurin":
        # Interlocking, pointed dragon scales cut from saturated jade ink.
        # Gold/cream outlines remain readable at the smallest board size.
        for row in range(3):
            dy=(v-row*.33)/.47
            dx=np.abs(((u*7.5+(row%2)*.5+.5)%1-.5))
            scale=(dy>=-.12)&(dy<=1.0)&(dx<.51*(1-np.clip(dy,0,1)**1.55))
            inner=(dy>=-.11)&(dy<=.9)&(dx<.42*(1-np.clip(dy,0,1)**1.55))
            side=mix(side,color("EAC76D"),scale)
            side=mix(side,INK,inner)
            hatching=(((xx*.69-yy*1.23)%9)<3.0)&inner&(dx<.34)
            side=mix(side,spot,hatching)
        side=mix(side,INK,(v<.045)|(v>.93))
    elif style=="Fuji":
        # One panoramic woodblock Fuji: vermilion sun, bold ivory snow line,
        # dark indigo mountain and flowing water. Broad forms survive at 48px.
        side=np.broadcast_to(color("78B4C5"),side.shape).copy()
        side=mix(side,color("153A55"),screen(1.4))
        sun=((xx-306)/25)**2+((yy-204)/25)**2<1
        side=mix(side,color("F44425"),sun)
        # Project the landmark in screen space to keep its iconic triangular
        # silhouette despite the curvature of the stone's side wall.
        dv=np.clip((yy-205)/62,0,1)
        width=3+145*np.power(dv,1.05)
        offset=np.abs(xx-188)
        silhouette=(yy>204)&(offset<width)&(yy<280)
        inside=(yy>207)&(offset<width-3)&(yy<280)
        side=mix(side,INK,silhouette)
        side=mix(side,color("214B72"),inside)
        jag=234+3*np.cos((xx-188)*.21)+2*np.sin((xx-188)*.49)
        snow=inside&(yy<jag)
        side=mix(side,PAPER,snow)
        ridge=(np.abs(xx-188+(yy-205)*.8)<1.4)|(np.abs(xx-188-(yy-205)*.95)<1.4)
        side=mix(side,INK,inside&~snow&ridge)
        waves=v*11+.45*np.sin(u*19)+.22*np.sin(u*37+v*4)
        foam=(yy>264)&(np.abs((waves+.5)%1-.5)<.13)
        side=mix(side,INK,yy>264)
        side=mix(side,color("70B2C6"),foam)
        side=mix(side,PAPER,foam&(yy<273))
    elif style=="Gesshoku":
        # Eclipse medallions and engraved corona, violet two-ink print.
        a=((u*4.35+.5)%1-.5)/.48
        b=(v-.48)/.49
        rad=np.sqrt(a*a+b*b)
        rings=(np.abs(rad-.68)<.034)|(np.abs(rad-.94)<.025)
        rays=(np.sin(np.arctan2(b,a)*12)>0.72)&(rad>.67)&(rad<.99)
        side=mix(side,INK,(rad<.57)|(rad>1))
        side=mix(side,color("F8CF80"),rings|rays)
        # Imperfect crescent cut out of the dark center.
        moon=np.sqrt((a+.16)**2+(b+.07)**2)
        crescent=(rad<.51)&(moon>.45)&(a>.01)
        side=mix(side,PAPER,crescent)
        side=mix(side,INK,v>.94)
    else:
        # Solid angular planes plus etched triangular hatching.
        z=u*7; i=np.floor(z).astype(int); f=z-i
        h=v*2+.14*np.sin(i*2.2); j=np.floor(h).astype(int); k=h-j
        t=(f+k>1)
        q=(i*3+j*2+t)%5
        side=mix(side,INK,(q==0)|(q==3))
        side=mix(side,color("8CD6C4"),q==1)
        edge=np.minimum(np.minimum(np.abs(f),np.abs(k)),np.abs(f+k-1)*.7)
        side=mix(side,INK,(edge<.028)&(q!=0)&(q!=3))
        side=mix(side,spot,(edge<.028)&((q==0)|(q==3)))
        side=mix(side,INK,((xx*.74-yy*.9)%9<2.4)&(q==4))
    # Original has two tone ink: bold side motif, coarse dots toward shadow,
    # and a dark lower lip. Keep each material's specific motif legible.
    shadow_radius=np.clip(.5+2.5*np.maximum(v-.45,0)+2.7*np.maximum(u-.60,0),0,3.35)
    side=mix(side,INK,screen(shadow_radius)&(v>.25))
    side=mix(side,INK,v>.94+rough*.005)
    side=mix(side,INK,np.abs(X)>.984+rough*.002)
    side+=grain[...,None]*3.4+fine[...,None]*1.2
    rgb=np.zeros((*xx.shape,3),np.float32)
    write_mask(rgb,body,side)
    # Thick flat accent border: same visual weight as original stone.
    rim=np.broadcast_to(spot,rgb.shape).copy()
    rim+=grain[...,None]*4.5+fine[...,None]*1.7
    # Occasional tiny under-ink pinholes in the print, not a smooth reflective rim.
    write_mask(rim,(grain<-2.2)&(fine<.2),mix(spot,PAPER,np.ones_like(u)*.34))
    write_mask(rgb,top,rim)
    faceMask=r<.928+rough*.004
    face=np.broadcast_to(INK if black else PAPER,rgb.shape).copy()
    # Extremely restrained face texture, like the default ink face. Black/white
    # stays dominant; all meaningful material pattern is on the circumference.
    wash=(.45*np.sin(xx*.06+yy*.043)+.35*np.sin(xx*.031-yy*.061)+grain*.75+fine*.25)
    face+=wash[...,None]*(2.0 if black else 3.5)
    if style=="Obsidian":
        _,gap=irregular_cells(np.clip((X+1)/2,0,1),np.clip((Y+1)/2,0,1),seed=66)
        face+=np.where(gap<.012,4.5 if black else -5.0,0)[...,None]
    elif style=="Metal":
        etched=(np.abs((r*17+.5)%1-.5)<.05)
        face+=np.where(etched,2.6 if black else -3.8,0)[...,None]
    elif style=="Wood":
        etched=(np.abs(((Y*10+np.sin(X*6)*.25)+.5)%1-.5)<.05)
        face+=np.where(etched,3.2 if black else -4.8,0)[...,None]
    elif style=="Crystal":
        etched=(np.abs(((X+Y)*3+.5)%1-.5)<.014)&(r<.87)
        face+=np.where(etched,3.0 if black else -4.0,0)[...,None]
    elif style in ("Raijin","Fujin","Ryurin","Gesshoku","Fuji"):
        # A faint, printed emblem on the otherwise standard flat face.
        # Dark/white contrast stays dominant instead of adding a shiny effect.
        if style=="Raijin":
            axis=np.interp(np.clip(Y,-.52,.52),[-.52,-.10,-.08,.20,.22,.52],[-.08,.17,-.045,.19,-.05,-.20])
            emblem=(np.abs(Y)<.52)&(np.abs(X-axis)<.065)
        elif style=="Fujin":
            radial=np.sqrt(X*X+(Y*.9)**2)
            angle=np.arctan2(Y*.9,X)
            emblem=(np.abs((radial*1.65+angle/(2*np.pi)+.5)%1-.5)<.023)&(radial<.49)
        elif style=="Ryurin":
            emblem=(np.abs(np.abs(X)*1.5+np.abs(Y)*.72-.42)<.027)
        elif style=="Fuji":
            emblem=(np.abs(np.abs(X)-(.06+.62*np.clip(Y+.32,0,.7)))<.022)&(Y>-.32)&(Y<.37)
            emblem |= (np.abs(Y-.37)<.015)&(np.abs(X)<.49)
        else:
            emblem=(np.abs(np.sqrt(X*X+(Y*.9)**2)-.34)<.025)|(np.abs(np.sqrt((X+.10)**2+((Y+.08)*.9)**2)-.26)<.018)
        face+=np.where(emblem,7.0 if black else -10.0,0)[...,None]
    write_mask(rgb,faceMask,face)
    # Small bit of contour ink at the extreme edge; keep paper/ink boundary crisp.
    write_mask(rgb,top&(r>1+rough*.004-.009),INK)
    rgba=np.dstack((np.clip(rgb,0,255).astype(np.uint8),(body*255).astype(np.uint8)))
    im=Image.fromarray(rgba,"RGBA").resize((W,H),Image.Resampling.LANCZOS)
    px=np.asarray(im).copy();px[px[:,:,3]==0,:3]=0
    return Image.fromarray(px,"RGBA")

def main():
    target=Path(sys.argv[1]);target.mkdir(parents=True,exist_ok=True)
    styles=["Obsidian","Metal","Ceramic","Wood","Crystal","Raijin","Fujin","Ryurin","Fuji","Gesshoku"]
    if "--secret-only" in sys.argv: styles=styles[-5:]
    if "--fuji-only" in sys.argv: styles=["Fuji"]
    if "--fujin-only" in sys.argv: styles=["Fujin"]
    for style in styles:
        for black in [True,False]:
            folder=target/f"Mission{style}{'Black' if black else 'White'}.imageset";folder.mkdir(exist_ok=True)
            im=art(style,black);im.save(folder/"piece.png",optimize=True)
            (folder/"Contents.json").write_text(json.dumps({"images":[{"filename":"piece.png","idiom":"universal","scale":"1x"}],"info":{"author":"xcode","version":1}},separators=(",",":"))+"\n")
    # Optional print-size review against the untouched defaults.
    original=next((Path(arg) for arg in sys.argv[2:] if not arg.startswith("--")),None)
    names=(["Default"] if original else [])+styles
    sheet=Image.new("RGB",(200*len(names),520),"#3b2723")
    draw=ImageDraw.Draw(sheet);font=ImageFont.truetype("DejaVuSans.ttf",17)
    for i,n in enumerate(names):
        x=200*i
        draw.text((x+14,12),n,font=font,fill="#ffe9ca")
        for j,mark in enumerate(["Black","White"]):
            path=(original/f"Ink{mark}.imageset/piece.png") if n=="Default" else (target/f"Mission{n}{mark}.imageset/piece.png")
            im=Image.open(path).convert("RGBA")
            large=im.resize((182,145),Image.Resampling.LANCZOS)
            sheet.paste(large,(x+9,40+j*165),large)
            tiny=im.resize((48,40),Image.Resampling.LANCZOS)
            sheet.paste(tiny,(x+76,395+j*52),tiny)
    draw.text((14,367),"48 px on-board comparison",font=font,fill="#ffe9ca")
    sheet.save(target.parent/"print-piece-preview.png")
if __name__=="__main__": main()
