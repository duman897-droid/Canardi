"""V26 Gökçay / village material border pilot, source RGB only.
Preserves V25 forest, collision, guide, scope and measured seam pairs.
Author-created pixel forms, no external assets; native pitch 1px = 2 world px.
"""
from pathlib import Path
from PIL import Image,ImageDraw
import numpy as np,json
from scipy import ndimage as ndi
P=Path(__file__).resolve().parent
SRC=P.parents[1]/'integrated/game20/art'
TILES=[202,203,204,205,206,226,227,228,229,230]
H,W=1200,3000
y,x=np.mgrid[:H,:W];X=x*2;Y=y*2
G=np.asarray(Image.open(SRC/'guide.png').convert('RGB'))
biome=G[(Y+9600)//16,(X+12000)//16,0]
def mosaic(stems):
 a=np.zeros((H,W,3),np.uint8)
 for n in TILES:
  j=n//24-8;i=n%24-10
  for s in stems:
   p=SRC/f'{s}{n}.png'
   if p.exists():break
  a[j*600:j*600+600,i*600:i*600+600]=np.asarray(Image.open(p).convert('RGB'))
 return a
base=mosaic(['landv25','landv24','landv23']);out=base.copy()
raw=mosaic(['land']).astype(np.int16)
def rect(a,b,c,d):return np.minimum.reduce([X-a,c-X,Y-b,d-Y])
river=1780+98*np.sin((Y-900)/339)+26*np.sin((Y-900)/92)
raw_water=(raw[:,:,2]>raw[:,:,0]+20)&(raw[:,:,2]>raw[:,:,1]+8)
raw_foam=(raw[:,:,2]>raw[:,:,0]+30)&(raw[:,:,2]>=raw[:,:,1]-10)&(raw[:,:,1]>raw[:,:,0]+19)
channel=(raw_water|raw_foam)&(abs(X-river)<120)
gwater=np.where(channel,rect(1510,400,2150,1400),-1)
gland=np.where((biome==0)|(biome==1),rect(1570,740,2210,1060),-1)
v=np.where(biome==0,rect(285,465,1690,1300),-1)
forest=(X>=3160)&(X<4720)&(Y>=620)&(Y<1540)&(biome==1)
scope=(v>0)|(gland>0)|((gwater>0)&((biome==0)|(biome==1)))
solid=(v>=144)|(gland>=112)|((gwater>=100)&((biome==0)|(biome==1)))
pal={k:np.array([tuple(bytes.fromhex(c)) for c in v.split()],np.uint8) for k,v in {'earth':'433a32 695344 8c735a b59b7b d9c3a1','fol':'263e2d 385b3e 4f7d4c 6ca35f a2cf73','water':'2d4652 426d7c 5b94ab 7eb7cc b2d8df','stone':'343941 515963 75808c 9ba3ab c1c9cd'}.items()}
def ids(name):
 a=np.full((H,W),-1,np.int8)
 for i,c in enumerate(pal[name]):a[np.all(base==c,axis=2)]=i
 return a
earthidx=ids('earth');folidx=ids('fol');wateridx=ids('water');stoneidx=ids('stone')
wmask=solid&scope&channel&(wateridx>=0)&~forest
# Work only exact old blue channel. Preserve one native pixel at straight shore.
# Existing measured palette/feather boundary untouched.
water_core=ndi.distance_transform_edt(channel&(wateridx>=0))
water_clearance=ndi.distance_transform_edt(wmask)
hband=np.sin(Y/31+np.sin(X/43))*.5+np.cos(X/18-Y/25)*.5
current=wmask&(water_core>=5)&(water_clearance>(3+3*hband))
bank=wmask&(water_core>=2)&(water_core<=7)&(water_clearance>2)
def hash2(a,b):return ((a*73856093^b*19349663^592367)*1274126177)&0x7fffffff
def stamp(cx,cy,pattern,name,mask,mir=False,shift=0):
 for j,row in enumerate(pattern):
  if mir:row=row[::-1]
  for i,c in enumerate(row):
   if c=='.':continue
   xx=cx+i-len(row)//2;yy=cy+j-len(pattern)//2
   if 0<=xx<W and 0<=yy<H and mask[yy,xx]:
    out[yy,xx]=pal[name][max(0,min(4,int(c)+shift))]
# 5 hand-pixel stepped, gently curving flow fragments; widths 3–10, depth 2–5.
# Brightest interior tone 3 used sparingly. No interior tone 0 or dark veins.
# Forms have sideways sheen while moving with longitudinal flow arrangement.
FLOW=[
 ['...222...','..22222..','2222.222.','22.....2.'],
 ['.....22..','..222222.','2222...22','.22......'],
 ['...22....','..22222..','.222..222','22....11.'],
 ['....222...','..2222222.','222....222','.2........'],
 ['.222....','222222..','2...222.','.....22.'],
 ['...22.....','..2222....','22...222..','......222.'],
]
GLINT=[
 ['...33.','..332.','.22...'],
 ['.33...','33222.','...22.'],
 ['..33...','...332.','....22.'],
 ['..332.','.332..','22....'],
]
# Base is retained but broad tonal blocks get interlocking, shallow-colored
# islands; motifs in deeper interior are mid-to-upper blue, not black scratches.
for cy in range(205,698,11):
 for cx in range(740,1080,13):
  q=hash2(cx//13,cy//11);xx=cx+q%9-4;yy=cy+(q>>8)%7-3
  if not current[yy,xx]:continue
  i=int(wateridx[yy,xx]);d=water_core[yy,xx]
  if i in (1,2) and (q>>15)%100<(57 if d>12 else 44):
   f=FLOW[(q>>21)%len(FLOW)]
   # reverse interlock in shallow tone 2, avoid blank due same-value stamp.
   if i==2:f=[r.translate(str.maketrans({'2':'1','1':'2'})) for r in f]
   stamp(xx,yy,f,'water',current,bool(q%2))
   if d<19 and (q>>18)%9==0:
    stamp(xx+2,yy-1,GLINT[(q>>24)%len(GLINT)],'water',current& (water_core<20),False)
# Shore foam: preserve actual water silhouette and 1px outer boundary. Existing
# overbright isolated stipple reduces only when surrounded by lighter shallows.
white=(wateridx==4)&bank
white_neighbors=ndi.convolve((wateridx==4).astype(np.int8),np.ones((3,3),np.int8),mode='constant')
isolated=white&(white_neighbors<=2)&(water_core>=3)
out[isolated]=pal['water'][3]
# Crescents connect along shore as short coherent fragments, 2-6 native px.
FOAM=[
 ['.3..','34..','.44.','..33'],
 ['..3.','.44.','33..','2...'],
 ['.3..','44..','.43.','..2.'],
 ['..3.','.43.','.44.','33..'],
 ['..33.','.443.','44...','3....'],
]
for cy in range(205,700,6):
 for cx in range(742,1080,5):
  q=hash2(cx//5+47,cy//6+29);xx=cx+q%3-1;yy=cy+(q>>8)%3-1
  if bank[yy,xx] and (q>>15)%100<52:
   # Side-specific crest placement, highlight is in shallow water, never over land.
   stamp(xx,yy,FOAM[(q>>21)%len(FOAM)],'water',bank,X[yy,xx]>river[yy,xx])
# Village/bridge material edges. Existing texture and stone silhouettes unchanged.
# Replace only tiny surface pixels in the original material rim, never a broad
# road/grass shape. All stones, road geometry guide and collision remain.
land=solid&scope&~forest&~channel
stone=(stoneidx>=0)&land
earth=(earthidx>=0)&land
fol=(folidx>=0)&land
dstone=ndi.distance_transform_edt(stoneidx<0)
dearth=ndi.distance_transform_edt(earthidx<0)
dfol=ndi.distance_transform_edt(folidx<0)
stone_inside=ndi.distance_transform_edt(stoneidx>=0)
# Native 2–5 pixel chips with upper-left lit face and lower-right contact.
# Add sparse neutral stony flecks just outside existing paving in *earth* only;
# chipped small edges break clean stone outlines without changing their hull.
GRAVEL=[
 ['.2..','233.','.221','..1.'],
 ['.23..','2332.','.221.','..1..'],
 ['.2.2.','23332','.221.'],
 ['.23.','2332','.221'],
 ['..2..','.233.','23321','.221.'],
]
# Earth tonal crumb stamps, 2–4 native width, along real dirt/grass edge.
SOIL=[
 ['.2..','233.','.221'],
 ['.233','2332','.221'],
 ['.23.','2332','.21.'],
]
MOSS=[
 ['.3..','233.','.221'],
 ['.23.','2332','.22.'],
 ['.2.3','.333','221.'],
]
# The material transition uses existing masks and narrow local adjacency.
# Cool blue pavers alone aren't whole stone classifications, because warm
# pavers use the earth ramp. Recover actual broad pavement extent via density
# and fill holes. This prevents placing gray chips *inside* brown paving stones.
paving_density=ndi.uniform_filter((stoneidx>=0).astype(np.float32),size=17)
paving_field=ndi.binary_closing(paving_density>.14,structure=np.ones((9,9),bool))
paving_field=ndi.binary_fill_holes(paving_field)
paveto=ndi.distance_transform_edt(~paving_field)
pavein=ndi.distance_transform_edt(paving_field)
stone_gravel=earth&~paving_field&(paveto<=8)&(paveto>=1)&(dstone<=10)
earth_rim=earth&~paving_field&(dfol<=5)
grass_rim=fol&(dearth<=5)
stone_rim=stone&(pavein<=6)&(stone_inside<=4)&(dearth<=3)
for cy in range(230,655,7):
 for cx in range(145,1105,7):
  q=hash2(cx//7+8,cy//7+17);xx=cx+q%5-2;yy=cy+(q>>7)%5-2
  if stone_gravel[yy,xx] and (q>>14)%100<49:
   stamp(xx,yy,GRAVEL[(q>>20)%len(GRAVEL)],'stone',stone_gravel,False,-1 if (q%3) else 0)
  elif earth_rim[yy,xx] and (q>>14)%100<37:
   tone=int(earthidx[yy,xx]);stamp(xx,yy,SOIL[(q>>20)%len(SOIL)],'earth',earth_rim,False,max(-1,min(1,tone-2)))
  elif grass_rim[yy,xx] and (q>>14)%100<44:
   tone=int(folidx[yy,xx]);stamp(xx,yy,MOSS[(q>>20)%len(MOSS)],'fol',grass_rim,False,max(-1,min(0,tone-2)))
  elif stone_rim[yy,xx] and (q>>14)%100<40:
   tone=int(stoneidx[yy,xx]);stamp(xx,yy,GRAVEL[(q>>20)%len(GRAVEL)],'stone',stone_rim,False,max(-1,min(1,tone-2)))
# Freeze exact old seam endpoints, no new color difference at audited V23/V24 line.
sj=1692//2
mask=(Y[:,sj]>=500)&(Y[:,sj]<=700)&(abs(X[:,sj]-river[:,sj])<65)&(abs(X[:,sj-1]-river[:,sj-1])<65)
out[mask,sj]=base[mask,sj];out[mask,sj-1]=base[mask,sj-1]
pairs=json.loads((SRC.parent/'QA/V23_Terrain/forest_seam_pairs.json').read_text())
for n,axis,rr,cc in pairs:
 j=n//24-8;i=n%24-10;rr+=j*600;cc+=i*600
 out[rr,cc]=base[rr,cc];out[rr+int(axis=='y'),cc+int(axis=='x')]=base[rr+int(axis=='y'),cc+int(axis=='x')]
changed=np.any(out!=base,axis=2)
assert not (changed&~scope).any()
assert not (changed&~solid).any()
assert not (changed&forest).any()
assert not (changed&~(wmask|stone_gravel|earth_rim|grass_rim|stone_rim)).any()
a=out[changed].astype(float);assert np.max((a.max(1)-a.min(1))/np.maximum(a.max(1),1))<=.48
def metric(im,mask):
 a=im[mask].astype(float);adj=mask[:,1:]&mask[:,:-1]
 return {'colors':len(np.unique(a,axis=0)),'horiz_change_pct':float(np.mean(np.any(im[:,1:]!=im[:,:-1],axis=2)[adj])*100),'mean_saturation':float(np.mean((a.max(1)-a.min(1))/np.maximum(a.max(1),1))),'mean_luma':float(np.mean(a@np.array([.2126,.7152,.0722])))}
m={'change_native':int(changed.sum()),'outside_scope':int((changed&~scope).sum()),'outside_strict_interior':int((changed&~solid).sum()),'forest_exemplar_changed':int((changed&forest).sum()),'source_rgb_shape':list(base.shape),'max_changed_saturation':float(np.max((a.max(1)-a.min(1))/np.maximum(a.max(1),1))),'tiles':{},'samples':{}}
for n in TILES:
 j=n//24-8;i=n%24-10;p=out[j*600:j*600+600,i*600:i*600+600];c=changed[j*600:j*600+600,i*600:i*600+600]
 if c.any():
  Image.fromarray(p).save(P/f'landv26{n}.png',optimize=True);m['tiles'][n]=int(c.sum())
for name,msk in [('water',wmask),('shore',bank),('stone_gravel_edge',stone_gravel),('earth_rim',earth_rim),('grass_rim',grass_rim)]:
 m['samples'][name]={'pixels_changed':int((changed&msk).sum()),'before':metric(base,msk),'after':metric(out,msk)}
for label,im in [('before',base),('after',out)]:
 d=im[:,sj].astype(int)-im[:,sj-1].astype(int)
 m[f'river_seam_{label}']={'pairs':int(mask.sum()),'nonzero':int(np.any(d[mask]!=0,axis=1).sum()),'mean_abs_rgb':float(np.abs(d[mask]).sum(1).mean())}
 for axis in ('x','y'):
  vals=[]
  for n,a,rr,cc in pairs:
   if a!=axis:continue
   j=n//24-8;i=n%24-10;rr+=j*600;cc+=i*600
   vals.append(int(np.abs(im[rr,cc].astype(int)-im[rr+int(axis=='y'),cc+int(axis=='x')].astype(int)).sum()))
  d=np.asarray(vals);m[f'frozen_forest_{axis}_{label}']={'pairs':len(vals),'mean_abs_rgb_sum':float(d.mean()),'identical':int((d==0).sum())}
for name,b in [('bridge',(770,300,1000,590)),('village',(350,315,710,630)),('stone_edge',(340,340,590,490))]:
 a,b0,c,d=b;w=c-a;h=d-b0
 panel=Image.new('RGB',(w*2+8,h+25),'#181820');draw=ImageDraw.Draw(panel);draw.text((3,4),'V25 SOURCE',fill='white');draw.text((w+11,4),'V26 PILOT ART',fill='white')
 panel.paste(Image.fromarray(base[b0:d,a:c]),(0,25));panel.paste(Image.fromarray(out[b0:d,a:c]),(w+8,25))
 panel.resize((panel.width*2,panel.height*2),Image.Resampling.NEAREST).save(P/f'{name}_ab.png')
(P/'metrics.json').write_text(json.dumps(m,indent=2));print(json.dumps(m,indent=2))
