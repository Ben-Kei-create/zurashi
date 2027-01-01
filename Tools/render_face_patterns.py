"""Original screen-print face stamps for ZURASHI.
python render_face_patterns.py <Assets.xcassets>
No stamp is baked into the default face; each is transparent and paired by player.
"""
from pathlib import Path
import sys,json
import numpy as np
from PIL import Image,ImageDraw,ImageFont

W,H,S=384,304,3
yy,xx=np.mgrid[0:H*S,0:W*S].astype(np.float32)/S
x=(xx-192)/170; y=(yy-108)/88
r=np.sqrt(x*x+y*y)
rng=np.random.default_rng(20270101)
gr=np.repeat(np.repeat(rng.normal(0,1,(H,W)),S,axis=0),S,axis=1).astype(np.float32)
rough=.012*np.sin(xx*.55+yy*.22)+.006*np.sin(yy*.92-xx*.11)+.004*gr
dots=(((xx+yy)/1.414+3.8)%7.6-3.8)**2+(((yy-xx)/1.414+3.8)%7.6-3.8)**2
screen=lambda radius: dots < np.maximum(0,radius+.15*gr)**2

def motif(name):
    if name=="Sun":
        # Broad angled sun disk and a slashed burst, like a hand-cut print.
        a=x+.14;b=y+.03
        rr=np.sqrt(a*a+b*b);ang=np.arctan2(b,a)
        core=rr<.275+rough
        rays=(rr>.35)&(rr<(.77+.08*np.sin(ang*5)))&(np.cos(ang*10+.2)>.64+rough)
        crescent=(rr>.31)&(rr<.36)&(ang>-2.6)&(ang<.25)
        ink=core|rays|crescent
        ink &= ~((rr<.275)&(b>.03)&screen(1.4+1.55*np.clip(b/.28,0,1)))
        accent=(rr>.30)&(rr<.35)&(ang>1.25)&(ang<2.3)
    elif name=="Waves":
        # Bold overlapping woodblock waves, lower diagonal bank.
        ink=np.zeros_like(x,dtype=bool);accent=ink.copy()
        for row in range(4):
            cy=.66-row*.28
            for col in range(-3,4):
                cx=col*.45+(row%2)*.225
                dx=(x-cx)/.228;dy=(y-cy)/.26
                cr=np.sqrt(dx*dx+dy*dy)
                arcs=(dy<0)&((np.abs(cr-.53)<.09+rough)|(np.abs(cr-.94)<.09+rough))
                ink |= arcs
        clip=(y>.04-.36*x)&(y<.76)&(r<.84)
        ink &= clip
        accent=(r<.77)&(y>.49)&screen(1.5)
    elif name=="Checker":
        # A large, torn diagonal checkered strip, with dots dissolving on its edges.
        a=x*.866+y*.5; b=-x*.5+y*.866
        col=np.floor((a+.07)/.23).astype(int);row=np.floor(b/.23).astype(int)
        band=(np.abs(b+.10)<.46+rough)&(r<.85)
        ink=((row+col)%2==0)&band
        ink &= ~((np.abs(b+.1)>.34)&screen(1.8))
        accent=((row+col)%2!=0)&band&(np.abs(b+.1)>.36)&screen(1.9)
    elif name=="Swirl":
        # The carved, bold comma of a wind scroll and fast tapering tails.
        a=x+.08;b=y+.03
        rr=np.sqrt(a*a+b*b);theta=np.arctan2(b,a)
        phase=(rr*1.60+theta/(2*np.pi)+.5)%1-.5
        ink=(np.abs(phase)<(.13-.045*rr)+rough)&(rr<.73)&(rr>.06)
        tail=(np.abs(y-(.55-.28*x+.13*np.sin(3*x)))<.047+rough)&(x>-.15)&(x<.77)
        ink |= tail
        accent=(rr>.67)&(rr<.78)&(theta>-.8)&(theta<.75)&screen(2.0)
    elif name=="Fuji":
        # Full silhouette and negative snowcap, a red sun and printed water:
        # this is a miniature woodblock scene, not an outlined triangle.
        a=x+.08
        t=np.clip((y+.52)/1.0,0,1)
        width=.055+.62*t**1.1
        mountain=(y>-.52)&(y<.47)&(np.abs(a)<width+rough)
        zig=-.19+.06*np.cos(a*18)+.032*np.sin(a*51)
        snow=mountain&(y<zig)
        ink=mountain&~snow
        # Give the snow silhouette definition, and a single crest line.
        ink|=mountain&(np.abs(np.abs(a)-width)<.026)
        ink|=(y>-.51)&(y<-.46)&(np.abs(a)<.08)
        water=(y>.5)&(y<.77)&(np.abs(x)<.72)&(np.abs(((y+.025*np.sin(x*15))*13+.5)%1-.5)<.16)
        ink|=water
        solar=(x-.48)**2+(y+.42)**2<.16**2
        accent=solar & ~mountain
        # rays of stipple behind solar disc
        accent|=(((x-.48)**2+(y+.42)**2)<.22**2)&~solar&screen(1.5)&~mountain
    else:
        # Large crescent, clipped halo & small print sparks rather than a line icon.
        a=x+.10;b=y+.02
        rr=np.sqrt(a*a+b*b)
        cut=np.sqrt((a-.18)**2+(b+.10)**2)
        ink=(rr<.45)&(cut>.38)
        halo=(rr>.58)&(rr<.63)&(np.arctan2(b,a)<1.65)
        ink|=halo
        angle=np.arctan2(b,a)
        ink|=(rr>.69)&(rr<.77)&(np.cos(angle*14)>.86)
        accent=((x-.43)**2+(y+.35)**2<.09**2)|(((x-.26)**2+(y-.35)**2<.045**2))
    ink &= r<.91
    accent &= (r<.91)&~ink
    # Fine paper holes and rough edges, deliberate uneven ink rather than flat UI line art.
    base_alpha=np.where(ink,np.clip(.83+.07*gr,0.48,1),0)
    base_alpha*=np.where(gr<-2.10,.34,1)
    accent_alpha=np.where(accent,np.clip(.82+.08*gr,0.48,1),0)
    return base_alpha,accent_alpha

def make(name,black):
    alpha,accent=motif(name)
    h=alpha.shape
    rgb=np.zeros((*h,3),np.uint8)
    base=np.array([246,215,169] if black else [58,28,21],dtype=float)
    red=np.array([239,58,22],dtype=float)
    for mask,col in [(alpha>0,base),(accent>0,red)]:
        textured=np.clip(col+gr[...,None]*2.8,0,255).astype(np.uint8)
        rgb[mask]=textured[mask]
    a=np.maximum(alpha,accent)
    image=Image.fromarray(np.dstack((rgb,(a*255).astype(np.uint8))),"RGBA")
    return image.resize((W,H),Image.Resampling.LANCZOS)

def main():
    target=Path(sys.argv[1]);target.mkdir(parents=True,exist_ok=True)
    names=["Sun","Waves","Checker","Swirl","Fuji","Moon"]
    for name in names:
        for black in [True,False]:
            face="Black" if black else "White"
            folder=target/f"MissionFace{name}{face}.imageset"
            folder.mkdir(exist_ok=True)
            im=make(name,black)
            im.save(folder/"pattern.png",optimize=True)
            (folder/"Contents.json").write_text(json.dumps({"images":[{"filename":"pattern.png","idiom":"universal","scale":"1x"}],"info":{"author":"xcode","version":1}},separators=(",",":"))+"\n")
    if len(sys.argv)<3:return
    original=Path(sys.argv[2])
    sheet=Image.new("RGB",(200*7,520),"#3b2723");draw=ImageDraw.Draw(sheet)
    font=ImageFont.truetype("DejaVuSans.ttf",17)
    for i,n in enumerate(["Plain"]+names):
        x0=200*i;draw.text((x0+14,12),n,font=font,fill="#ffe9ca")
        for j,mark in enumerate(["Black","White"]):
            base=Image.open(original/f"Ink{mark}.imageset/piece.png").convert("RGBA").resize((W,H),Image.Resampling.LANCZOS)
            if n!="Plain":
                stamp=Image.open(target/f"MissionFace{n}{mark}.imageset/pattern.png")
                base=Image.alpha_composite(base,stamp)
            large=base.resize((182,145),Image.Resampling.LANCZOS)
            sheet.paste(large,(x0+9,40+j*165),large)
            tiny=base.resize((48,40),Image.Resampling.LANCZOS)
            sheet.paste(tiny,(x0+76,395+j*52),tiny)
    draw.text((14,367),"48 px on-board comparison",font=font,fill="#ffe9ca")
    sheet.save(target.parent/"face-pattern-print-preview.png")

if __name__=="__main__":main()
