"""V27_P0 original native terrain material study from exact V26 integrated source.
No geometry, route, source or runtime file writes. Output RGB 600x600 tiles.
Art directed discrete 3-tone grass, cool restrained paving, navy-teal river.
"""
from pathlib import Path
from PIL import Image,ImageDraw
import numpy as np,json
from scipy import ndimage as ndi
P=Path(__file__).resolve().parent
SRC=P.parents[1]/'canardi_v26_pilot/integrated/game20/art'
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
base=mosaic(['landv26','landv25','landv24','landv23']);raw=mosaic(['land']).astype(np.int16);out=base.copy()
def rect(a,b,c,d):return np.minimum.reduce([X-a,c-X,Y-b,d-Y])
river=1780+98*np.sin((Y-900)/339)+26*np.sin((Y-900)/92)
rw=(raw[:,:,2]>raw[:,:,0]+20)&(raw[:,:,2]>raw[:,:,1]+8)
rf=(raw[:,:,2]>raw[:,:,0]+30)&(raw[:,:,2]>=raw[:,:,1]-10)&(raw[:,:,1]>raw[:,:,0]+19)
channel=(rw|rf)&(abs(X-river)<120)
v=np.where(biome==0,rect(285,465,1690,1300),-1)
f=np.where(biome==1,rect(2050,400,4950,1900),-1)
gland=np.where((biome==0)|(biome==1),rect(1570,740,2210,1060),-1)
gwater=np.where(channel&((biome==0)|(biome==1)),rect(1510,400,2150,1400),-1)
scope=np.maximum.reduce([v,f,gland,gwater])>0
solid=np.maximum.reduce([v/144,f/144,gland/112,gwater/100])>=1
def smooth(q):q=np.clip(q,0,1);return q*q*(3-2*q)
# Continuous feather strictly inside the previously approved area. To avoid
# isolated recolored feather spots, only change existing exact palette material
# pixels in the strict interior, with an additional 28-world transition.
weight=smooth(np.maximum.reduce([(v-144)/34,(f-144)/34,(gland-112)/28,(gwater-100)/34]))
oldpal={k:np.array([tuple(bytes.fromhex(c)) for c in v.split()],np.uint8) for k,v in {'earth':'433a32 695344 8c735a b59b7b d9c3a1','fol':'263e2d 385b3e 4f7d4c 6ca35f a2cf73','water':'2d4652 426d7c 5b94ab 7eb7cc b2d8df','stone':'343941 515963 75808c 9ba3ab c1c9cd'}.items()}
# New original materials. Dark water has readable teal, navy and green-cyan
# (no clear white/soft scratches on the surface). Grass 3 shared tones.
newpal={k:np.array([tuple(bytes.fromhex(c)) for c in v.split()],np.uint8) for k,v in {'grass':'294b35 416b3a 669548','river':'1d3e47 2a515d 3b6571 537c83 779b9c','paver':'303942 45535c 63747f 8799a2 a8b9bc','warm':'303942 524b42 786751 99876b bba184'}.items()}
def ids(name):
 a=np.full((H,W),-1,np.int8)
 for i,c in enumerate(oldpal[name]):a[np.all(base==c,axis=2)]=i
 return a
gi=ids('fol');ei=ids('earth');si=ids('stone');wi=ids('water')
# Existing material silhouettes and water/channel mask: never move grass into earth.
grass=scope&solid&(gi>=0)&~channel
water=scope&solid&channel&(wi>=0)
stone=(si>=0)&(v>=144)&~channel
density=ndi.uniform_filter((si>=0).astype(np.float32),size=17)
pfield=ndi.binary_fill_holes(ndi.binary_closing(density>.14,structure=np.ones((9,9),bool)))
warm=(ei>=0)&(v>=144)&~channel&pfield
pavers=stone|warm
# Dark crevices, cooler face planes; retain exact polygons/subpixel dimensions.
out[stone]=newpal['paver'][si[stone]]
out[warm]=newpal['warm'][ei[warm]]
# Three-tone grass with real forest trunk-local contacts rather than broad
# unrelated camouflage/random texture. Base midtone, sparse lit blades, dark
# only under existing crown roots and discrete planted cluster bases.
shade=np.zeros((H,W),np.float32)
for d in json.loads((SRC.parent/'QA/V23_Terrain/forest_props.json').read_text()):
 if not d['k'].startswith('crown'):continue
 px,py=d['p'];h=d['h']
 x0=max(0,int((px-h*.8)/2));x1=min(W,int((px+h*.8)/2)+1)
 y0=max(0,int((py-h*.42)/2));y1=min(H,int((py+h*.42)/2)+1)
 if x0>=x1 or y0>=y1:continue
 xx=X[y0:y1,x0:x1];yy=Y[y0:y1,x0:x1]
 ex=((xx-px-h*.12)/(h*.34))**2+((yy-py-h*.06)/(h*.14))**2
 shade[y0:y1,x0:x1]=np.maximum(shade[y0:y1,x0:x1],np.exp(-ex))
# Old village shaded grass retained only where a local consensus previously
# recorded a true dark contact, not swathes driven by fine texture.
old_shadow=ndi.uniform_filter((gi<=1).astype(np.float32)*(gi>=0),size=7)
# Break geometric shadow ovals using root-direction modulation. Compact,
# irregular shade islands under actual trees, not unmotivated camouflage.
shade_rim=(np.sin(X/9.5+np.cos(Y/18))*.12+np.cos(Y/8.5+X/16)*.10)
dark=grass&(((shade+shade_rim)>.74)|((v>0)&(old_shadow>.87)))
out[grass]=newpal['grass'][1];out[dark]=newpal['grass'][0]
def hash2(a,b):return ((a*73856093^b*19349663^620471)*1274126177)&0x7fffffff
def stamp(cx,cy,form,palette,mask,mir=False):
 for j,row in enumerate(form):
  if mir:row=row[::-1]
  for i,c in enumerate(row):
   if c=='.':continue
   xx=cx+i-len(row)//2;yy=cy+j-len(form)//2
   if 0<=xx<W and 0<=yy<H and mask[yy,xx]:out[yy,xx]=palette[int(c)]
# Rooted stems with dark underblade contacts, bright tips, natural two/three-way
# silhouette. Tiny sparse stems, not disembodied dots; longer short grasses in
# damp shade and trail shoulders. Runtime Y-sorted foliage remains separate.
MINI=[
 ['.2..','12.2','.112','.00.'],
 ['..2.','.21.','.11.','..0.'],
 ['.2.2','.212','.111','..0.'],
 ['2...','21.2','.112','.00.'],
 ['.22.','.12.','.10.','..0.'],
 ['...2','.2.1','.121','..10','..0.'],
]
LONG=[
 ['..2....','..2.2..','..212..','.12112.','.11121.','0111110','..000..'],
 ['..2.....','..21..2.','.221.21.','.121211.','..11111.','.011110.','...000..'],
 ['...2...','..21..2','..211.1','.121121','.111110','..000..'],
 ['.....2.','..2..1.','..21.21','.212111','..11110','.01100.'],
]
# Coherent habitat modulation influences stamp density but doesn't repaint a
# whole area into a puzzle of green swatches.
dist_to_soil=ndi.distance_transform_edt(gi>=0)
for cy in range(8,H-8,10):
 for cx in range(8,W-8,10):
  q=hash2(cx//10,cy//10);xx=cx+q%7-3;yy=cy+(q>>8)%7-3
  if not grass[yy,xx] or dist_to_soil[yy,xx]<2:continue
  hab=np.sin(xx/41+np.cos(yy/54))*.6+np.cos(yy/37+np.sin(xx/68))*.4
  shade_here=shade[yy,xx]
  edge=dist_to_soil[yy,xx]<8
  dense=(f[yy,xx]>0 and (hab>.15 or edge))
  chance=76 if dense else (40 if f[yy,xx]>0 else 32)
  if shade_here>.50:chance=24
  if (q>>14)%100>=chance:continue
  use_long=dense and shade_here<.72 and (q>>22)%3!=0
  forms=LONG if use_long else MINI
  stamp(xx,yy,forms[(q>>19)%len(forms)],newpal['grass'],grass,bool(q%2))
# Add sparse low-profile rooted blades and foliage clusters near the route shoulder,
# never in path pixels. 2–3 native px between larger stems keeps a calm surface.
for cy in range(8,H-8,7):
 for cx in range(8,W-8,7):
  q=hash2(cx//7+41,cy//7-29);xx=cx+q%5-2;yy=cy+(q>>8)%5-2
  if not grass[yy,xx] or dist_to_soil[yy,xx]<2:continue
  h=np.sin(xx/38+np.cos(yy/66))*.7+np.cos(yy/53)*.3
  if h>.28 and (q>>15)%100<23:
   stamp(xx,yy,['.2.','12.','.10'],newpal['grass'],grass)
# Ground-leaf clumps in damp clearings, designed silhouette 7–13 native
# pixels. Denser groups near actual canopy margins and soil edges, with
# intervening quiet floor. All stems anchor to a darker foot.
CLUMPS=[
 ['...2...2....','...21..21...','..221..211..','.12121.212..','.2121212121.','..121111121.','.11111111110','..00111000..','....000.....'],
 ['.....2..2...','..2..21.21..','..21.211211.','.221121121..','.1212111111.','..111111121.','.11111111110','..00111000..','....000.....'],
 ['..2....2....','..21..221...','..211.211...','.121212111..','.2111212111.','..111111111.','.1111111110.','..00111000..','....000.....'],
 ['.....2......','..2..21...2.','..21.211..21','.1212121.211','..211111111.','.11111111110','..00111000..','....000.....'],
]
for cy in range(8,H-8,15):
 for cx in range(8,W-8,15):
  q=hash2(cx//15+31,cy//15-71);xx=cx+q%9-4;yy=cy+(q>>8)%9-4
  if not grass[yy,xx] or dist_to_soil[yy,xx]<3:continue
  hab=np.sin(xx/38+np.cos(yy/50))*.6+np.cos(yy/35+np.sin(xx/63))*.4
  in_forest=f[yy,xx]>0
  propedge=.22<shade[yy,xx]<.7
  chance=70 if in_forest and (hab>.12 or propedge or dist_to_soil[yy,xx]<10) else (24 if in_forest else 9)
  if (q>>15)%100<chance:
   stamp(xx,yy,CLUMPS[(q>>21)%len(CLUMPS)],newpal['grass'],grass,bool(q%2))
# River: deep teal/navy base and smooth native depth, no old high-frequency white.
# Preserve actual source water/shore shape. Only small low-contrast flow glints
# across the current. Near-bank foam remains compact intentional crescents.
depth=ndi.distance_transform_edt(channel&(wi>=0))
clearance=ndi.distance_transform_edt(water)
gentle=4*np.sin(Y/42+np.sin(X/61))+2*np.cos(Y/24)
newindex=np.ones((H,W),np.int8)
newindex[depth<8+gentle*.3]=2
# Dark center core expressed in broad deep water, no disconnected random camo.
flowaxis=(X-river)/2+5*np.sin(Y/48)+3*np.sin(Y/19)
newindex[(depth>19+gentle*.8)&(np.abs(flowaxis)<18+5*np.sin(Y/65))]=0
# Shallow bands interrupted by sculpted flow pockets, not perfectly straight.
scallop=(np.sin(Y/19+flowaxis*.15)*.6+np.cos(Y/32-flowaxis*.2)*.4)
newindex[(depth>8)&(depth<15)&(scallop>.39)]=2
newindex[(depth>4)&(depth<10)&(scallop<-.31)]=1
newindex[depth<=2]=3
out[water]=newpal['river'][newindex[water]]
current=water&(depth>=5)&(clearance>3)
bank=water&(depth>=1)&(depth<=6)&(clearance>=2)
FLOW=[
 ['..222.','.2222.','22....'],
 ['...222.','.22222.','22.....'],
 ['..22..','.22222','22....'],
 ['...222.','22222..','22.....'],
 ['.222..','22222.','...22.'],
 ['..2222.','22222..','22.....'],
]
for cy in range(207,700,11):
 for cx in range(740,1080,13):
  q=hash2(cx//13+6,cy//11);xx=cx+q%9-4;yy=cy+(q>>8)%7-3
  if not current[yy,xx] or (q>>15)%100>=55:continue
  t=int(newindex[yy,xx]);form=FLOW[(q>>21)%len(FLOW)]
  # ripple one neighboring color, never white. Width native 3–7, no long veins.
  if t==0:form=[r.replace('2','1') for r in form]
  if t==2:form=[r.replace('2','1') for r in form]
  stamp(xx,yy,form,newpal['river'],current,bool(q%2))
FOAM=[
 ['.3..','33..','.43.','..2.'],
 ['..3.','.43.','33..','2...'],
 ['.3..','34..','.33.','..2.'],
 ['..3.','.33.','.43.','33..'],
]
for cy in range(206,700,9):
 for cx in range(742,1079,5):
  q=hash2(cx//5+47,cy//9+29);xx=cx+q%3-1;yy=cy+(q>>8)%3-1
  if bank[yy,xx] and (q>>15)%100<48:
   stamp(xx,yy,FOAM[(q>>21)%len(FOAM)],newpal['river'],bank,X[yy,xx]>river[yy,xx])
# Preserve original far field feather, no off-scope color or shared tile edge seam.
# Grass/stone water scope all exact old material class only. No change to road or water geometry.
changes=np.any(out!=base,2)
a=out[changes].astype(float);wa=weight[changes,None]
out[changes]=np.rint(base[changes].astype(float)*(1-wa)+a*wa).astype(np.uint8)
# Frozen evidence: preserve exact pixel pair differences in old 101 river seam
# while recoloring. Equal old pair ⇒ common candidate hue; nonzero old pairs
# ⇒ apply same RGB delta to both. This avoids a pale line in darker water.
sj=1692//2
rm=(Y[:,sj]>=500)&(Y[:,sj]<=700)&(abs(X[:,sj]-river[:,sj])<65)&(abs(X[:,sj-1]-river[:,sj-1])<65)
for rr in np.where(rm)[0]:
 p=(rr,sj-1);q=(rr,sj)
 if not (water[p] and water[q]):continue
 delta=out[p].astype(int)-base[p].astype(int)
 if not np.any(delta):continue
 cand=base[q].astype(int)+delta
 if np.all((cand>=0)&(cand<=255)):out[q]=cand.astype(np.uint8)
 else:out[p]=base[p];out[q]=base[q]
# Same baseline adjacency freeze for the 468 known forest seams. Use exact
# before pair endpoints for differences to maintain measured legacy evidence.
pairs=json.loads((SRC.parent/'QA/V23_Terrain/forest_seam_pairs.json').read_text())
for n,axis,rr,cc in pairs:
 j=n//24-8;i=n%24-10;rr+=j*600;cc+=i*600
 p=(rr,cc);q=(rr+int(axis=='y'),cc+int(axis=='x'))
 # Some endpoints are path/varying soil. Preserve both exactly.
 out[p]=base[p];out[q]=base[q]
changed=np.any(out!=base,axis=2)
assert not (changed&~scope).any()
assert not (changed&~solid).any()
assert not (changed&~(grass|water|pavers)).any()
def metric(im,mask):
 a=im[mask].astype(float);adj=mask[:,1:]&mask[:,:-1]
 lum=a@np.array([.2126,.7152,.0722])
 return {'colors':len(np.unique(a,axis=0)),'horiz_change_pct':float(np.mean(np.any(im[:,1:]!=im[:,:-1],axis=2)[adj])*100),'mean_saturation':float(np.mean((a.max(1)-a.min(1))/np.maximum(a.max(1),1))),'mean_luma':float(lum.mean()),'p10_luma':float(np.percentile(lum,10))}
m={'change_native':int(changed.sum()),'outside_scope':int((changed&~scope).sum()),'outside_strict_interior':int((changed&~solid).sum()),'source_rgb_shape':list(base.shape),'grayscale_legend':'p10 = native source luminance percentile; not engine full frame','tiles':{},'samples':{},'static_bright_before':int((water&(base[:,:,0]>=115)&(base[:,:,2]>=155)).sum()),'static_bright_after':int((water&(out[:,:,0]>=115)&(out[:,:,2]>=155)).sum())}
m['static_bright_reduction_pct']=100*(1-m['static_bright_after']/max(1,m['static_bright_before']))
for n in TILES:
 j=n//24-8;i=n%24-10;p=out[j*600:j*600+600,i*600:i*600+600];c=changed[j*600:j*600+600,i*600:i*600+600]
 if c.any():
  Image.fromarray(p).save(P/f'landv27{n}.png',optimize=True);m['tiles'][n]=int(c.sum())
for name,msk in [('water',water),('water_core',water&(depth>=8)&(weight>=.999)),('forest_grass',grass&(f>=144)),('village_grass',grass&(v>=144)),('pavers',pavers)]:
 m['samples'][name]={'pixels_changed':int((changed&msk).sum()),'before':metric(base,msk),'after':metric(out,msk)}
for label,im in [('before',base),('after',out)]:
 d=im[:,sj].astype(int)-im[:,sj-1].astype(int)
 m[f'river_seam_{label}']={'pairs':int(rm.sum()),'nonzero':int(np.any(d[rm]!=0,axis=1).sum()),'mean_abs_rgb':float(np.abs(d[rm]).sum(1).mean())}
 for axis in ('x','y'):
  vals=[]
  for n,a,rr,cc in pairs:
   if a!=axis:continue
   j=n//24-8;i=n%24-10;rr+=j*600;cc+=i*600
   vals.append(int(np.abs(im[rr,cc].astype(int)-im[rr+int(axis=='y'),cc+int(axis=='x')].astype(int)).sum()))
  d=np.asarray(vals);m[f'frozen_forest_{axis}_{label}']={'pairs':len(vals),'mean_abs_rgb_sum':float(d.mean()),'identical':int((d==0).sum())}
for name,b in [('bridge',(770,300,1000,590)),('village',(350,315,710,630)),('square',(430,385,650,510)),('forest',(1660,370,2180,690))]:
 a,b0,c,d=b;w=c-a;h=d-b0
 panel=Image.new('RGB',(w*2+8,h+25),'#181820');draw=ImageDraw.Draw(panel);draw.text((3,4),'V26 SOURCE',fill='white');draw.text((w+11,4),'V27 P0 RASTER',fill='white')
 panel.paste(Image.fromarray(base[b0:d,a:c]),(0,25));panel.paste(Image.fromarray(out[b0:d,a:c]),(w+8,25))
 panel.resize((panel.width*2,panel.height*2),Image.Resampling.NEAREST).save(P/f'{name}_ab.png')
(P/'metrics.json').write_text(json.dumps(m,indent=2));print(json.dumps(m,indent=2))
