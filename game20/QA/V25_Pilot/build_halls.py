"""Original native pixel material pass; source V24 hall PNGs remain untouched.
Every stroke is placed on 640x352 pixel grid (2x in game). Collision/render dimensions unchanged.
Usage: python3 build_halls.py [V24 game20 root] [output directory]
"""
from pathlib import Path
from PIL import Image, ImageDraw
from hashlib import sha256
import math, random, sys, json
from collections import Counter
import numpy as np
HERE=Path(__file__).resolve().parent
GAME=Path(sys.argv[1]) if len(sys.argv)>1 else HERE.parent/'integrated/game20'
OUT=Path(sys.argv[2]) if len(sys.argv)>2 else HERE
OUT.mkdir(parents=True,exist_ok=True)
# Ramps use original project V23 stone/gold/wood family, plus intermediate native values
# blended from their endpoints (deliberate contrast range, no procedural RGB quantization).
INK='#211d1c'; GROUT='#282a30'; SHADOW='#30343e'; BASE='#343941'
STONE='#454d56'; RIDGE='#515963'; TOP='#626c75'; DARK_BLUE='#333245'
WOOD='#55463a'; EARTH='#695344'; OAK='#78634e'; BRONZE='#80694c'; GOLD='#ae925f'
MOSS='#263e2d'; LEAF='#385b3e'; DAMP='#34483f'; DAMP_LITE='#43574a'
# Establish fixed deterministic radial rings in native pixel grid.
def rect(d,box,col):d.rectangle(box,fill=col)
def line(d,pts,col,width=1):d.line(pts,fill=col,width=width)
def poly(d,pts,col):d.polygon(pts,fill=col)
def ellipse(d,center,radii,col):
    x,y=center;rx,ry=radii
    d.ellipse((x-rx,y-ry,x+rx,y+ry),fill=col)
def arcpts(cx,cy,rx,ry,start,end,step=2):
    return [(round(cx+rx*math.cos(math.radians(a))),round(cy+ry*math.sin(math.radians(a)))) for a in range(start,end+1,step)]
def ringseg(d,c,outer,inner,a,b,col):
    pts=arcpts(*c,*outer,a,b)+list(reversed(arcpts(*c,*inner,a,b)))
    poly(d,pts,col)

def tile(d,x,y,w,h,shade,kind=0):
    # shallow bevel in worn cleft stone; floor remains flush, not raised islands.
    poly(d,[(x,y+2),(x+2,y),(x+w-2,y),(x+w,y+2),(x+w,y+h-2),(x+w-2,y+h),(x+2,y+h),(x,y+h-2)],GROUT if kind==0 else SHADOW)
    rect(d,(x+1,y+1,x+w-1,y+h-1),shade)
    # Seal slabs are shallow flush inlay, not raised brick.
    if kind==0:
        line(d,[(x+2,y+1),(x+w-2,y+1)],RIDGE)
        line(d,[(x+1,y+3),(x+1,y+h-3)],STONE)
        line(d,[(x+2,y+h-1),(x+w-3,y+h-1)],SHADOW)
    else:
        line(d,[(x+2,y+1),(x+w-2,y+1)],STONE)
        line(d,[(x+2,y+h),(x+w-2,y+h)],SHADOW)
        if (x+2*y)%5==0:
            line(d,[(x+4,y+5),(x+6,y+5),(x+7,y+6)],SHADOW)
    if kind==0 and (x*19+y*23)%7==0:
        line(d,[(x+3,y+4),(x+6,y+4),(x+8,y+6)],SHADOW)
def pilaster(d,x):
    # Six shallow attached buttresses on back wall, never outside wall itself.
    poly(d,[(x-5,13),(x+6,13),(x+8,16),(x+8,52),(x+5,56),(x-7,56),(x-7,16)],INK)
    rect(d,(x-5,15,x+4,50),STONE)
    rect(d,(x-4,15,x-3,50),RIDGE)
    rect(d,(x+2,17,x+4,49),BASE)
    for y in (22,37):
        line(d,[(x-5,y),(x+3,y)],GROUT)
        line(d,[(x-4,y+1),(x+2,y+1)],RIDGE)
    for y in (14,49):
        rect(d,(x-7,y,x+6,y+2),RIDGE)
        line(d,[(x-6,y),(x+5,y)],TOP)
        line(d,[(x-6,y+2),(x+6,y+2)],BASE)
    rect(d,(x-7,52,x+7,55),SHADOW)
    line(d,[(x-6,52),(x+5,52)],STONE)
def wall_foot(d):
    # Back masonry meets floor. Trim is interrupted under doorway's existing sill.
    for a,b in ((77,272),(369,563)):
        rect(d,(a,57,b,59),INK)
        rect(d,(a,60,b,62),STONE)
        line(d,[(a,60),(b,60)],RIDGE)
        rect(d,(a,63,b,67),GROUT)
        # A 1px run of occluded mortar, not a wide black contact halo.
        for x in range(a+11,b,28):line(d,[(x,60),(x,62)],GROUT)
        for x in range(a+5,b,23):line(d,[(x,66),(min(x+8,b),66)],SHADOW)
    # Bottom wall rim. Doorway excluded; only the existing boundary strip.
    for a,b in ((76,272),(369,563)):
        rect(d,(a,282,b,285),SHADOW)
        rect(d,(a,286,b,288),RIDGE)
        line(d,[(a,286),(b,286)],TOP)
        rect(d,(a,289,b,291),GROUT)
        for x in range(a+17,b,38):line(d,[(x,286),(x+1,288)],SHADOW)
def root_fan(d,pts,flip):
    # Root texture hugging existing wall surface; narrow enough to read as tendrils,
    # not logs/barriers. Contact darkening one pixel only.
    shifted=[(x+flip,y+1) for x,y in pts]
    line(d,shifted,INK,2)
    line(d,pts,WOOD,2)
    line(d,[(x-flip,y-1) for x,y in pts],OAK,1)
def wall_roots(d,stage):
    # Thin branching tendrils at existing side wall footprint. Remain in visual wall
    # trim (outer ±242 walkable constraint), not across player route.
    for side in [-1,1]:
        X=lambda x:x if side==-1 else 639-x
        if stage==0:
            points=[[(75,76),(72,90),(69,106),(62,111),(59,125)],[(75,78),(76,98),(74,118),(70,133)],[(72,177),(68,188),(64,206),(68,218),(65,231)],[(72,275),(70,255),(63,242),(59,234)]]
        elif stage==1:
            points=[[(75,65),(73,87),(70,100),(62,110),(61,124)],[(74,109),(76,122),(72,140),(70,153)],[(72,287),(70,264),(63,250),(58,234)],[(73,262),(74,245),(70,227)]]
        else:
            points=[[(76,78),(71,89),(67,105),(62,115)],[(77,81),(76,105),(74,117),(69,134)],[(74,280),(69,262),(68,244),(64,237)],[(74,252),(73,234),(76,220)]]
        for pts in points:root_fan(d,[(X(x),y) for x,y in pts],-side)
        # restrained moss in clusters beside roots. No ivy floating above mid-room.
        for y in (107+stage*3,130,216-stage*4,246):
            x=X(71);s=-side
            poly(d,[(x,y),(x+s*3,y-2),(x+s*5,y),(x+s*4,y+5),(x,y+3)],MOSS)
            line(d,[(x+s,y),(x+s*3,y-1),(x+s*4,y)],LEAF)

def medallion(im,d):
    c=(320,174)
    # Original shape and location retained, decorative engraved mosaic has a dark
    # 1–3px bevel beneath lip, but no collision or new perceived uneven elevation.
    ellipse(d,(320,177),(127,94),SHADOW)
    ellipse(d,c,(127,94),GROUT)
    ellipse(d,c,(125,92),RIDGE)
    ellipse(d,c,(123,90),STONE)
    ellipse(d,c,(121,88),BRONZE)
    ellipse(d,c,(119,86),EARTH)
    ellipse(d,c,(117,84),SHADOW)
    # draw inlay stone segments with dark joints. Two thin shared-material metal rings.
    for a in range(0,360,15):
        shade=[EARTH,OAK,WOOD,OAK][(a//15*7)%4]
        ringseg(d,c,(121,88),(109,76),a+1,a+13,shade)
        # Explicit bronze seal rim, as legible as V24. Keep ochre accent
        # subordinate to the warm torches and red/orange attack telegraphs.
        if 183<a<347:line(d,arcpts(*c,120,87,a+3,a+12),BRONZE)
        if (a//15)%3==0:ringseg(d,c,(118,85),(114,81),a+4,a+10,BRONZE)
        elif (a//15)%3==1:ringseg(d,c,(114,81),(111,78),a+3,a+10,OAK)
    ellipse(d,c,(108,75),SHADOW)
    ellipse(d,c,(106,73),OAK)
    ellipse(d,c,(104,71),SHADOW)
    ellipse(d,c,(103,70),BASE)
    # large slabs inside the medallion. Pixel mask keeps engraving aligned.
    layer=Image.new('RGBA',im.size,(0,0,0,0));ld=ImageDraw.Draw(layer)
    for row,y in enumerate(range(106,245,17)):
        off=15*(row%2)
        for x in range(198-off,444,31):
            tile(ld,x,y,29,16,[BASE,BASE,BASE,STONE][(row*3+x//31)%4],kind=1)
    mask=Image.new('L',im.size,0);md=ImageDraw.Draw(mask);md.ellipse((219,105,421,243),fill=255)
    # Crucial: intersect layer alpha with ellipse. A transparent tile joint
    # must stay the authored floor tone, never become opaque black RGB.
    slab_mask=np.minimum(np.array(mask),np.array(layer.getchannel('A')))
    im.paste(layer,(0,0),Image.fromarray(slab_mask.astype('uint8')))
    # Old seal shape carried as a carved glyph. Deep dark etched outline + a
    # narrow bronze shoulder on the upper-left side, never vivid warning orange.
    glyph=[[(320,123),(275,174),(290,216),(320,233),(350,216),(365,174),(320,123)],
           [(275,174),(365,174)],[(320,123),(320,233)],[(290,216),(320,191),(350,216)]]
    d=ImageDraw.Draw(im)
    for pts in glyph:
        line(d,[(x,y+1) for x,y in pts],SHADOW,2)
        line(d,pts,BRONZE,2)
        line(d,[(x,y-1) for x,y in pts],OAK,1)
    # Subtle notches at compass points tell a material story.
    for x,y in ((320,82),(444,174),(320,266),(196,174)):
        poly(d,[(x,y-3),(x+3,y),(x,y+3),(x-3,y)],EARTH)
        rect(d,(x,y,x+1,y+1),BRONZE)

def room_floor_accents(im,d,stage):
    # A few larger material-matched patches in perimeter quadrants: deliberately
    # sparse. Avoid telegraph lane and existing crossing motifs. Use only base
    # stone swatches for masks, so torch pools/walls/roots remain unaffected.
    cur=np.array(im)
    eligible=np.isin(cur[:,:,0],[52,81,51]) & np.isin(cur[:,:,1],[57,89,50]) & np.isin(cur[:,:,2],[65,99,69])
    layer=Image.new('RGBA',im.size,(0,0,0,0));ld=ImageDraw.Draw(layer)
    # Areas in native coordinate away from gate/center and pillar contacts.
    if stage==0: zones=[(113,177),(170,153),(453,158),(505,174),(224,101),(414,244)]
    elif stage==1:zones=[(205,97),(432,103),(201,250),(434,247),(263,141),(355,218)]
    else:zones=[(137,151),(160,233),(474,131),(493,213),(118,209),(520,160)]
    for idx,(x,y) in enumerate(zones):
        # Low-profile chipped slabs: tonal contrast less than actors.
        poly(ld,[(x-15,y-3),(x-8,y-6),(x+7,y-6),(x+16,y-3),(x+15,y+4),(x+5,y+7),(x-10,y+5)],SHADOW)
        line(ld,[(x-13,y-3),(x-7,y-5),(x+4,y-5)],STONE)
        line(ld,[(x+9,y+4),(x+4,y+5),(x-3,y+4)],GROUT)
        # moss at edge, not scattered sprinkles
        if (idx+stage)%2==0:
            poly(ld,[(x-13,y+2),(x-10,y),(x-6,y+2),(x-7,y+6),(x-11,y+6)],MOSS)
            line(ld,[(x-12,y+2),(x-9,y+1),(x-7,y+2)],DAMP_LITE)
    alpha=np.array(layer.getchannel('A'));mask=Image.fromarray(np.where(eligible,alpha,0).astype('uint8'))
    im.paste(layer,(0,0),mask)

def build(stage):
    src=GAME/'art/v23_palette_r2c_hall'/f'vaultHall1_{stage}_1280x704_raw.png'
    original=Image.open(src).convert('RGBA')
    assert original.size==(640,352)
    im=original.copy();d=ImageDraw.Draw(im)
    wall_foot(d)
    for x in (73,161,249,391,479,567):pilaster(d,x)
    wall_roots(d,stage)
    if stage==2:medallion(im,d)
    room_floor_accents(im,d,stage)
    # Respect V24 authored torch footprint: do not sever its local illumination.
    # Existing warm source pixels at the four corner pool footprints determine
    # material-matched warmer masonry where our new strokes intersect.
    aa=np.array(original);bb=np.array(im)
    yy,xx=np.mgrid[:352,:640]
    pools=np.zeros((352,640),bool)
    for x in (94,546):
        for y in (73,279):pools|=((xx-x)/60)**2+((yy-y)/43)**2<1
    change=np.any(aa!=bb,axis=-1);warm=(aa[:,:,0].astype(int)>aa[:,:,2].astype(int)+15)&pools
    for oldcolor,dst in [(GROUT,'#433a32'),(SHADOW,'#594833'),(BASE,'#695344'),(STONE,'#78634e'),(RIDGE,'#80694c'),(TOP,'#8c735a')]:
        def rgb(c):return np.array([int(c[n:n+2],16) for n in (1,3,5)],dtype='uint8')
        match=change&warm&np.all(bb[:,:,:3]==rgb(oldcolor),axis=-1)
        bb[match,:3]=rgb(dst)
    im=Image.fromarray(bb)
    # Preserve alpha exactly. Add no items, no new shadows independent of source.
    im.putalpha(original.getchannel('A'))
    out=OUT/f'v25VaultHall1_{stage}.png';im.save(out,optimize=True)
    a,b=np.array(original),np.array(im)
    changed=np.any(a!=b,axis=-1)
    assert np.array_equal(a[:,:,3],b[:,:,3])
    native=Image.new('RGB',(1280,352))
    native.paste(original.convert('RGB'),(0,0));native.paste(im.convert('RGB'),(640,0))
    native.save(OUT/f'v25_hall{stage}_native_ab.png',optimize=True)
    return dict(stage=stage,old=str(src.name),new=out.name,source_sha256=sha256(src.read_bytes()).hexdigest(),output_sha256=sha256(out.read_bytes()).hexdigest(),changed=int(changed.sum()),pixels=640*352,colors_before=len(Counter(original.getdata())),colors_after=len(Counter(im.getdata())),alpha_identical=True,dimensions=list(im.size))
if __name__=='__main__':
    data=[build(i) for i in range(3)];(OUT/'dungeon_metrics.json').write_text(json.dumps(data,indent=2)+'\n')
    print(json.dumps(data,indent=2))
