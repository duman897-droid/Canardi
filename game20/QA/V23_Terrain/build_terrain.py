"""V23 alternate terrain (original procedural material ramps); never overwrite V22 source.
2 world px per native pixel. No guide, road geometry, generation or collision modifications.
Scope = existing V22 village and forest plus local Gökçay crossing's visible channel.
All changed pixels saved in landv23<N>.png, feathered inside scope only.
"""
from pathlib import Path
import json
import numpy as np
from PIL import Image
from scipy import ndimage as ndi
ART=Path(__file__).resolve().parents[2]/'art'
X0,Y0=0,0
TILES=[202,203,204,205,206,226,227,228,229,230]
H,W=1200,3000
y,x=np.mgrid[:H,:W].astype(np.float32)
X=x*2+X0;Y=y*2+Y0
G=np.asarray(Image.open(ART/'guide.png').convert('RGB'))
biome=G[((Y+9600)//16).astype(int),((X+12000)//16).astype(int),0]
# Bilinear lane guide now supplies only approximate route location; actual road art
# class and a continuous signed distance to that route furnish the surface edge.
lane=80-ndi.map_coordinates(G[:,:,1].astype(np.float32),[(Y+9600-8)/16,(X+12000-8)/16],order=1,mode='nearest')
def mosaic(prefix):
 im=np.zeros((H,W,3),dtype=np.uint8)
 for n in TILES:
  j=n//24-8;i=n%24-10
  im[j*600:(j+1)*600,i*600:(i+1)*600]=np.asarray(Image.open(ART/f'{prefix}{n}.png').convert('RGB'))
 return im
old=mosaic('landpilot');raw=mosaic('land')
A=old.astype(np.int16);B=raw.astype(np.int16)
river=1780+98*np.sin((Y-900)/339)+26*np.sin((Y-900)/92)
def distance_to_rect(x0,y0,x1,y1):
 return np.minimum.reduce((X-x0,x1-X,Y-y0,y1-Y))
v=distance_to_rect(285,465,1690,1300)
f=distance_to_rect(2050,400,4950,1900)
# A small, explicit local bridge strip spans both banks, not the whole global river.
raw_water=(B[:,:,2]>B[:,:,0]+20)&(B[:,:,2]>B[:,:,1]+8)
raw_foam=(B[:,:,2]>B[:,:,0]+30)&(B[:,:,2]>=B[:,:,1]-10)&(B[:,:,1]>B[:,:,0]+19)
raw_channel=(raw_water|raw_foam)&(np.abs(X-river)<120)
g_water=np.where(raw_channel, distance_to_rect(1510,400,2150,1400),-1)
g_land=distance_to_rect(1570,740,2210,1060)
g=np.maximum(g_water,g_land)
v=np.where(biome==0,v,-1)
f=np.where(biome==1,f,-1)
g=np.where((biome==0)|(biome==1),g,-1)
scope=np.maximum.reduce([v,f,g])>0
def smooth(q):
 q=np.clip(q,0,1)
 return q*q*(3-2*q)
# 100 world units at outer art scope, smoothly into unchanged adjacent biomes.
weight=np.maximum.reduce([smooth(v/144),smooth(f/144),smooth(g_water/100),smooth(g_land/112)])
weight=np.where(scope,weight,0).astype(np.float32)
# Correct exactly the known V20C garden-on-water bug BEFORE artistic mapping.
# Matching changed tuple and raw blue water classification avoids any unrelated V21
# path or shore corrections. Village mask x<=1690 y>=465 was the hard edge.
bug=(A[:,:,0]-B[:,:,0]==9)&(A[:,:,1]-B[:,:,1]==7)&(A[:,:,2]-B[:,:,2]==3)&raw_water&(X>=285)&(X<=1690)&(Y>=465)&(Y<=1300)&(biome==0)
restored=old.copy()
restored[bug]=raw[bug]
C=restored.astype(np.float32)
R,Gc,Bl=(C[:,:,i] for i in range(3))
water=raw_channel
# Deterministic, continuous low-frequency field evaluated in WORLD coordinates, not tile RNG.
def hash2(i,j):
 a=(i.astype(np.int64)*73856093)^(j.astype(np.int64)*19349663)^329819
 return ((a*1274126177)&0x7fffffff)/2147483647.0
def noise(scale):
 u=X/scale;v=Y/scale;ix=np.floor(u);iy=np.floor(v)
 a=smooth(u-ix);b=smooth(v-iy)
 return (hash2(ix,iy)*(1-a)+hash2(ix+1,iy)*a)*(1-b)+(hash2(ix,iy+1)*(1-a)+hash2(ix+1,iy+1)*a)*b
macro=noise(76).astype(np.float32)
middle=noise(34).astype(np.float32)
fine=noise(12).astype(np.float32)
micro=noise(8).astype(np.float32)
small=noise(18).astype(np.float32)
coherent=(macro*.56+middle*.33+fine*.11)
# Signed distance from cleaned visual source road gives irregular, continuous edge
# between grass and earth; nearest 16 world guide threshold no longer determines
# an abrupt repaint border. Prior route/pavers are preserved in geometry.
warm=(R>Gc+15)&(R>Bl+28)&~water
# Roads in older source sometimes have warm root/litter beyond this shoulder:
# restricting to approximate guide avoids erasing legitimate ecological root clumps.
road_like=warm&(lane<42)
local_road=ndi.binary_closing(road_like,structure=np.ones((3,3),bool))
local_road=ndi.binary_opening(local_road,structure=np.ones((3,3),bool))
signed=(ndi.distance_transform_edt(local_road)-ndi.distance_transform_edt(~local_road)).astype(np.float32)
# 6–14 px natural wear/fringe varies coherently, never uses a hard 16px guide strip.
road_edge=signed+(middle-.5)*5+(fine-.5)*1.4
road=road_edge>0
near=np.abs(signed)<28
soil_edge=(road_edge>-(2.5+middle*2.6))&~road
# Use authored source luminance only away from the affected shoulder.
luma=R*.2126+Gc*.7152+Bl*.0722
# Preserve broader surface value masses but suppress isolated color noise before quantization.
smooth_luma=ndi.median_filter(luma,size=3)
# Avoid carrying V22C's 16px coarse mask values into a narrower new road shoulder.
forest=(f>0)
village=(v>0)
grass_luma=smooth_luma.copy()
forest_near=forest&near
# Smooth world-wide field plus physical root-contact shade from the actual V22 pose anchors.
shade=np.zeros_like(macro)
props=json.loads((Path(__file__).parent/'forest_props.json').read_text())
for d in props:
 if not d['k'].startswith('crown'):continue
 px,py=d['p'];h=d['h']
 # Bounded crop avoids per-tree full 3.6M-point arrays.
 x0=max(0,int((px-h*1.2)/2));x1=min(W,int((px+h*1.2)/2)+1)
 y0=max(0,int((py-h*.9)/2));y1=min(H,int((py+h*.9)/2)+1)
 if x0>=x1 or y0>=y1:continue
 xx=X[y0:y1,x0:x1];yy=Y[y0:y1,x0:x1]
 ex=((xx-px-h*.10)/(h*.53))**2+((yy-py-h*.02)/(h*.27))**2
 shadow=np.exp(-ex*1.2).astype(np.float32)
 shade[y0:y1,x0:x1]=np.maximum(shade[y0:y1,x0:x1],shadow)
proc_luma=106+(coherent-.5)*45-shade*20
# Blend smoothly between the new shoulder field and original outer forest value;
# no fresh rectangular mask. 12..36 native px = 24..72 world shoulder.
blend=smooth((36-np.abs(signed))/24)
grass_luma=np.where(forest,grass_luma*(1-blend)+proc_luma*blend,grass_luma)
# Palette from original Çanardı V23 technical art direction (no reference sampling).
PALETTE={
 'wood':['3a302a','55463a','78634e','a4896d','c4af90'],
 'earth':['433a32','695344','8c735a','b59b7b','d9c3a1'],
 'stone':['343941','515963','75808c','9ba3ab','c1c9cd'],
 'foliage':['263e2d','385b3e','4f7d4c','6ca35f','a2cf73'],
 'water':['2d4652','426d7c','5b94ab','7eb7cc','b2d8df'],
 'slate':['333245','4d5071','6979a0','91a2be','bbc8d7'],
 'roof':['412b29','6e413b','a65d57','ce7870','e4a795'],
 'gold':['594833','80694c','ae925f','d4b477','ede0a0'],
}
def ramp(name):
 return np.array([tuple(bytes.fromhex(z)) for z in PALETTE[name]],dtype=np.uint8)
def quant_l(name,lum):
 colors=ramp(name)
 values=colors@np.array([.2126,.7152,.0722])
 cuts=(values[1:]+values[:-1])*.5
 return colors[np.searchsorted(cuts,lum)]
def textured_ramp(name,lum,hi=.73,lo=.25):
 # Connected native 2–5-pixel tonal patches from a globally sampled coherent
 # field, not one isolated pixel at a time. A nearby larger patch controls
 # whether highlighted/recessed clusters appear. Never skip tonal neighbors.
 colors=ramp(name)
 values=colors@np.array([.2126,.7152,.0722])
 cuts=(values[1:]+values[:-1])*.5
 idx=np.searchsorted(cuts,lum)
 field=micro*.82+small*.18
 step=((field>hi)&(small>.30)).astype(np.int8)-((field<lo)&(small<.70)).astype(np.int8)
 new_idx=np.clip(idx+step,0,4)
 # Broad extremes in the art's ramp belong to silhouette/highlight, not
 # accidental 4-tone camouflage in an open background. Preserve existing
 # legitimate extreme base regions; explicit microclusters provide accents.
 if name in ('earth','foliage'):
  new_idx=np.where((new_idx==4)&(idx<4),idx,new_idx)
 else:
  new_idx=np.where((idx>=1)&(idx<=2)&((new_idx<1)|(new_idx>2)),idx,new_idx)
 return colors[new_idx]
# Grass replaces the mismatched guide strip; nearby grass has original-like broad
# variation, tiny controlled dim/lit clusters, and grounded shade. No point dither.
fol=textured_ramp('foliage',grass_luma+(coherent-.5)*10+(small-.5)*7,hi=.75,lo=.25)
# Preserve current paving stone shape/chisel edge (not a new street plan).
stone=village & (np.abs(R-Gc)<16) & (Bl>R-42) & (R>42) & ~water
# Existing root/leaf litter away from route plus organic dry shoulder.
litter=forest & warm & (lane>=42) & ~near
# Keep actual forest soil with source luma, while deterministic low-noise dry
# shoulder uses clear 3-level material hierarchy rather than pixel confetti.
earth_luma=np.where(road, smooth_luma*.72+150*.28+(coherent-.5)*14,
                             np.where(litter, smooth_luma, 109+(coherent-.5)*20))
earth=textured_ramp('earth',earth_luma+(small-.5)*8,hi=.82,lo=.18)
result=fol.copy()
# Outside forest retain original warm non-road material such as dirt at house bases.
earth_mask=road|soil_edge|litter|(~forest&warm)
result[earth_mask]=earth[earth_mask]
warm_stone=stone&(R>Gc+4)&(R>Bl+14)
result[stone]=quant_l('stone',luma+(middle-.5)*7)[stone]
result[warm_stone]=quant_l('earth',luma+(middle-.5)*7)[warm_stone]
# Local river: depth is continuous in world coordinates. Keep vivid shallow foam,
# darker current toward center and subtle arrows of flow, without hard region seam.
# Low-frequency ripple displacement breaks perfectly parallel band edges while
# keeping water depth continuous; flowing short clusters use the same tones.
warp=(middle-.5)*13+(fine-.5)*7
dep=np.clip(1-(np.abs(X-river)+warp)/96,0,1)
# Modest depth contrast and coherent flow islands prevent a poster-like series
# of parallel fixed-value stripes. Fine river shading stays elongated in flow.
flow=np.sin(Y/21+np.sin(X/18)*1.4+small*2.8)
water_luma=(139-39*dep)+14*(macro-.5)+9*(middle-.5)+5*flow+5*(small-.5)
# Preserve existing near-shore silhouette and foam designation in native source.
foam=(raw_water|raw_foam)&(B[:,:,0]>75)&(np.abs(X-river)>68)
water_luma=np.where(foam,194+(middle-.5)*21+(small-.5)*14,water_luma)
wcol=textured_ramp('water',water_luma,hi=.85,lo=.15)
result[water]=wcol[water]
# Original sparse native-pixel micro-clusters: local jittered world lattice,
# intentional moss, small leaf/blade groups, gravel, and current marks.
# No independent per-tile RNG and no RGB-value spray. All colored pixels are
# adjacent tones from the same material palette and never cross material edges.
grass_m=~earth_mask&~stone&~water
earth_m=earth_mask&~stone&~water
def scalar_hash(ix,iy):
 return ((ix*73856093 ^ iy*19349663 ^ 510721)*1274126177)&0x7fffffff
def cluster(x,y,shape,mask,col):
 for dx,dy,idx in shape:
  xx=x+dx;yy=y+dy
  if 0<=xx<W and 0<=yy<H and scope[yy,xx] and mask[yy,xx]:result[yy,xx]=col[idx]
for cy in range(7,H-7,9):
 for cx in range(7,W-7,10):
  h=scalar_hash(cx//10,cy//9)
  qx=cx+(h%7)-3;qy=cy+((h>>5)%7)-3
  if weight[qy,qx]<.45:continue
  mat='foliage' if grass_m[qy,qx] else ('water' if water[qy,qx] else ('earth' if earth_mask[qy,qx] and not stone[qy,qx] else ''))
  if not mat:continue
  if mat=='foliage':
   if (h>>11)%100>int(49+16*middle[qy,qx]):continue
   pal=ramp('foliage');idx=int(np.argmin(np.sum((pal.astype(int)-result[qy,qx].astype(int))**2,axis=1)))
   dark=max(0,idx-1);light=min((4 if h%5==0 or idx==4 else 3),idx+1)
   forms=[
    [(-2,1,dark),(-1,1,dark),(0,1,dark),(-1,0,light),(-2,-1,light),(1,0,light),(2,-2,light)],
    [(-2,0,dark),(-1,-1,light),(0,-1,light),(1,0,light),(0,1,dark),(1,1,dark),(2,2,light)],
    [(-1,1,dark),(0,0,light),(-1,-1,light),(1,0,light),(2,-1,light),(1,1,dark)],
    [(-2,0,dark),(0,0,light),(1,-1,light),(2,-1,light),(3,0,light),(1,1,dark)]
   ]
   cluster(qx,qy,forms[(h>>18)%len(forms)],grass_m,pal)
  elif mat=='earth':
   if (h>>11)%100>29:continue
   pal=ramp('earth');idx=int(np.argmin(np.sum((pal.astype(int)-result[qy,qx].astype(int))**2,axis=1)))
   dark=max(0,idx-1);light=min(4,idx+1)
   shape=[(-1,0,dark),(0,0,light),(1,0,light),(1,1,dark)] if h%3 else [(0,0,dark),(1,0,dark),(1,-1,light),(2,-1,light)]
   cluster(qx,qy,shape,earth_m,pal)
  else:
   if (h>>11)%100>31:continue
   pal=ramp('water');idx=int(np.argmin(np.sum((pal.astype(int)-result[qy,qx].astype(int))**2,axis=1)))
   hi=min(4,idx+1) if h%3 else max(0,idx-1)
   forms=[
    [(-3,0,hi),(-2,0,hi),(-1,0,hi),(0,0,hi),(1,1,hi),(2,1,hi),(3,1,hi)],
    [(-2,1,hi),(-1,1,hi),(0,0,hi),(1,0,hi),(2,0,hi)],
    [(0,-1,hi),(1,-1,hi),(2,0,hi),(2,1,hi),(3,1,hi)]
   ]
   shape=forms[(h>>18)%len(forms)]
   cluster(qx,qy,shape,water,pal)
# Fade within art scope only; every native pixel outside it byte equal. Corrected
# underlying old water is restored even if its feather weight is near zero.
out=np.clip(np.rint(restored.astype(np.float32)*(1-weight[...,None])+result*weight[...,None]),0,255).astype(np.uint8)
out[~scope]=old[~scope]
# In the strict inclusive old V20C edge on x1690 (scope may be covered by Gökçay
# strip anyway), restore measured bug even if weight clamps to zero. Prove scope.
assert not np.any(bug&~scope)
assert np.array_equal(out[~scope],old[~scope])
changed=np.any(out!=old,axis=2)
# A/B metrics use the same original runtime art dimensions, not output screenshots.
def mean_hsv_s(image,mask):
 v=image[mask].astype(np.float32)
 return float(np.mean((v.max(1)-v.min(1))/np.maximum(v.max(1),1)))
def metric(im,mask):
 v=im[mask]
 edge=mask[:,1:]&mask[:,:-1]
 return {'colors':int(np.unique(v,axis=0).shape[0]),'horiz_change_pct':round(float(np.mean(np.any(im[:,1:]!=im[:,:-1],2)[edge]))*100,2),'mean_hsv_s':round(mean_hsv_s(im,mask),4),'mean_luma':round(float(np.mean(v@np.array([.2126,.7152,.0722]))),3)}
info={'scope':{'village':'285,465..1690,1300 biome0','forest':'2050,400..4950,1900 biome1','bridge_water_only':'1510,400..2150,1400 biome0/1 raw blue water','bridge_land':'1570,740..2210,1060 biome0/1'},'native_pixel_grid':2,'palette':PALETTE,'water_bug_restored':int(bug.sum()),'changed_native':int(changed.sum()),'outside_changed':int((changed&~scope).sum()),'tiles':{},'notes':'Native source image metrics, not Godot screenshot or phone timing. Feather pixels may contain transitional blended colors; strictly interior palette exact.'}
for n in TILES:
 j=n//24-8;i=n%24-10
 a=out[j*600:(j+1)*600,i*600:(i+1)*600]
 b=old[j*600:(j+1)*600,i*600:(i+1)*600]
 count=int(np.any(a!=b,2).sum())
 if not count:continue
 Image.fromarray(a).save(ART/f'landv23{n}.png',optimize=True)
 info['tiles'][str(n)]=count
for name,mask in [('village',v>144),('forest',f>144),('bridge_water',(g_water>100)&water)]:
 info[name]={'before':metric(old,mask),'after':metric(out,mask)}
# Numeric proof of measured river line after repaint, away from feather.
j=int((1692-X0)//2);m=(Y[:,j]>=500)&(Y[:,j]<=700)&(np.abs(X[:,j]-river[:,j])<65)&(np.abs(X[:,j-1]-river[:,j-1])<65)&(weight[:,j]>=.99)&(weight[:,j-1]>=.99)
for name,im in [('before',old),('restored_before_palette',restored),('after',out)]:
 jump=im[:,j].astype(np.int16)-im[:,j-1].astype(np.int16)
 info['river_seam_'+name]={'n':int(m.sum()),'mean_abs_RGB_sum':float(np.mean(np.abs(jump[m]).sum(1))) if m.any() else None,'mean_delta_rgb':jump[m].mean(0).tolist() if m.any() else None}
# Verify no palette extrapolation beyond this custom list on fully covered pixels
# and saturation upper bound ≤ .48 inside scope.
interior=weight>=.9999
colors=np.unique(out[interior],axis=0)
all_colors=np.concatenate([ramp(k) for k in PALETTE],axis=0)
assert all(tuple(v) in set(map(tuple,all_colors)) for v in colors)
info['strict_interior_colors']=int(len(colors))
v=out[interior].astype(float);info['strict_interior_max_saturation']=float(np.max((v.max(1)-v.min(1))/np.maximum(v.max(1),1)))
assert info['strict_interior_max_saturation']<=.48
(Path(__file__).parent/'terrain_metrics.json').write_text(json.dumps(info,indent=2))
print(json.dumps(info,indent=2))
