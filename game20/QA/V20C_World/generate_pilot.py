"""Original hand-directed deterministic pixel artwork: no third-party art.
Same native 600px terrain tiles, new files only; original pixels survive outside masks."""
from PIL import Image,ImageDraw
from pathlib import Path
import numpy as np
import math
ROOT=Path(__file__).resolve().parents[2]/"art"
guide=np.array(Image.open(ROOT/"guide.png"))
palette=np.array([(137,111,88),(142,124,105),(154,136,112),(111,107,103),(165,145,118),(130,121,105),(143,137,127),(136,125,114),(159,136,108)])
def hash2(x,y):
 return ((x.astype(np.int64)*73856093)^(y.astype(np.int64)*19349663))&0x7fffffff
for iy in [8,9]:
 for ix in range(10,15):
  n=ix+iy*24
  src=np.array(Image.open(ROOT/f"land{n}.png").convert("RGB"))
  yy,xx=np.mgrid[0:600,0:600]; X=ix*1200-12000+xx*2; Y=iy*1200-9600+yy*2
  g=guide[np.clip((Y+9600)//16,0,guide.shape[0]-1),np.clip((X+12000)//16,0,guide.shape[1]-1)]
  b=g[:,:,0]; lane=80-g[:,:,1].astype(int)
  village=(X>=285)&(X<=1690)&(Y>=465)&(Y<=1300)&(b==0)
  forest=(X>=2050)&(X<=4950)&(Y>=400)&(Y<=1900)&(b==1)
  if not np.any(village|forest):continue
  arr=src.copy()
  # Central paved square, uneven sandstone cobbles. Four distinct approach branches
  # stay in the established roads; no collision footprint, door or quest changed.
  radius=((X-1100)/320)**2+((Y-915)/145)**2
  main=(radius<1.00)&village
  lane_x=(abs(Y-915)<42)&(X>300)&(X<1690)
  lane_y=(abs(X-1100)<35)&(Y>610)&(Y<1280)
  arm=(lane_x|lane_y)&(lane<0)&village
  # The last paving stones break naturally into compacted dirt at outer approaches.
  arm_alpha=np.clip(np.minimum(X-300,1690-X)/105,0,1)
  edgehash=hash2(X//20,Y//12)%19/18
  arm &= ((edgehash<=arm_alpha) | lane_y)
  # Jagged grass/dirt transitions: prevent a geometrically perfect oval boundary.
  shorehash=hash2(X//8,Y//6)%23/23
  main&=(radius<.86+shorehash*.16)
  mask=main|arm
  # Cohesive irregular brick grid with darker joints and top-left chisel edge.
  # Variable sett length and rows. Coordinates are globally anchored so seams match.
  prng=np.random.default_rng(171)
  horizontal=np.cumsum(np.r_[0,prng.integers(11,17,2000)])
  vertical=np.cumsum(np.r_[0,prng.integers(14,27,1700)])
  warpedY=Y+2*np.round(np.sin(X/38))
  ry=np.searchsorted(horizontal,warpedY+9600,side='right')-1
  rowOffset=(ry*13+(ry%3)*9)%38
  warpedX=X+rowOffset+2*np.round(np.sin(Y/21))
  rx=np.searchsorted(vertical,warpedX+12000,side='right')-1
  f=hash2(rx,ry)
  stone=palette[f%len(palette)].copy()
  cx=(warpedX+12000-vertical[rx])//2
  cy=(warpedY+9600-horizontal[ry])//2
  cw=(vertical[rx+1]-vertical[rx])//2
  ch=(horizontal[ry+1]-horizontal[ry])//2
  # Chips in alternate corners and asymmetric erosion.
  cx=np.where((f%5==0)&(cy<2),cx+1,cx)
  stone=stone+np.where(((cx==1)|(cy==1))[...,None], [10,9,7], [0,0,0])
  stone=stone-np.where(((cx>=cw-1)|(cy>=ch-1))[...,None], [24,23,21], [0,0,0])
  stone=stone-np.where(((cx==0)|(cy==0)|((cx==1)&(cy==1)&(f%3==0)))[...,None], [41,37,30], [0,0,0])
  # Disconnected slightly chipped outermost corners and a narrow edging.
  edge=(radius>0.79)&(radius<1.0)&main
  stone[edge]=stone[edge]*0.91+np.array([10,7,1])
  arr[mask]=np.uint8(np.clip(stone[mask],0,255))
  # Outside paving, subtle large-scale garden/moss variation, no photography.
  m=(np.sin(X/82)+np.sin(Y/39+np.cos(X/55))+np.sin((X+Y)/115))
  garden=village&~mask&(lane>5)&(src[:,:,1]>src[:,:,0]+15)
  tone=np.where(m>1,[9][0],np.where(m<-.75,-8,0))
  arr[garden]=np.uint8(np.clip(src.astype(int)[garden]+tone[garden,None]*np.array([1,0.8,.35]),0,255))
  # Woodland understory: different clusters of cool moss, leaf litter, and shaded soil.
  # Macro areas build real ground material boundaries; retain dirt routes and water.
  fval=np.sin(X/145+np.sin(Y/167)*1.7)+np.cos(Y/96+np.sin(X/178)*.9)+0.5*np.cos((X+Y)/43)
  vegetation=forest&(lane>7)&(src[:,:,1]>src[:,:,0]+12)&(src[:,:,1]>src[:,:,2]+6)
  # Shape irregular color masses in one common forest palette.
  q=np.floor(np.clip((fval+2.3)/0.68,0,6)).astype(int)
  moss=np.array([(39,87,69),(41,94,66),(55,105,66),(59,114,71),(69,121,73),(79,128,75),(88,136,79)])
  coarse=moss[q].copy()
  base=src.astype(int)
  grains=((hash2((X+(Y//14)%5*2)//8,Y//6)%5)-2)[...,None]
  coarse=coarse+grains*np.array([2,2,1])
  litter=(np.sin(X/49+np.cos(Y/31)*.9)+np.cos(Y/58+X/117)>1.55)&(fval<0.18)
  coarse[litter]=np.array([87,93,65])+grains[litter]*np.array([7,4,2])
  # Preserved boundary fade over an organically jagged 20-world-unit band.
  d=np.minimum.reduce([X-2050,4950-X,Y-400,1900-Y])
  alpha=np.clip(d/30,0,1)*.70
  mix=base*(1-alpha[...,None])+coarse*alpha[...,None]
  arr[vegetation]=np.uint8(np.clip(mix[vegetation],0,255))
  # Discrete 1-5 pixel leaf clusters, stone fragments, twigs and patches.
  from random import Random
  gen=Random(n*97+2020)
  leaves=np.array([(48,81,58),(74,111,68),(90,118,67),(61,98,57),(83,91,64),(106,115,71)])
  for k in range(1900):
   a,c=gen.randrange(4,596),gen.randrange(4,596)
   if not vegetation[c,a]:continue
   v=leaves[gen.randrange(len(leaves))]
   shape=[(0,0),(1,0),(-1,1),(0,1)] if k%3==0 else [(0,0),(1,1),(2,1)] if k%3==1 else [(0,0),(1,0),(1,1),(2,2),(-1,0)]
   for dx,dy in shape:
    if vegetation[c+dy,a+dx]:arr[c+dy,a+dx]=np.uint8((arr[c+dy,a+dx].astype(int)+v*2)//3)
  # Existing woodland dirt paths: only sharpen irregular compacted clusters.
  road=forest&(lane<0)&(src[:,:,0]>src[:,:,1]+13)
  rgrain=np.where(hash2(X//10,Y//8)%13==0,17,np.where(hash2(X//8,Y//6)%11==0,-11,0))
  arr[road]=np.uint8(np.clip(base[road]+rgrain[road,None]*np.array([1,.72,.4]),0,255))
  if np.any(arr!=src):Image.fromarray(arr).save(ROOT/f"landpilot{n}.png",optimize=True)
# Native transparent art, drawn using explicit hard-edged pixel clusters; foot anchor.
for variant in range(3):
 im=Image.new("RGBA",(18,17)); d=ImageDraw.Draw(im)
 # foot base shadow/moss and alternating tall broad blades / fern.
 tones=("#294b37","#3a6544","#5c8a51","#83a958","#abc679")
 d.polygon([(1,14),(4,12),(13,12),(17,15),(11,16),(3,16)],fill=tones[0])
 blade=[[(3,14),(4,9),(1,4),(2,4),(7,10),(7,15)],[(6,14),(7,6),(6,0),(8,1),(10,8),(10,15)],[(9,15),(12,7),(16,3),(16,5),(14,10),(13,15)],[(11,15),(15,11),(17,10),(15,14)]]
 if variant==1:blade=[[(3,15),(3,10),(1,7),(5,8),(7,12),(7,15)],[(7,15),(8,6),(6,3),(9,4),(11,9),(11,15)],[(10,15),(11,7),(16,6),(15,9),(13,15)],[(12,15),(16,12),(18,13),(15,15)]]
 if variant==2:blade=[[(4,15),(4,8),(1,6),(5,6),(8,10),(7,15)],[(7,15),(9,1),(10,0),(10,8),(11,15)],[(10,15),(13,7),(16,6),(13,11),(13,15)]]
 for i,a in enumerate(blade):
  d.polygon(a,fill=tones[(i%2)+1])
  d.line(a[:3],fill=tones[3 if i%2 else 2],width=1)
 if variant==1:
  # Fern's tiered pinnae instead of sword-shaped tuft.
  d.polygon([(8,14),(9,2),(10,1),(10,14)],fill=tones[2])
  for k in range(3):
   h=4+k*3
   d.polygon([(9,h),(2+k,h-2),(3+k,h),(8,h+2)],fill=tones[3-k%2])
   d.polygon([(10,h+1),(15-k,h-1),(14-k,h+1),(10,h+3)],fill=tones[2+k%2])
 if variant==2:
  d.rectangle((8,1,10,2),fill="#d6c77e");d.point((9,1),fill="#fff0b2")
 im.save(ROOT/f"tuftPilot{variant}.png")

# Non-destructive palette variants derived from the project's own approved pixel art.
# Preserve the original buildings' alpha/pivots/shape and all existing game geometry.
for orig,new in [('house2','housePilot2'),('house0','housePilot0'),('crown2','crownPilot2'),('crown8','crownPilot8')]:
 im=Image.open(ROOT/(orig+'.png')).convert('RGBA')
 a=np.array(im); y,x=np.mgrid[:a.shape[0],:a.shape[1]]
 rgb=a[:,:,:3].astype(float)/255
 import colorsys
 # vector HSV transform only roof/foliage; preserve outlines/bright contact highlights.
 import numpy as np
 import PIL.Image
 hsv=np.array(im.convert('RGB').convert('HSV')).astype(float)
 H,S,V=hsv[:,:,0],hsv[:,:,1],hsv[:,:,2]
 if orig=='house2':
  mask=(a[:,:,3]>0)&(y<a.shape[0]*.39)&((H<18)|(H>240))&(S>105)
  H[mask]=158; S[mask]*=.51
 elif orig=='house0':
  mask=(a[:,:,3]>0)&(y<a.shape[0]*.39)&(H>22)&(H<67)&(S>74)
  H[mask]=147;S[mask]*=.48
 else:
  mask=(a[:,:,3]>0)&(H>68)&(H<190)&(S>90)
  H[mask]=np.clip((H[mask]-83)*.38+87,62,132)
  S[mask]*=.78
  V[mask]*=.86
  mask=(a[:,:,3]>0)&(H>30)&(H<68)&(S>95)
  H[mask]=H[mask]*.94+6;S[mask]*=.78;V[mask]*=.95
 out=Image.fromarray(np.uint8(np.clip(hsv,0,255)),'HSV').convert('RGBA')
 out.putalpha(im.getchannel('A'));out.save(ROOT/(new+'.png'))
