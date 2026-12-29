"""Original native-pixel material and rooted plant animation, derived from project palette.
Deterministic offline authoring. Run once on pristine V22-B source, no third-party files."""
from pathlib import Path
import json,math
import numpy as np
from PIL import Image,ImageDraw
from scipy import ndimage
ROOT=Path(__file__).resolve().parents[2]
ART=ROOT/'art'
X0,Y0,W,H=3160,620,1560,920
NATIVE=(W//2,H//2)
Y,X=np.mgrid[0:NATIVE[1],0:NATIVE[0]]
WX=X0+X*2+1; WY=Y0+Y*2+1
guide=np.asarray(Image.open(ART/'guide.png'))
region=guide[((WY+9600)//16).astype(int),((WX+12000)//16).astype(int)]
lane=80-region[:,:,1].astype(int)
eligible=(region[:,:,0]==1)&(lane>8)
# Preserve physical/water/road samples; only replace actual green land pixels later.
seed=np.random.default_rng(440113)
def field(scale):
 shape=(math.ceil(NATIVE[1]/scale)+3,math.ceil(NATIVE[0]/scale)+3)
 coarse=seed.uniform(-1,1,shape)
 # Warp smooth coherent contours before quantization; avoid diamond/cell repetition.
 wy=Y+4*np.sin(X/37)+2*np.sin((X+Y)/12)
 wx=X+5*np.sin(Y/31)+2*np.sin((X-Y)/15)
 return ndimage.map_coordinates(coarse,[wy/scale+1,wx/scale+1],order=3,mode='nearest')
macro=field(56)*.57+field(24)*.32+field(11)*.11
fragment=field(6)*.54+field(3)*.46
shade=np.zeros_like(macro); litter=shade.copy()
trees=json.loads((Path(__file__).parent/'forest_props.json').read_text())
for a in trees:
 if not a['k'].startswith('crown'):continue
 px,py=a['p'];h=a['h']
 # Long, irregular soil/shadow footprint under the existing canopy; no new collider.
 d=((WX-px-h*.10)/(h*.58))**2+((WY-py-h*.015)/(h*.29))**2
 shade=np.maximum(shade,np.exp(-d*1.1))
 l=((WX-px)/(h*.37))**2+((WY-py+4)/(h*.20))**2
 litter=np.maximum(litter,np.exp(-l*1.2))
# Discrete material groups: shaded leaf-litter, rich moss, woodland turf, lit grass.
patch=macro+fragment*.12
root_mask=(litter+fragment*.24>.64)
shade_mask=(shade+patch*.24>.43)
moss=(patch+shade*.18>.23)&~root_mask
# 4-tone ramps, muted to match tree bark/highlight without flattening the actor.
pal=np.array([
 [(30,65,57),(36,75,58),(41,85,63),(47,95,67)],           # deep forest carpet
 [(41,79,56),(49,94,60),(58,104,65),(65,116,69)],           # moss
 [(47,89,63),(55,103,69),(63,113,72),(72,123,76)],          # meadow
 [(65,63,46),(78,71,48),(91,80,51),(107,92,59)],            # root/leaf litter
 ],dtype=np.uint8)
kind=np.where(root_mask,3,np.where(shade_mask,0,np.where(moss,1,2)))
# Outdoor light is coherent from northwest, with coarse angular material clusters.
height=np.clip((macro*.22+fragment*.58+0.47-shade*.10)*4,0,3).astype(int)
ground=pal[kind,height].copy()
# Deliberate clustered short sprigs, leaf pairs and root tips, not salt-and-pepper.
im=Image.fromarray(ground,'RGB');d=ImageDraw.Draw(im)
for cy in range(4,NATIVE[1]-4,11):
 for cx in range(4,NATIVE[0]-4,11):
  qx=cx+int(seed.integers(-3,4));qy=cy+int(seed.integers(-3,4))
  k=int(kind[qy,qx]);prob=(.23,.58,.38,.48)[k]
  if seed.random()>prob:continue
  if k==3:
   colors=[(113,94,59),(121,98,61),(86,73,50),(105,79,47)]
   c=colors[int(seed.integers(0,4))]
   d.line([(qx-2,qy+1),(qx,qy-1),(qx+2,qy)],fill=c,width=1)
   if seed.random()<.45:d.line([(qx+3,qy+2),(qx+4,qy+1)],fill=colors[2])
  elif k==1:
   d.polygon([(qx-3,qy),(qx-2,qy-2),(qx,qy-2),(qx+1,qy-1),(qx+3,qy-1),(qx+2,qy+1),(qx-1,qy+2)],fill=(74,122,69))
   d.line([(qx-2,qy-1),(qx,qy-2),(qx+1,qy-1)],fill=(91,135,73))
  else:
   c=(67,120,77) if k==2 else (43,91,64)
   d.line([(qx-2,qy+1),(qx-3,qy-1)],fill=c)
   d.line([(qx,qy+1),(qx+1,qy-2)],fill=c)
   if seed.random()<.52:d.line([(qx+2,qy+1),(qx+4,qy-1)],fill=c)
ground=np.array(im)
# Organic feather at exemplar boundaries and road shoulder; binary native-cluster transition.
edge=np.minimum.reduce([X,NATIVE[0]-1-X,Y,NATIVE[1]-1-Y])
threshold=np.clip(edge/27,0,1)*np.clip((lane-8)/23,0,1)
blend=eligible&(threshold>(np.clip(field(4)*.48+.5,0,1)))
modified=[]
for tile in [204,205,228,229]:
 path=ART/f'landpilot{tile}.png'; old=np.asarray(Image.open(path)).copy();tile_x=tile%24*1200-12000;tile_y=tile//24*1200-9600
 xa=max(X0,tile_x);ya=max(Y0,tile_y);xb=min(X0+W,tile_x+1200);yb=min(Y0+H,tile_y+1200)
 if xa>=xb or ya>=yb:continue
 sx=slice((xa-X0)//2,(xb-X0)//2);sy=slice((ya-Y0)//2,(yb-Y0)//2)
 tx=slice((xa-tile_x)//2,(xb-tile_x)//2);ty=slice((ya-tile_y)//2,(yb-tile_y)//2)
 src=old[ty,tx]; edited=ground[sy,sx]
 # Existing green pixels only: preserve authored stones/wood/road/river color.
 gr=(src[:,:,1].astype(int)>src[:,:,0].astype(int)+14)&(src[:,:,1].astype(int)>src[:,:,2].astype(int)+7)
 mask=blend[sy,sx]&gr
 src[mask]=edited[mask]
 Image.fromarray(old).save(path,optimize=True)
 modified.append([path.name,int(mask.sum())])
# Native pixels authored as distinct plant forms, transparent, foot origin fixed.
# Tones use the same moss/ground ramps with warm highlights from top-left.
SPECS=[('forestSedge',26,19),('forestFern',32,22),('forestFlower',24,20),('forestRush',24,25),('forestFungi',23,16)]
OUT=[]
for name,w,h in SPECS:
 base=Image.new('RGBA',(w,h));d=ImageDraw.Draw(base); cx=w//2; fy=h-2
 if name in ('forestSedge','forestRush'):
  # Separate tapering blades with dark backing, midribs and directional light.
  blades=[(-9,-5,-4),(-7,-10,-2),(-4,-15,0),(-1,-17,1),(3,-13,2),(8,-11,5),(10,-6,6),(-11,-7,-5)]
  if name=='forestRush':blades=[(-7,-11,-4),(-5,-17,-2),(-2,-22,-1),(2,-20,1),(5,-17,2),(8,-12,5),(9,-8,7)]
  # Dark irregular basal mass with overlapping broad leaf blades; highlights are
  # interior clusters, never an outline wrapped around an empty V.
  d.polygon([(cx-9,fy),(cx-7,fy-3),(cx-4,fy-5),(cx,fy-4),(cx+4,fy-5),(cx+8,fy-3),(cx+9,fy)],fill=(31,61,43,255))
  for j,(xt,dy,root) in enumerate(blades):
   tx=cx+xt;ty=max(2,fy+dy);rx=cx+root;my=(fy+ty)//2;mid=(rx+tx)//2
   width=2+(j%3==0)
   d.polygon([(rx-width,fy),(mid-width-1,my+1),(tx,ty),(mid+width,my),(rx+width,fy)],fill=(32,70,44,255))
   d.polygon([(rx-1,fy-2),(mid-width+1,my+1),(tx,ty),(mid+width-1,my),(rx+1,fy-2)],fill=(68,114,53,255) if j%3==0 else (84,137,60,255))
   d.line([(mid-1,my),(tx,ty)],fill=(123,162,73,255),width=1)
   if j%3==0:d.point((tx,ty),fill=(151,180,85,255))
  # Layer shorter blades at the base to make the clump dense rather than twiggy.
  for j in range(7):
   dx=j-3;rx=cx+dx;tx=rx+(j%3-1)*4;ty=fy-3-(j%4)
   d.polygon([(rx-2,fy),(tx,ty),(rx+2,fy)],fill=(53,100,49,255) if j%2 else (88,137,58,255))
  d.line([(cx-7,fy),(cx+7,fy)],fill=(43,75,44,255))
 elif name=='forestFern':
  for j,(tx,ty) in enumerate([(cx-12,fy-9),(cx-8,fy-15),(cx-2,fy-19),(cx+5,fy-16),(cx+12,fy-11)]):
   num=7
   for i in range(num,0,-1):
    f=i/num; xx=round(cx+(tx-cx)*f);yy=round(fy+(ty-fy)*f); side=max(2,round((1-f)*6)+2)
    c=(69,119,57,255) if i%2 else (87,139,62,255)
    d.polygon([(xx,yy),(xx-side,yy+1),(xx-side+1,yy+3),(xx,yy+2)],fill=c)
    d.polygon([(xx,yy),(xx+side,yy),(xx+side-2,yy+2),(xx,yy+2)],fill=(48,95,50,255))
    d.point((xx-side+1,yy+1),fill=(125,166,75,255))
   d.line([(cx,fy),(tx,ty)],fill=(102,139,64,255))
  d.line([(cx-4,fy),(cx+4,fy)],fill=(38,70,45,255))
 elif name=='forestFlower':
  for j,(dx,dy) in enumerate([(-7,-10),(-4,-15),(1,-11),(5,-16),(8,-8)]):
   x=cx+dx;y=max(3,fy+dy)
   d.line([(cx+(dx//3),fy),(x,y)],fill=(58,106,57,255))
   d.polygon([(cx+(dx//3),fy-4),(x-3,y+5),(x,y+5)],fill=(91,139,66,255))
   c=(218,196,145,255) if j in (0,2,4) else (176,149,190,255)
   d.point((x-1,y),fill=c);d.point((x+1,y),fill=c);d.point((x,y-1),fill=(238,217,168,255) if j%2==0 else (210,182,217,255));d.point((x,y+1),fill=c);d.point((x,y),fill=(173,131,65,255))
 elif name=='forestFungi':
  for dx,dy,sz in [(-7,-6,3),(1,-9,4),(6,-4,2)]:
   x=cx+dx;y=fy+dy
   d.line([(x,fy),(x,y)],fill=(128,115,81,255),width=2)
   d.polygon([(x-sz,y+1),(x-sz+1,y-1),(x-1,y-3),(x+2,y-3),(x+sz,y),(x+sz,y+1)],fill=(141,90,48,255))
   d.line([(x-sz+1,y-1),(x-1,y-2),(x+1,y-2)],fill=(201,146,78,255))
   d.line([(x-sz,y+1),(x+sz,y+1)],fill=(83,62,46,255))
 # Stable foot/last 3 rows for each wind and pressed frame; tips bend stepwise.
 for n,(bend,compress) in enumerate([(-2,1.0),(0,1.0),(2,1.0),(-5,.62),(5,.62)]):
  if name=='forestFungi':bend=0;compress=1.0
  frame=Image.new('RGBA',(w,h)); src=np.asarray(base);dst=np.zeros_like(src)
  for y in range(h):
   f=max(0,(fy-y-2)/(h-3));offset=round(bend*f**1.45)
   target_y=round(fy-(fy-y)*compress) if f>0 else y
   for x in range(w):
    if src[y,x,3] and 0<=x+offset<w and 0<=target_y<h:
     dst[target_y,x+offset]=src[y,x]
  Image.fromarray(dst).save(ART/f'{name}{n}.png',optimize=True)
  OUT.append(f'{name}{n}.png')
(Path(__file__).parent/'asset_changes.json').write_text(json.dumps({'tiles':modified,'sprites':OUT},indent=2))
print(modified,len(OUT))
