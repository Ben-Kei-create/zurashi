"""Deterministic print-textured ZURASHI material sprites (Pillow + NumPy).
Usage: python render_piece_skins.py <Assets.xcassets directory>
All skins have the same silhouette, camera and black/white contrast.
"""
import sys, json
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw, ImageFont

W,H,S=384,304,3
yy,xx=np.mgrid[0:H*S,0:W*S].astype(np.float32)/S
X=(xx-192)/182
Y=(yy-108)/95
r=np.sqrt(X*X+Y*Y)
root=np.sqrt(np.maximum(0,1-X*X))
front=108+95*root
depth=88
u=(np.arcsin(np.clip(X,-1,1))+np.pi/2)/np.pi
v=(yy-front)/depth
body=(np.abs(X)<=1)&(yy>=108-95*root)&(yy<=front+depth)
top=r<=1
side=body&~top
light=np.clip(0.83+0.22*np.sin(np.pi*u)-0.14*u,0,1)
rng=np.random.default_rng(20270101)
grain=rng.normal(0,1.6,xx.shape).astype(np.float32)
paper=rng.normal(0,1.0,xx.shape).astype(np.float32)
def col(hex):
    return np.array(tuple(int(hex[i:i+2],16) for i in (0,2,4)),dtype=np.float32)
def mix(a,b,t):
    a,b=np.asarray(a),np.asarray(b)
    t=np.clip(t,0,1)
    return a+(b-a)*t[...,None]
def maskcolor(arr,mask,color):
    arr[mask]=np.broadcast_to(color,arr.shape)[mask]
def facet(uvx,uvy,colors,cols=7,rows=2):
    # Irregular triangular planes, akin to chiseled facets, on the visible rim.
    t=uvx*cols; i=np.floor(t).astype(int); f=t-i
    z=uvy*rows+0.18*np.sin(i*2.3)
    j=np.floor(z).astype(int); k=z-j
    tri=(f+k>1).astype(int)
    pal=np.array([col(c) for c in colors])
    idx=(i*11+j*7+tri*3)%len(pal)
    rgb=pal[idx].copy()
    edge=np.minimum(np.minimum(np.abs(f),np.abs(k)),np.abs(f+k-1)*.7)
    return mix(rgb,col("171622"),np.clip((.045-edge)*10,0,.48)),edge,tri
def obsidian_shards(uvx,uvy,colors,seed=71):
    # Jittered asymmetric volcanic-glass fracture planes, unlike crystal's
    # regular cut-facet geometry. Use distance to the second nearest shard
    # to draw a thin, imperfect silver fracture line.
    gen=np.random.default_rng(seed)
    first=np.full(uvx.shape,np.inf,dtype=np.float32)
    second=first.copy()
    owner=np.zeros(uvx.shape,dtype=np.int16)
    pal=np.array([col(c) for c in colors])
    for n in range(21):
        cx=(n%7+gen.uniform(.05,.95))/7
        cy=(n//7+gen.uniform(.02,.98))/3
        dist=((uvx-cx)*2.4)**2+(uvy-cy)**2
        better=dist<first
        second=np.where(better,first,np.minimum(second,dist))
        first=np.where(better,dist,first)
        owner=np.where(better,n%len(pal),owner)
    gap=np.sqrt(second)-np.sqrt(first)
    base=pal[owner]
    seam=np.clip((.022-gap)*42,0,.75)
    return mix(base,col("A6A2B8"),seam),gap

def render(style,black):
    # common black/white face identity, with material-specific bezel and wall.
    if style=="Obsidian":
        rim=col("9696A9")
        face0=col("10101B" if black else "EEE8DB"); face1=col("303142" if black else "C8C9CD")
        sidebase,edges=obsidian_shards(u,v,["14141D","29283B","47465B","69677A","24232C","838193"])
        sidebase=mix(sidebase,col("0D0B15"),np.where(v>.91,.66,0.0))
    elif style=="Metal":
        rim=col("D9B46E")
        face0=col("171C21" if black else "F1EEE5"); face1=col("444D55" if black else "BEC3C4")
        wave=.5+.5*np.cos((u*3.3+.06)*np.pi*2)
        sidebase=mix(col("725735"),col("E5CB8A"),wave*.78+.12)
        l1=np.abs((u*21+v*4.3+.5)%1-.5); l2=np.abs((u*21-v*4.3+.5)%1-.5)
        grooves=np.minimum(l1,l2)
        sidebase=mix(sidebase,col("27262A"),np.where(grooves<.105,.74,0.0))
        sidebase=mix(sidebase,col("FFF0B5"),np.where((grooves>=.105)&(grooves<.16),.7,0.0))
        for low,high,color in [(0,.07,"372C26"),(.07,.13,"EAD6A1"),(.82,.87,"EAD6A1"),(.87,.94,"795734"),(.94,1,"261E1B")]:
            sidebase=mix(sidebase,col(color),np.where((v>=low)&(v<high),.94,0.0))
    elif style=="Ceramic":
        rim=col("BEDBE7")
        face0=col("0E2036" if black else "F6EEDC"); face1=col("233D5B" if black else "DBE5DF")
        sidebase=mix(col("173B63"),col("275A87"),.5+.5*np.sin(u*np.pi))
        # Two rows of ink-blue Japanese wave arcs on light porcelain.
        for row in range(3):
            dy=(v-row*.37-.27)/.48
            dx=((u*8+row*.5+.5)%1-.5)/.59
            radius=np.sqrt(dx*dx+dy*dy)
            arc=(dy<0)&((np.abs(radius-.48)<.052)|(np.abs(radius-.72)<.052)|(np.abs(radius-.96)<.052))
            sidebase=mix(sidebase,col("E7E6D0"),arc*.92)
        sidebase=mix(sidebase,col("D4E4DF"),np.where((v<.07)|(v>.89),.98,0.0))
        sidebase=mix(sidebase,col("183653"),np.where(v>.95,.95,0.0))
    elif style=="Wood":
        rim=col("BD8957")
        face0=col("211710" if black else "F1D6A5"); face1=col("43291B" if black else "D8B377")
        bands=v*9+np.sin(u*15)*.44+np.sin(u*38+.6)*.22+np.sin(u*7+v*3)*.55
        sidebase=mix(col("4A281B"),col("C2874A"),.45+.42*np.sin(bands*2.1))
        sidebase=mix(sidebase,col("2A1B17"),np.where(np.abs((bands+.5)%1-.5)<.072,.81,0.0))
        sidebase=mix(sidebase,col("E5B36F"),np.where(np.abs((bands+.12)%1-.5)<.045,.74,0.0))
        # Dark inlaid edge grooves separated from the woodgrain.
        sidebase=mix(sidebase,col("3A2319"),np.where((v<.07)|(v>.92),.94,0.0))
        sidebase=mix(sidebase,col("D6A468"),np.where((v>=.08)&(v<.12)|((v>.85)&(v<.89)),.8,0.0))
    else:
        rim=col("8CE8EA")
        face0=col("10213C" if black else "E9FCFA"); face1=col("263F63" if black else "B5DFE7")
        sidebase,edges,tri=facet(u,v,["235E82","3A9CB4","78CED4","C0EFE8","17617F","257C9D","416793"],7,2)
        sidebase=mix(sidebase,col("E5FFFF"),np.where(edges<.035,.75,0.0))
        sidebase=mix(sidebase,col("174661"),np.where(v>.94,.83,0.0))
    # Screen-print instead of plastic gloss: consistent paper grain, definite bevel lines.
    sidebase=sidebase*(light[...,None]) + grain[...,None]*2.4
    sidebase=mix(sidebase,col("151014"),np.clip((np.abs(X)-.968)*18,0,.7))
    rgb=np.zeros((*xx.shape,3),dtype=np.float32)
    maskcolor(rgb,body,sidebase)
    # rim of identical silhouette and thickness
    rimBase=mix(rim*.68,np.minimum(rim*1.23,255),np.clip(.56-.3*X-.45*Y,0,1))
    rimBase+=grain[...,None]
    maskcolor(rgb,top,rimBase)
    inside=r<=.925
    shade=np.clip(.18-.16*X-.20*Y,0,1)
    face=mix(face0,face1,shade)
    if style=="Obsidian":
        # Low-contrast fractured polished stone on the face; strong sides do the work.
        fac,edge=obsidian_shards(np.clip((X+1)/2,0,.999),np.clip((Y+1)/2,0,.999),["252332","100F18","353342","4A475B"],seed=91)
        face=mix(face,fac if black else mix(fac,col("DEDAD7"),.87),.23)
        face+=np.where(edge<.014,3.2,0.0)[...,None]
    elif style=="Metal":
        radial=np.sin(83*r+2*np.sin(X*9))
        face+=radial[...,None]*(1.7 if black else 2.4)
        face=mix(face,rim*.62,np.where(np.abs(r-.82)<.012,.50,0.0))
    elif style=="Ceramic":
        face=mix(face,rim,np.where(np.abs(r-.83)<.009,.43,0.0))
    elif style=="Wood":
        lines=np.sin(32*Y+1.1*np.sin(X*6)+.5*np.sin(X*18))
        face+=lines[...,None]*(3.4 if black else 3.8)
    else:
        fac,edge,_=facet(np.clip((X+1)/2,0,.999),np.clip((Y+1)/2,0,.999),["183751","32647C","417B99","73ADB9"],5,3)
        face=mix(face,fac if black else mix(fac,col("DFF7F3"),.82),.20)
        face=mix(face,rim,np.where(np.abs(r-.82)<.014,.38,0.0))
    face+=paper[...,None]*2.7
    maskcolor(rgb,inside,face)
    # Tiny inner border and edge outline, always maintain black vs white.
    outline=(r>.925)&(r<.946)
    maskcolor(rgb,outline,rimBase*.67)
    rgba=np.dstack([np.clip(rgb,0,255).astype(np.uint8),np.where(body,255,0).astype(np.uint8)])
    im=Image.fromarray(rgba,"RGBA").resize((W,H),Image.Resampling.LANCZOS)
    # Clear out zero-alpha RGB, so assets compress well.
    px=np.asarray(im).copy(); px[px[:,:,3]==0,:3]=0
    return Image.fromarray(px,"RGBA")

def main():
    root=Path(sys.argv[1]); root.mkdir(parents=True,exist_ok=True)
    styles=["Obsidian","Metal","Ceramic","Wood","Crystal"]
    canvas=Image.new("RGB",(1020,690),"#36231f")
    d=ImageDraw.Draw(canvas)
    font=ImageFont.truetype("DejaVuSans.ttf",16)
    small=ImageFont.truetype("DejaVuSans.ttf",14)
    for i,style in enumerate(styles):
        for j,black in enumerate([True,False]):
            im=render(style,black)
            name=f"Mission{style}{'Black' if black else 'White'}"
            folder=root/f"{name}.imageset"
            folder.mkdir(exist_ok=True)
            im.save(folder/"piece.png",optimize=True)
            with open(folder/"Contents.json","w") as f:
                json.dump({"images":[{"filename":"piece.png","idiom":"universal","scale":"1x"}],"info":{"author":"xcode","version":1}},f,separators=(",",":")); f.write("\n")
            # side-by-side closeup and actual 40px board size against cocoa.
            im.thumbnail((180,150),Image.Resampling.LANCZOS)
            x=20+i*200; y=50+j*200
            canvas.paste(im,(x,y),im)
            tiny=render(style,black).resize((48,40),Image.Resampling.LANCZOS)
            canvas.paste(tiny,(x+67,465+j*55),tiny)
        d.text((20+i*200,24),style,fill="#ffe9ca",font=font)
    d.text((20,440),"Board-size check (48 px)",fill="#ffe9ca",font=small)
    canvas.save(root.parent/"piece-skin-preview.png")
if __name__=="__main__": main()
