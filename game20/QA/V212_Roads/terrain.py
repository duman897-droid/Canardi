"""Deterministic local road material correction. Source art = exact previous project tiles.
Render at native 2×2 world grid, blend only changed route samples. No external art.
"""
from pathlib import Path
from PIL import Image
import numpy as np,json
from scipy.ndimage import map_coordinates
ROOT=Path(__file__).resolve().parents[2];ART=ROOT/'art';Q=Path(__file__).parent
old=np.array(Image.open(ART/'generationGuide.png'));new=np.array(Image.open(ART/'guide.png'))
plans=json.loads((Q/'routes.json').read_text())
PILOT={202,203,204,205,206,226,227,228,229,230}
def tilename(i,j):
 n=i+j*24
 return ('landpilot' if n in PILOT else 'land')+str(n)+'.png'
tiles={};changed=set()
def load(i,j):
 k=(i,j)
 if k not in tiles:tiles[k]=np.array(Image.open(ART/tilename(i,j)).convert('RGB'))
 return tiles[k]
def patch(x0,y0,x1,y1):
 out=np.empty((y1-y0,x1-x0,3),np.uint8)
 for j in range(y0//600,(y1-1)//600+1):
  for i in range(x0//600,(x1-1)//600+1):
   ax=max(x0,i*600);ay=max(y0,j*600);bx=min(x1,(i+1)*600);by=min(y1,(j+1)*600)
   out[ay-y0:by-y0,ax-x0:bx-x0]=load(i,j)[ay-j*600:by-j*600,ax-i*600:bx-i*600]
 return out
def paste(x0,y0,x1,y1,im):
 for j in range(y0//600,(y1-1)//600+1):
  for i in range(x0//600,(x1-1)//600+1):
   ax=max(x0,i*600);ay=max(y0,j*600);bx=min(x1,(i+1)*600);by=min(y1,(j+1)*600)
   a=load(i,j)[ay-j*600:by-j*600,ax-i*600:bx-i*600];b=im[ay-y0:by-y0,ax-x0:bx-x0]
   if np.any(a!=b):changed.add((i,j));a[:]=b
def material(src,mask,fallback):
 vals=src[mask]
 if len(vals)<30:return np.asarray(fallback,float)
 return np.median(vals,axis=0)
def hash2(x,y):
 return ((x.astype(np.int64)*73856093)^(y.astype(np.int64)*19349663))&0x7fffffff
def soften(g):
 f=np.clip((g-53)/32,0,1);return f*f*(3-2*f)
for p in plans:
 gx0,gy0,gx1,gy1=p['roi']
 x0=max(0,(gx0-6)*8);y0=max(0,(gy0-6)*8);x1=min(14400,(gx1+7)*8);y1=min(9600,(gy1+7)*8)
 src=patch(x0,y0,x1,y1);yy,xx=np.mgrid[y0:y1,x0:x1]
 gx=(xx-4)/8.0;gy=(yy-4)/8.0
 a=map_coordinates(old[:,:,1].astype(float),[gy,gx],order=1,mode='nearest')
 b=map_coordinates(new[:,:,1].astype(float),[gy,gx],order=1,mode='nearest')
 active=np.abs(a-b)>1.0
 aa=soften(a);bb=soften(b)
 wb=np.clip((bb-aa)/np.maximum(1-aa,.05),0,1)*active
 wa=np.clip((aa-bb)/np.maximum(aa,.05),0,1)*active
 biome=p.get('p',p['from']);ix=int((biome[0]+12000)//16);iy=int((biome[1]+9600)//16)
 region=old[iy,ix,0]
 # road and environment material are sampled from THIS exact local prior art, not generic recolor.
 # Prefer earth/stone road away from changed route. Robust median prevents isolated tuft/stone anomalies.
 road=material(src,(a>104)&~active,(158,127,86))
 ground=material(src,(a<12)&~active,(83,120,74))
 grain=((hash2(xx//2,yy//2)%9)-4)[...,None]*np.array([1.2,0.85,.6])
 # Organic clusters inherit local color variations; no photo grain or alpha blur.
 macro=(np.sin(xx/19+np.sin(yy/11))+np.cos(yy/21+xx/27))[...,None]*np.array([2.4,2.1,1.7])
 irregular=(hash2(xx//3,yy//4)%13==0)[...,None]*np.array([6,5,3])
 packed=np.clip(road+grain+macro+irregular,0,255)
 natural=np.clip(ground+grain+macro+irregular,0,255)
 # prevent accidental water repaint; existing river/lake surface is unchanged.
 water=(src[:,:,2].astype(int)>src[:,:,0].astype(int)+20)&(src[:,:,2].astype(int)>src[:,:,1].astype(int)+8)
 # Snow region road/terrain visually can be pale blue; guide routes are dry. Water is ruled out by runtime valid tests.
 if region!=2:wb[water]=0;wa[water]=0
 out=src.astype(float)*(1-wb[...,None]-wa[...,None])+packed*wb[...,None]+natural*wa[...,None]
 out=np.clip(np.rint(out),0,255).astype(np.uint8)
 paste(x0,y0,x1,y1,out)
 print(p['name'],'biome',region,'road',road.tolist(),'ground',ground.tolist(),'pixels',np.count_nonzero((out!=src).any(axis=2)))
for i,j in sorted(changed):
 Image.fromarray(tiles[i,j]).save(ART/tilename(i,j),optimize=True)
# Minimap/world atlas follows same repaired guide at native 32 world/atlas pixel.
atlas=np.array(Image.open(ART/'atlas.png').convert('RGB'));before=atlas.copy()
o=old[:,:,1].reshape(600,2,900,2).max(axis=(1,3));n=new[:,:,1].reshape(600,2,900,2).max(axis=(1,3))
for p in plans:
 gx0,gy0,gx1,gy1=p['roi'];sl=(slice(max(0,gy0//2-4),min(600,gy1//2+5)),slice(max(0,gx0//2-4),min(900,gx1//2+5)))
 a=o[sl];b=n[sl];src=before[sl];part=atlas[sl]
 road=material(src,a>=86,(173,132,89));ground=material(src,a<20,(88,126,70))
 ins=(a<80)&(b>=80);rem=(a>=80)&(b<80);part[ins]=road;part[rem]=ground
print('ATLAS PIXELS',np.count_nonzero((atlas!=before).any(axis=2)))
Image.fromarray(atlas).save(ART/'atlas.png',optimize=True)
(Q/'changed_tiles.json').write_text(json.dumps([tilename(i,j) for i,j in sorted(changed)]))
