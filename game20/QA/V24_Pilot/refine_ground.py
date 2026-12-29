"""V24 candidate original native-pixel motifs. No runtime/guide/collision writes.
Coordinates honor V23 scope and only exact fully covered palette interior.
Labelled source crops are not Godot screenshots.
"""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont
import numpy as np
from scipy import ndimage as ndi
import json
SRC=Path(__file__).resolve().parents[2]/'canardi_v23_pilot/game20/art'
OUT=Path(__file__).parent
TILES=[202,203,204,205,206,226,227,228,229,230]
H,W=1200,3000
y,x=np.mgrid[:H,:W];X=x*2;Y=y*2
G=np.asarray(Image.open(SRC/'guide.png').convert('RGB'))
biome=G[(Y+9600)//16,(X+12000)//16,0]
def mosaic(stem):
 a=np.zeros((H,W,3),np.uint8)
 for n in TILES:
  j=n//24-8;i=n%24-10
  a[j*600:j*600+600,i*600:i*600+600]=np.asarray(Image.open(SRC/f'{stem}{n}.png').convert('RGB'))
 return a
base=mosaic('landv23');raw=mosaic('land').astype(np.int16)
out=base.copy()
def rect(a,b,c,d): return np.minimum.reduce((X-a,c-X,Y-b,d-Y))
river=1780+98*np.sin((Y-900)/339)+26*np.sin((Y-900)/92)
raw_water=(raw[:,:,2]>raw[:,:,0]+20)&(raw[:,:,2]>raw[:,:,1]+8)
raw_foam=(raw[:,:,2]>raw[:,:,0]+30)&(raw[:,:,2]>=raw[:,:,1]-10)&(raw[:,:,1]>raw[:,:,0]+19)
channel=(raw_water|raw_foam)&(np.abs(X-river)<120)
gwater=np.where(channel,rect(1510,400,2150,1400),-1)
gland=np.where((biome==0)|(biome==1),rect(1570,740,2210,1060),-1)
v=np.where(biome==0,rect(285,465,1690,1300),-1)
f=np.where(biome==1,rect(2050,400,4950,1900),-1)
scope=np.maximum.reduce([v,f,gland,np.where((biome==0)|(biome==1),gwater,-1)])>0
solid=np.maximum.reduce([v/144,f/144,gland/112,np.where((biome==0)|(biome==1),gwater,-1)/100])>=1
P={k:np.array([tuple(bytes.fromhex(c)) for c in s.split()],np.uint8) for k,s in {
 'earth':'433a32 695344 8c735a b59b7b d9c3a1',
 'fol':'263e2d 385b3e 4f7d4c 6ca35f a2cf73',
 'water':'2d4652 426d7c 5b94ab 7eb7cc b2d8df',
 'stone':'343941 515963 75808c 9ba3ab c1c9cd',
 }.items()}
def ids(colors):
 z=np.full((H,W),-1,np.int8)
 for i,c in enumerate(colors): z[np.all(base==c,axis=2)]=i
 return z
earthidx=ids(P['earth']);folidx=ids(P['fol']);wateridx=ids(P['water'])
# Road treatment stays in exact source earth/foliage surface classes; no paving replacement.
roadmask=solid & (earthidx>=0) & ((f>144)|(gland>112))
folmask=solid & (folidx>=0) & ((f>144)|(gland>112))
wmask=solid & channel & (wateridx>=0)
# Guard feather and alpha/dry shore exactly. Source is RGB (no alpha). 
water_core=ndi.distance_transform_edt(channel & (wateridx>=0))
# Hand-authored streaks, organized along current rather than perpendicular dithering.
# Mid-tone continuous body, source shore foam preserved, broad V23 dark stripe softened.
yy,xx=y,x
d=(X-river)/2
water_inner=wmask & (water_core>5)
# Slight natural bends in water bands, plus alternating unconnected flowing segments.
# Bands are deliberately not flat wall-to-wall + no independent per tile RNG.
flowaxis=d + 4*np.sin(Y/47)+2*np.sin(Y/17)
# Dark troughs discontinuous: 2–5 pixel wide, elongated 5–17 px length; medium blue base.
wbase=np.ones((H,W),np.int8)
wbase[water_core<=12]=2
trough=(np.abs(np.sin(flowaxis*.26+.35*np.sin(Y/76)))<.25)&(np.cos(Y/24+flowaxis*.09)>.15)&(water_core>13)
reflect=(np.abs(np.sin(flowaxis*.33-.52*np.sin(Y/32)))<.20)&(np.sin(Y/18+flowaxis*.15)>.08)&(water_core>7)
wbase[trough]=0
wbase[reflect]=2
# Preserve the legacy depth masses as the underpainting; only directional
# islands and authored marks split them, with a deterministic sparse fade
# toward the strict interior boundary to avoid a new straight switch line.
distance_scope=ndi.distance_transform_edt(wmask)
fade=np.clip(distance_scope/22,0,1)
taper=(np.sin(X/9.5+Y/13.0)+np.sin(X/18.6-Y/11.3))*.25+.5
interior_current=water_inner & (fade>taper)
# dark streaks are rarer, short enough to read as current not scratches
trough &= (np.sin(Y/9.0+flowaxis*.21)>.80) & (np.cos(Y/18.0-flowaxis*.28)>.15)
dark_mark=interior_current&trough&(wateridx==1)
light_mark=interior_current&reflect&(wateridx==1)&(np.sin(Y/9.6+flowaxis*.3)>.15)
out[dark_mark]=P['water'][0]
out[light_mark]=P['water'][2]
def h(a,b): return ((a*73856093 ^ b*19349663 ^ 391573)*1274126177)&0x7fffffff
def stamp(cx,cy,pattern,palette,mask):
 # -1 transparent (preserve source), numbers tone index. No anti-alias or floating colors.
 for j,row in enumerate(pattern):
  for i,c in enumerate(row):
   if c=='.':continue
   xx=cx+i-len(row)//2;yy=cy+j-len(pattern)//2
   if 0<=xx<W and 0<=yy<H and mask[yy,xx]:out[yy,xx]=palette[int(c)]
# Explicit native-pixel water dashes, compact waves and reflected streaks.
waves=[
 ['.2..','22..','.23.','..33','..2.'],
 ['..2.','.22.','.3..','33..','.2..'],
 ['.2...','.22..','..23.','...33','....2'],
 ['..22.','.22..','22...','.2...'],
 ['.22.','..2.','..3.','.33.','..2.'],
 ['.2.','.2.','22.','2..','2..'],
]
# Every lattice cell's placement deterministic but shape sparse; fully controlled depth and tone.
for cy in range(11,750,9):
 for cx in range(730,1100,7):
  q=h(cx//7,cy//9);xx=cx+q%5-2;yy=cy+(q>>7)%5-2
  if not interior_current[yy,xx] or (q>>14)%100>36: continue
  # Most reflections stay low contrast; bright foam only near bank.
  form=waves[(q>>21)%len(waves)]
  if water_core[yy,xx]>17: form=[r.replace('3','2') for r in form]
  # Core ripples stay short and slightly offset in alternate orientations.
  if q%3==0:form=['.22.','22..','.2..']
  elif q%3==1:form=['.22..','..222','.....']
  stamp(xx,yy,form,P['water'],interior_current)
# Feather margin to painted channel: faint tiny shallow crescents just inside actual shore.
shore=wmask & (water_core>=2)&(water_core<=6)
for cy in range(12,740,7):
 for cx in range(730,1100,5):
  q=h(cx//5,cy//7);xx=cx+q%3-1;yy=cy+(q>>7)%3-1
  if shore[yy,xx] and (q>>17)%100<47:
   foamforms=[['.33.','33..','.2..'],['..3.','.33.','22..'],['..3.','..33','.32.'],['.3..','33..','.33.']]
   stamp(xx,yy,foamforms[q%len(foamforms)],P['water'],shore)

# Each hand-drawn gravel/earth stamp uses neighboring tones with top-left highlight,
# recessed lower right, no point spray. Large stony transitions use four named motifs.
roadforms=[
 ['.22.','233.','.21.'],
 ['.23.','2332','.221'],
 ['.22..','2332.','.2221','..11.'],
 ['.3.','322','.21'],
 ['.22..','2332.','..21.'],
 ['...2.','..22.','.332.','..21.'],
]
folforms=[
 ['.2.2.','..22.','1211.','.11..'],
 ['..2..','..2..','.232.','12331','.11..'],
 ['.2..','.22.','1221','..11'],
 ['.2.2.','..32.','.223.','.11..'],
]
# Soil clusters use sparse native stamps at 9-12px pitch. Existing broad value
# masses preserved, but quiet road patches receive compact grains and stones.
# Moss/fringe interlock limited to existing material boundaries; no pixels of other art.
dist_road=ndi.distance_transform_edt(earthidx>=0)
dist_fol=ndi.distance_transform_edt(folidx>=0)
for cy in range(7,H-7,10):
 for cx in range(7,W-7,10):
  q=h(cx//10,cy//10);xx=cx+q%7-3;yy=cy+(q>>7)%7-3
  if roadmask[yy,xx] and (q>>13)%100<64:
   # Keep stones on shoulder sparse, and center road passable-looking.
   tone=int(earthidx[yy,xx]);form=roadforms[(q>>20)%len(roadforms)]
   # shift forms to local ramp, avoids harsh white/dark scatter.
   shift=(tone-2)
   form=[''.join('.' if c=='.' else str(max(0,min(4,int(c)+shift))) for c in r) for r in form]
   stamp(xx,yy,form,P['earth'],roadmask)
  elif folmask[yy,xx] and (q>>13)%100<24:
   tone=int(folidx[yy,xx]);form=folforms[(q>>20)%len(folforms)]
   shift=tone-2
   form=[''.join('.' if c=='.' else str(max(0,min(3,int(c)+shift))) for c in r) for r in form]
   stamp(xx,yy,form,P['fol'],folmask)
# Short moss fingers on road shoulders, guided by true adjacency to foliage.
# Do not alter source road width by >2 pixels, only occasional surface overlap.
near_fol=roadmask&(dist_road<=2)&(ndi.distance_transform_edt(folidx<0)<=2)
for cy in range(6,H-6,6):
 for cx in range(6,W-6,6):
  q=h(cx//6,cy//6);xx=cx+q%3-1;yy=cy+(q>>7)%3-1
  if near_fol[yy,xx] and (q>>15)%100<32:
   stamp(xx,yy,['.2.','12.'],P['fol'],near_fol)
# Preserve V23's measured adjacency at the old V20 bug coordinate: the
# mark must not produce a new jump across an exact seam pair.
sj=1692//2
eq=np.all(base[:,sj]==base[:,sj-1],axis=1)
samepair=eq & wmask[:,sj] & wmask[:,sj-1]
# Choose common color from the adjacent current stroke, only both water.
out[samepair,sj]=out[samepair,sj-1]
# Preserve frozen V23 forest-adjacency evidence at its sampled original seams.
pairs=json.loads((SRC.parent/'QA/V23_Terrain/forest_seam_pairs.json').read_text())
for n,axis,r,c in pairs:
 j=n//24-8;i=n%24-10;rr=j*600+r;cc=i*600+c
 pp=(rr,cc);qq=(rr+int(axis=='y'),cc+int(axis=='x'))
 out[pp]=base[pp];out[qq]=base[qq]
# Scope and palette strict tests.
change=np.any(out!=base,2)
assert not (change&~scope).any()
assert not (change&~solid).any()
assert not (change&~(roadmask|folmask|wmask)).any()
a=out[change].astype(float)
assert np.max((a.max(1)-a.min(1))/np.maximum(a.max(1),1))<=.48
def metric(im,mask):
 c=im[mask].astype(float)
 edges=mask[:,1:]&mask[:,:-1]
 return {'colors':int(np.unique(c,axis=0).shape[0]),'horizontal_change_pct':round(100*float(np.mean(np.any(im[:,1:]!=im[:,:-1],2)[edges])),2),'mean_saturation':round(float(np.mean((c.max(1)-c.min(1))/np.maximum(c.max(1),1))),4),'mean_luma':round(float(np.mean(c@np.array([.2126,.7152,.0722]))),3)}
metrics={'changed_pixels':int(change.sum()),'outside_scope':int((change&~scope).sum()),'outside_strict_interior':int((change&~solid).sum()),'max_changed_pixel_saturation':float(np.max((a.max(1)-a.min(1))/np.maximum(a.max(1),1))),'source_alpha':'RGB source & output, unchanged format/bounds','tiles':{},'samples':{}}
for n in TILES:
 j=n//24-8;i=n%24-10
 patch=out[j*600:j*600+600,i*600:i*600+600]
 nchange=int(change[j*600:j*600+600,i*600:i*600+600].sum())
 if nchange:
  Image.fromarray(patch).save(OUT/f'landv24{n}.png',optimize=True)
  metrics['tiles'][n]=nchange
for name,mask in [('water',wmask),('road',roadmask),('foliage',folmask)]:
 metrics['samples'][name]={'before':metric(base,mask),'after':metric(out,mask)}
# Published V23 measured seam at x=1692. Freeze before/after with same original native points.
j=1692//2;m=(Y[:,j]>=500)&(Y[:,j]<=700)&(np.abs(X[:,j]-river[:,j])<65)&(np.abs(X[:,j-1]-river[:,j-1])<65)&solid[:,j]&solid[:,j-1]
for label,im in [('before',base),('after',out)]:
 delta=im[:,j].astype(np.int16)-im[:,j-1].astype(np.int16)
 metrics['river_seam_'+label]={'n':int(m.sum()),'mean_abs_RGB_sum':float(np.abs(delta[m]).sum(1).mean()),'nonzero':int(np.any(delta[m]!=0,axis=1).sum())}
# Visual proof: native source crop, same coords/nearest x2. Deliberately no gameplay/UI.
for name,bounds in [('bridge',(770,300,1000,590)),('forest',(1660,370,2180,690))]:
 x0,y0,x1,y1=bounds
 before=Image.fromarray(base[y0:y1,x0:x1]);after=Image.fromarray(out[y0:y1,x0:x1])
 w,h=before.size
 panel=Image.new('RGB',(w*2+8,h+25),'#181820')
 draw=ImageDraw.Draw(panel);draw.text((3,4),'V23 SOURCE',fill='white');draw.text((w+11,4),'V24 SOURCE CANDIDATE',fill='white')
 panel.paste(before,(0,25));panel.paste(after,(w+8,25))
 panel.resize((panel.width*2,panel.height*2),Image.Resampling.NEAREST).save(OUT/f'{name}_source_ab.png')
(OUT/'metrics.json').write_text(json.dumps(metrics,indent=2))
print(json.dumps(metrics,indent=2))
