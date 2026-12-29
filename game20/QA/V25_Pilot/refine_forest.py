"""V25 original woodland floor study; RGB raster, nearest 1 native pixel = 2 world.
No engine / collision / source writes. Stamp forms are explicit authored pixels,
not random pixel-noise or photos. Existing V24 material silhouette is immutable.
Run with numpy, scipy, Pillow. 
"""
from pathlib import Path
import json, numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage as ndi
P=Path(__file__).resolve().parent
SRC=P.parent/'integrated/game20/art'
TILES=[204,205,228,229] # exemplar x3160..4720 y620..1540
H,W=1200,3000
y,x=np.mgrid[:H,:W];X=x*2;Y=y*2
T_ALL=[202,203,204,205,206,226,227,228,229,230]
base=np.zeros((H,W,3),np.uint8)
for n in T_ALL:
 j=n//24-8;i=n%24-10
 fp=SRC/f'landv24{n}.png'
 if not fp.exists():fp=SRC/f'landv23{n}.png'
 base[j*600:j*600+600,i*600:i*600+600]=np.asarray(Image.open(fp).convert('RGB'))
out=base.copy()
guide=np.asarray(Image.open(SRC/'guide.png').convert('RGB'))
biome=guide[(Y+9600)//16,(X+12000)//16,0]
lane=80-ndi.map_coordinates(guide[:,:,1].astype(float),[(Y+9600-8)/16,(X+12000-8)/16],order=1,mode='nearest')
scope=(X>=3160)&(X<4720)&(Y>=620)&(Y<1540)&(biome==1)
# Native world-correlated, irregular boundary fade; never paints outside exemplar.
# Outer 16 native pixels remain exact. Inner transition replaces a growing number
# of connected macro lobes via an integer threshold; no new off-palette colors.
edgedist=np.minimum.reduce([X-3160,4720-X,Y-620,1540-Y])/2.0
limit=12+7*np.sin(X/87+np.sin(Y/69))+4*np.cos(Y/43-X/119)
interior=scope&(edgedist>limit)
colors={
 'fol':['263e2d','385b3e','4f7d4c','6ca35f','a2cf73'],
 'earth':['433a32','695344','8c735a','b59b7b','d9c3a1'],
 'stone':['343941','515963','75808c','9ba3ab','c1c9cd']}
pal={k:np.array([tuple(bytes.fromhex(c)) for c in v],np.uint8) for k,v in colors.items()}
def idx(name):
 a=np.full((H,W),-1,np.int8)
 for i,c in enumerate(pal[name]):a[np.all(base==c,axis=2)]=i
 return a
g=idx('fol');r=idx('earth')
grass=interior&(g>=0)
earth=interior&(r>=0)
road=earth&(lane<41)
# Preserve the literal V24 art classifications. No road centerline/width edit.
distance_to_grass=ndi.distance_transform_edt(g<0)
distance_to_dirt=ndi.distance_transform_edt(r<0)
# Broad cleanup is not image sharpen or RGB blur. Connected component cleanup
# removes isolated mottled fragments by majority labels inside the same material.
# This calms the photographic micro-mottle and preserves coherent contact shade.
def majority(labels,material,size):
 votes=np.stack([ndi.uniform_filter((labels==k).astype(np.float32),size=size) for k in range(5)],axis=-1)
 best=np.argmax(votes,axis=-1).astype(np.int8)
 winner=np.max(votes,axis=-1)
 # Only alter pixels where same palette neighbor actually holds consensus.
 orig=labels.copy();valid=material&(winner>.30)&(labels>=0)
 orig[valid]=best[valid]
 return orig
g2=majority(g,grass,5)
r2=majority(r,earth,3)
# Keep larger shaded forms; second pass targets tiny detached single-tone specks.
# Do not flatten into a single solid fill: only treat orphaned small components.
def remove_orphans(z,mask):
 o=z.copy()
 for t in range(5):
  lab,n=ndi.label((z==t)&mask,structure=np.ones((3,3),bool))
  counts=np.bincount(lab.ravel())
  isolated=(lab>0)&(counts[lab]<6)
  if not isolated.any():continue
  # pick majority at same original location, preserve one-step tones
  q=majority(z,mask,5)
  o[isolated]=q[isolated]
 return o
# Keep existing two-to-four-pixel material accents; only consensus of same material is cleaned.
# Unnecessary second pass would flatten woodland/road into camouflage.
hpatch=(np.sin(X/30+0.6*np.sin(Y/51))*.45+np.cos(Y/24+np.cos(X/72))*.35+np.sin(X/13-Y/18)*.20)
# Preserve about one third of original detail in coherent leaf-litter belts and uneven banks.
retain=grass&(hpatch>.20)
g2[retain]=g[retain]
out[grass]=pal['fol'][g2[grass]]
rretain=earth&((hpatch<-.12)|(distance_to_grass<=4))
r2[rretain]=r[rretain]
out[earth]=pal['earth'][r2[earth]]
# Pixel art motifs. Characters 56–64 logical px; plant clumps mostly 5–12 native
# pixels. Soil motifs are oblique flat shapes with lit top-left, lower contact edge.
TUFTS=[
 ['..4.....','..43..3.','..33.33.','.232.32.','.233332.','22333321','.222221.','..111...'],
 ['..3.....','..33..4.','..23.43.','.23233..','.23332..','1233221.','..221...'],
 ['.....4..','..3.43..','..333...','.23333..','2333332.','1223321.','..111...'],
 ['..3....','..33.3.','.23333.','.23332.','1233221','..111..'],
]
FERNS=[
 ['....4........','....43.......','...343.......','...233..34...','..3433.343...','.34433343....','..234334343..','...23333333..','..243333332..','.3433322221..','..23221111...','...111.......'],
 ['......4.....','..4..43.....','..43.43..34.','...3433.343.','..34333433..','.343433343..','...2333333..','..23333221..','.24333211...','..231111....','...11.......'],
 ['.......4...','..34..43...','...34343...','..343333...','.3433433...','..3333333..','...233332..','..2333221..','.2333211...','..1111.....'],
]
MOSS=[
 ['..2222......','.2333322....','233333322...','2333333332..','.2333333322.','..223333321.','...2233221..','.....2211...'],
 ['...222......','..233322....','.233333322..','23333333222.','233333333321','.2233333221.','...222221...'],
 ['...222.....','..2333222..','.233333322.','23333333321','.223333321.','...222211..'],
]
GRAVEL=[
 ['..2.....','.233....','23332...','.2221..2','..11..23','.....221'],
 ['.233.....','23332....','.2221..2.','..11..233','.....2221','......11.'],
 ['..23...','.2332..','.2221.2','..11.23','.....21'],
 ['...23....','..2332...','..2221...','.....1.2.','......233','......221'],
]
LITTER=[
 ['.222.....','23332....','.2221..2.','..11..233','.....2221','......11.'],
 ['..23.....','.2332.2..','..221233.','....2221.','.....11..'],
 ['..2222...','.233332..','23333321.','.223221..','...11....'],
]
def hash2(a,b):return ((a*73856093^b*19349663^504329)*1274126177)&0x7fffffff
def stamp(cx,cy,form,name,mask,shift=0,mirror=False):
 for j,row in enumerate(form):
  if mirror:row=row[::-1]
  for i,ch in enumerate(row):
   if ch=='.':continue
   xx=cx+i-len(row)//2; yy=cy+j-len(form)//2
   if 0<=xx<W and 0<=yy<H and mask[yy,xx]:
    c=max(0,min(4,int(ch)+shift)); out[yy,xx]=pal[name][c]
# Ecological density: below shadow, dark moss and ferns; shoulder, sparse grass;
# elsewhere quiet floor with occasional legible tuft clusters. Existing baked
# canopy lighting remains in g2; avoid disconnected leaf silhouettes on paths.
for cy in range(319,766,12):
 for cx in range(1586,2355,12):
  q=hash2(cx//12,cy//12);xx=cx+q%9-4;yy=cy+(q>>7)%9-4
  if not grass[yy,xx]:continue
  shade=g2[yy,xx]; moist=np.sin(xx/39+np.cos(yy/75))*.54+np.cos(yy/31+np.sin(xx/57))*.46
  distance=distance_to_dirt[yy,xx]
  if distance<8:
   if (q>>13)%100<48:
    stamp(xx,yy,TUFTS[(q>>19)%len(TUFTS)],'fol',grass,max(-1,min(0,int(shade)-2)),bool(q%2))
   continue
  if shade<=1 and moist>.0 and (q>>13)%100<36:
   stamp(xx,yy,FERNS[(q>>19)%len(FERNS)],'fol',grass,-1,bool(q%2))
  elif moist>.20 and (q>>13)%100<32:
   stamp(xx,yy,MOSS[(q>>19)%len(MOSS)],'fol',grass,max(-2,min(0,int(shade)-3)),False)
  elif (q>>13)%100<44 and shade>=1:
   stamp(xx,yy,TUFTS[(q>>19)%len(TUFTS)],'fol',grass,max(-1,min(0,int(shade)-2)),False)
# Small ground-plane blade clusters give native pixel detail without returning
# to image noise. Clusters of clustered leaves follow quiet damp belts; they
# do not scatter onto soil paths or imitate the taller runtime foliage layer.
MINI=[
 ['.3.','23.','.21'],
 ['..3.','.233','221.'],
 ['.2.3','.33.','221.'],
 ['..3.','.23.','.21.'],
 ['.33.','2332','.21.'],
 ['3...','23.3','.221'],
]
for cy in range(322,763,7):
 for cx in range(1591,2351,7):
  q=hash2(cx//7+41,cy//7-29);xx=cx+q%5-2;yy=cy+(q>>8)%5-2
  if not grass[yy,xx]:continue
  tone=int(g2[yy,xx])
  moist=np.sin(xx/37+np.cos(yy/68))*.6+np.cos(yy/39+np.sin(xx/51))*.4
  if (q>>15)%100<(57 if moist>.28 else 14) and (tone>=1 or moist>.54):
   stamp(xx,yy,MINI[(q>>21)%len(MINI)],'fol',grass,max(-1,min(0,tone-2)),False)
# Warm dry gravel clusters shaped, mostly shoulder. Road center stays legible.
# Existing irregular edge retained, accents dual-tone not point-spray.
for cy in range(320,767,14):
 for cx in range(1587,2354,14):
  q=hash2(cx//14,cy//14);xx=cx+q%9-4;yy=cy+(q>>7)%9-4
  if not earth[yy,xx]:continue
  if not road[yy,xx] and (q>>13)%100<42:
   stamp(xx,yy,LITTER[(q>>19)%len(LITTER)],'earth',earth,0)
  elif road[yy,xx]:
   d=distance_to_grass[yy,xx]
   if (q>>13)%100 < (75 if d<=7 else 26):
    t=int(r2[yy,xx])
    stamp(xx,yy,GRAVEL[(q>>19)%len(GRAVEL)],'earth',road,max(-1,min(1,t-2)),False)
# Sparse hand-built moss lips placed along the existing boundary, just inside grass.
EDGE=['.32.','2332','.221']
for cy in range(320,766,8):
 for cx in range(1588,2354,8):
  q=hash2(cx//8,cy//8);xx=cx+q%5-2;yy=cy+(q>>8)%5-2
  if grass[yy,xx] and distance_to_dirt[yy,xx]<=3 and (q>>13)%100<50:
   stamp(xx,yy,EDGE,'fol',grass,max(-1,min(0,int(g2[yy,xx])-2)))
# Preserve all audited V23 seam endpoints and protected terrain topology.
pairs=json.loads((SRC.parent/'QA/V23_Terrain/forest_seam_pairs.json').read_text())
for n,axis,rr,cc in pairs:
 j=n//24-8;i=n%24-10;rr+=j*600;cc+=i*600
 out[rr,cc]=base[rr,cc]
 out[rr+int(axis=='y'),cc+int(axis=='x')]=base[rr+int(axis=='y'),cc+int(axis=='x')]
changed=np.any(out!=base,axis=2)
assert not (changed&~scope).any()
assert not (changed&~(grass|earth)).any()
assert not (changed&~interior).any()
for name,mask in [('fol',grass),('earth',earth)]:
 assert set(map(tuple,np.unique(out[mask],axis=0))).issubset(set(map(tuple,pal[name])))
def metric(im,mask):
 a=im[mask].astype(float);adj=mask[:,1:]&mask[:,:-1]
 return {'colors':len(np.unique(a,axis=0)),'horiz_change_pct':float(np.mean(np.any(im[:,1:]!=im[:,:-1],axis=2)[adj])*100),'mean_saturation':float(np.mean((a.max(1)-a.min(1))/np.maximum(a.max(1),1))),'mean_luma':float(np.mean(a@np.array([.2126,.7152,.0722])))}
m={'native_grid_world':2,'scope':'FOREST_EXEMPLAR x3160..4719 y620..1539 biome1 only','outside_scope_changed':int((changed&~scope).sum()),'changed_pixels':int(changed.sum()),'source_rgb_shape':list(base.shape),'tiles':{},'samples':{},'max_changed_saturation':float(np.max((out[changed].max(1).astype(float)-out[changed].min(1))/np.maximum(out[changed].max(1),1)))}
for n in T_ALL:
 j=n//24-8;i=n%24-10;p=out[j*600:j*600+600,i*600:i*600+600]
 c=changed[j*600:j*600+600,i*600:i*600+600]
 if c.any():
  assert n in TILES;Image.fromarray(p).save(P/f'landv25{n}.png',optimize=True);m['tiles'][n]=int(c.sum())
for name,mask in [('grass',grass),('road',road),('earth',earth)]:
 m['samples'][name]={label:metric(img,mask) for label,img in [('before',base),('after',out)]}
for axis in ('x','y'):
 for label,im in [('before',base),('after',out)]:
  vals=[]
  for n,a,rr,cc in pairs:
   if a!=axis:continue
   j=n//24-8;i=n%24-10;rr+=j*600;cc+=i*600
   vals.append(int(np.abs(im[rr,cc].astype(int)-im[rr+int(axis=='y'),cc+int(axis=='x')].astype(int)).sum()))
  d=np.asarray(vals);m[f'frozen_forest_{axis}_{label}']={'pairs':len(vals),'mean_abs_rgb_sum':float(d.mean()),'identical':int((d==0).sum())}
# same-coordinate native source composites, NOT engine screenshots
for name,b in [('forest_full',(1580,310,2360,770)),('forest_camera',(1660,370,2180,690)),('floor_macro',(1780,410,1940,580))]:
 a,b0,c,d=b
 xw=c-a;hh=d-b0
 panel=Image.new('RGB',(xw*2+8,hh+25),'#181820');draw=ImageDraw.Draw(panel);draw.text((3,4),'V24 SOURCE',fill='white');draw.text((xw+11,4),'V25 WOODLAND TEST',fill='white')
 panel.paste(Image.fromarray(base[b0:d,a:c]),(0,25));panel.paste(Image.fromarray(out[b0:d,a:c]),(xw+8,25))
 panel.resize((panel.width*2,panel.height*2),Image.Resampling.NEAREST).save(P/f'{name}_ab.png')
(P/'metrics.json').write_text(json.dumps(m,indent=2));print(json.dumps(m,indent=2))
