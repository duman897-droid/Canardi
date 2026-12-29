"""Narrow R3 source correction; exact R2 parent unchanged. Village grass and
Gökçay only, preserve forest, paving, road, deck, collision and guide."""
from pathlib import Path
from PIL import Image, ImageDraw
import numpy as np,json
from scipy import ndimage as ndi
P=Path(__file__).resolve().parent
SRC=P.parents[2]/'canardi_v26_pilot/integrated/game20/art'
R2=P.parent
TILES=[202,203,204,205,206,226,227,228,229,230]
H,W=1200,3000
y,x=np.mgrid[:H,:W];X=x*2;Y=y*2
G=np.asarray(Image.open(SRC/'guide.png').convert('RGB'));biome=G[(Y+9600)//16,(X+12000)//16,0]
def mosaic(stems,parent):
 a=np.zeros((H,W,3),np.uint8)
 for n in TILES:
  j=n//24-8;i=n%24-10
  p=parent/f'landv27{n}.png'
  if not p.exists() or parent==SRC:
   for s in stems:
    p=SRC/f'{s}{n}.png'
    if p.exists():break
  a[j*600:j*600+600,i*600:i*600+600]=np.asarray(Image.open(p).convert('RGB'))
 return a
v26=mosaic(['landv26','landv25','landv24','landv23'],SRC)
base=mosaic(['landv26','landv25','landv24','landv23'],R2);out=base.copy()
raw=mosaic(['land'],SRC).astype(np.int16)
def rect(a,b,c,d):return np.minimum.reduce([X-a,c-X,Y-b,d-Y])
river=1780+98*np.sin((Y-900)/339)+26*np.sin((Y-900)/92)
rw=(raw[:,:,2]>raw[:,:,0]+20)&(raw[:,:,2]>raw[:,:,1]+8);rf=(raw[:,:,2]>raw[:,:,0]+30)&(raw[:,:,2]>=raw[:,:,1]-10)&(raw[:,:,1]>raw[:,:,0]+19)
channel=(rw|rf)&(abs(X-river)<120)
v=np.where(biome==0,rect(285,465,1690,1300),-1)
f=np.where(biome==1,rect(2050,400,4950,1900),-1)
gland=np.where((biome==0)|(biome==1),rect(1570,740,2210,1060),-1)
gwater=np.where(channel&((biome==0)|(biome==1)),rect(1510,400,2150,1400),-1)
scope=np.maximum.reduce([v,f,gland,gwater])>0
solid=np.maximum.reduce([v/144,f/144,gland/112,gwater/100])>=1
def smooth(q):q=np.clip(q,0,1);return q*q*(3-2*q)
weight=smooth(np.maximum.reduce([(v-144)/34,(f-144)/34,(gland-112)/28,(gwater-100)/34]))
def colors(st):return np.array([tuple(bytes.fromhex(c)) for c in st.split()],np.uint8)
def ids(im,p):
 a=np.full((H,W),-1,np.int8)
 for i,c in enumerate(p):a[np.all(im==c,axis=2)]=i
 return a
gi=ids(v26,colors('263e2d 385b3e 4f7d4c 6ca35f a2cf73'))
wi=ids(v26,colors('2d4652 426d7c 5b94ab 7eb7cc b2d8df'))
g2=ids(base,colors('294b35 416b3a 669548'))
w2=ids(base,colors('1d3e47 2a515d 3b6571 537c83 779b9c'))
# Low-contrast substrate texture follows ORIGINAL V26 actual grass pixels and
# tonal masses, but compressed into three nearly adjacent values (luma range 23).
# Only R2 midtone is amended; deliberate R2 stems and shade remain. Slight
# majority adjacency cleanup preserves meaningful local shape without point confetti.
grass=(biome==0)&solid&scope&~channel&(gi>=0)&(g2==1)&((v>=144)|(gland>=112))
villpal=colors('3c6437 456f3d 4c7842')
gmap=np.clip(gi-1,0,2)
# Use three exact source-linked tones: local dim/normal/high, small native clusters.
# No photo noise; source small texture retained only in toned village grass.
out[grass]=villpal[gmap[grass]]
# Forest correction requested after actual visual review: retain R2 stems and
# 3-tone structure, but tint quiet ground with narrow, low-contrast green shades.
# Majority only applies to old material labels inside same vegetation mask.
forestgrass=(biome==1)&(f>=144)&solid&scope&~channel&(gi>=0)&(g2==1)
forestpal=colors('395e3b 416b3f 4b7447')
fgmap=np.clip(gi-1,0,2)
# Maintain subdued texture with band-limited coherent 2–5 px shape clusters.
votes=np.stack([ndi.uniform_filter((fgmap==k).astype(np.float32)*(gi>=0),size=3) for k in range(3)],axis=2)
winner=np.argmax(votes,axis=2)
consensus=np.max(votes,axis=2)>.50
fgmap=np.where(consensus,winner,fgmap)
out[forestgrass]=forestpal[fgmap[forestgrass]]
# Small grounded underblade pads around existing R2 bright stems: local
# 1–2 native pixels only; no arbitrary dark oval or broad foliage carpet.
stem=(g2==2)&(f>=144)
near_stem=ndi.distance_transform_edt(~stem)<=2
under_stem=forestgrass&near_stem&(ndi.shift(stem.astype(np.uint8),(1,0),order=0,mode='constant')>0)
out[under_stem]=colors('345b3e')[0]
# Preserve quiet negative space; sparse original 2–5 px moss/leaf clusters
# have legible low contrast shapes, not stochastic single pixels.
def hashf(a,b):return ((a*73856093^b*19349663^193571)*1274126177)&0x7fffffff
microforms=[
 ['..22.','.222.','..11.'],
 ['..2..','.222.','.221.','..1..'],
 ['.22..','2222.','.221.'],
 ['..2..','.222.','2221.','..1..'],
]
for cy in range(210,949,11):
 for cx in range(1029,2470,11):
  q=hashf(cx//11,cy//11);xx=cx+q%7-3;yy=cy+(q>>8)%7-3
  if not forestgrass[yy,xx] or (q>>15)%100>=21:continue
  form=microforms[(q>>21)%len(microforms)]
  for j,row in enumerate(form):
   for i,ch in enumerate(row):
    if ch=='.':continue
    tx=xx+i-len(row)//2;ty=yy+j-len(form)//2
    if forestgrass[ty,tx]:out[ty,tx]=forestpal[int(ch)]
water=scope&solid&channel&(wi>=0)
depth=ndi.distance_transform_edt(channel&(wi>=0))
# Candidate water still navy; break straight broad strip into restrained
# neighboring-tint islands guided by existing V26 contour, hand-clipped glints.
# Keep deliberate R2 reflections (color != dominant base) and actual shoreline.
inner=water&(depth>=6)&(w2>=0)&(w2<=2)
ripple=np.sin(Y/41+np.sin(X/26))*.46+np.cos(Y/27-X/32)*.54
# Existing source water patches drive quiet depth texture, lower contrast than V26.
darka=colors('213f49')[0];darkb=colors('264751')[0];midnew=colors('2e5360')[0];shallown=colors('355c66')[0]
deep=inner&(w2==0)
mid=inner&(w2==1)
shallow=inner&(w2==2)
out[deep&((wi>=2)|(ripple>.29))]=darkb
out[deep&~((wi>=2)|(ripple>.29))]=darka
out[mid&((wi<=1)&(ripple<.48))]=darkb
out[mid&~((wi<=1)&(ripple<.48))]=midnew
out[shallow&((wi<=1)|(ripple<-.30))]=midnew
out[shallow&~((wi<=1)|(ripple<-.30))]=shallown
# Thin shore base plus selectively brighter crests: only real water pixels.
# No solid white line or off-bank paint, old outer source boundary and geometry intact.
rim=water&(depth<=2.3)&(weight>.16)
shoulder=water&(depth>2.3)&(depth<=4.3)&(weight>.16)
# Two bands of short, offset stepping glints that follow true shore.
phase=np.mod(Y/2+(X-river)/2*.38+2.8*np.sin(Y/34),16)
coherent=phase<5.3
out[rim]=colors('507d83')[0]
out[shoulder&(phase<3.8)]=colors('476e76')[0]
out[rim&coherent]=colors('6b9095')[0]
# Pale crest only on 2–3 native-pixel staggered pulses. Counts against bright budget.
out[rim&(phase<1.7)]=colors('789b9c')[0]
# A few compact middle-current clusters, only neighbor tones on dark surface.
def hash2(a,b):return ((a*73856093^b*19349663^816113)*1274126177)&0x7fffffff
def stamp(cx,cy,form,mask):
 p=colors('213f49 264751 2e5360 355c66')
 for j,row in enumerate(form):
  for i,ch in enumerate(row):
   if ch=='.':continue
   xx=cx+i-len(row)//2;yy=cy+j-len(form)//2
   if mask[yy,xx]:out[yy,xx]=p[int(ch)]
forms=[
 ['..222...','.22222..','22...22.'],
 ['...222.','.22222.','22.....'],
 ['..222..','222222.','.22....'],
 ['...222.','22222..','.22....'],
]
for cy in range(210,692,13):
 for cx in range(743,1079,12):
  q=hash2(cx//12,cy//13);xx=cx+q%7-3;yy=cy+(q>>8)%7-3
  if inner[yy,xx] and (q>>15)%100<32:
   stamp(xx,yy,forms[(q>>21)%len(forms)],inner)
# Additional R3 water changes respect original R2 taper, forest/town other
# materials protected. Existing R2 forest untouched byte-for-byte.
rawchange=np.any(out!=base,2)
wr=weight[rawchange,None];out[rawchange]=np.rint(base[rawchange].astype(float)*(1-wr)+out[rawchange].astype(float)*wr).astype(np.uint8)
# Preserve old measured river-pair RGB differences exactly, no pale seam introduced.
sj=1692//2
rm=(Y[:,sj]>=500)&(Y[:,sj]<=700)&(abs(X[:,sj]-river[:,sj])<65)&(abs(X[:,sj-1]-river[:,sj-1])<65)
for rr in np.where(rm)[0]:
 p=(rr,sj-1);q=(rr,sj)
 if not (water[p] and water[q]):continue
 delta=out[p].astype(int)-base[p].astype(int)
 cand=base[q].astype(int)+delta
 if np.all((cand>=0)&(cand<=255)):out[q]=cand.astype(np.uint8)
 else:out[p]=base[p];out[q]=base[q]
# Freeze original audited forest pair endpoints exactly as R2.
pairs=json.loads((SRC.parent/'QA/V23_Terrain/forest_seam_pairs.json').read_text())
for n,axis,rr,cc in pairs:
 j=n//24-8;i=n%24-10;rr+=j*600;cc+=i*600
 out[rr,cc]=base[rr,cc];out[rr+int(axis=='y'),cc+int(axis=='x')]=base[rr+int(axis=='y'),cc+int(axis=='x')]
changed=np.any(out!=base,axis=2)
assert not (changed&~scope).any() and not (changed&~solid).any()
assert not (changed&~(water|grass|forestgrass)).any()
forest=f>0
assert not (changed&forest&~water&~forestgrass).any()
# Source sample metrics are not engine screen.
def metric(im,mask):
 a=im[mask].astype(float);adj=mask[:,1:]&mask[:,:-1];lum=a@np.array([.2126,.7152,.0722])
 return {'colors':len(np.unique(a,axis=0)),'horiz_change_pct':float(np.mean(np.any(im[:,1:]!=im[:,:-1],axis=2)[adj])*100),'mean_saturation':float(np.mean((a.max(1)-a.min(1))/np.maximum(a.max(1),1))),'mean_luma':float(lum.mean()),'p10_luma':float(np.percentile(lum,10))}
m={'R3_changed_native':int(changed.sum()),'outside_scope':int((changed&~scope).sum()),'outside_strict_interior':int((changed&~solid).sum()),'forest_nonwater_changed':int((changed&forest&~water).sum()),'forest_non_grass_changed':int((changed&forest&~water&~forestgrass).sum()),'tiles':{},'samples':{},'static_bright_v26':int((water&(v26[:,:,0]>=115)&(v26[:,:,2]>=155)).sum()),'static_bright_R2':int((water&(base[:,:,0]>=115)&(base[:,:,2]>=155)).sum()),'static_bright_R3':int((water&(out[:,:,0]>=115)&(out[:,:,2]>=155)).sum())}
m['bright_reduction_vs_v26_pct']=100*(1-m['static_bright_R3']/max(1,m['static_bright_v26']))
assert m['bright_reduction_vs_v26_pct']>=60
for n in TILES:
 j=n//24-8;i=n%24-10;p=out[j*600:j*600+600,i*600:i*600+600];c=changed[j*600:j*600+600,i*600:i*600+600]
 if c.any():
  Image.fromarray(p).save(P/f'landv27{n}.png',optimize=True);m['tiles'][n]=int(c.sum())
for name,msk in [('water',water),('village_midgrass',grass),('shore',rim),('forest_midgrass',forestgrass)]:
 m['samples'][name]={k:metric(im,msk) for k,im in [('V26',v26),('R2',base),('R3',out)]}
for label,im in [('R2',base),('R3',out)]:
 d=im[:,sj].astype(int)-im[:,sj-1].astype(int)
 m[f'river_seam_{label}']={'pairs':int(rm.sum()),'nonzero':int(np.any(d[rm]!=0,axis=1).sum()),'mean_abs_rgb':float(np.abs(d[rm]).sum(1).mean())}
for axis in ('x','y'):
 for label,im in [('R2',base),('R3',out)]:
  vals=[]
  for n,a,rr,cc in pairs:
   if a!=axis:continue
   j=n//24-8;i=n%24-10;rr+=j*600;cc+=i*600
   vals.append(int(np.abs(im[rr,cc].astype(int)-im[rr+int(axis=='y'),cc+int(axis=='x')].astype(int)).sum()))
  d=np.asarray(vals);m[f'forest_seam_{axis}_{label}']={'pairs':len(vals),'mean_abs_rgb':float(d.mean()),'identical':int((d==0).sum())}
for name,b in [('forest',(1660,370,2180,690)),('bridge',(770,300,1000,590)),('village',(350,315,710,630)),('village_turf',(455,303,680,420))]:
 a,b0,c,d=b;w=c-a;h=d-b0
 panel=Image.new('RGB',(w*2+8,h+25),'#181820');draw=ImageDraw.Draw(panel);draw.text((3,4),'V27 R2 SOURCE',fill='white');draw.text((w+11,4),'V27 R3 SOURCE',fill='white')
 panel.paste(Image.fromarray(base[b0:d,a:c]),(0,25));panel.paste(Image.fromarray(out[b0:d,a:c]),(w+8,25))
 panel.resize((panel.width*2,panel.height*2),Image.Resampling.NEAREST).save(P/f'{name}_ab.png')
(P/'metrics.json').write_text(json.dumps(m,indent=2));print(json.dumps(m,indent=2))
