"""Original 2×2-native settlement road/paver overlays. No geometry writes."""
from pathlib import Path
from PIL import Image, ImageDraw
import numpy as np
from scipy import ndimage as ndi
from scipy.spatial import cKDTree
import json, math, heapq, hashlib, re, random
HERE=Path(__file__).resolve().parent
ROOT=HERE.parents[1]; ART=ROOT/'art'
G=np.asarray(Image.open(ART/'guide.png'))[:,:,1]
GEOM=json.loads((HERE/'geometry.json').read_text())
DETOURS={r['name']:r for r in json.loads((HERE/'road_detours.json').read_text())}
LAKES=[tuple(map(float,m)) for m in re.findall(r'Vector4\((-?\d+),(-?\d+),(\d+),(\d+)\)',re.search(r'const LAKES=([^\n]+)',(ROOT/'Frontier.gd').read_text()).group(1))]
PAL=[
 ((141,125,99),(155,143,118),(128,117,97),(169,152,124),(119,109,91)),
 ((100,127,103),(123,145,113),(93,114,99),(139,153,112),(122,130,104)),
 ((141,175,188),(168,192,204),(126,158,178),(189,207,210),(113,140,161)),
 ((124,94,66),(145,108,74),(112,105,79),(156,124,82),(111,81,59)),
 ((162,108,73),(185,135,87),(152,100,66),(192,144,102),(135,106,76)),
 ((202,165,115),(220,184,125),(184,149,106),(227,195,140),(169,134,94)),
 ((102,103,110),(121,115,116),(83,88,101),(137,126,123),(109,94,98)),
 ((128,133,125),(137,126,107),(151,139,117),(113,121,115),(134,120,99))]
# Distinct footprint sizes, offsets, and plan rotations (native projection unchanged).
HUBS=[(-6,14,218,125,-.06),(25,16,194,156,.13),(0,26,212,145,-.18),(-23,24,253,118,.06),
      (17,20,243,119,-.13),(-20,25,215,149,.18),(8,21,233,128,-.09)]
NX=680;NY=500; XX,YY=np.meshgrid(np.arange(-NX,NX,2),np.arange(-NY,NY,2)); shape=XX.shape
routes=[]; files=[]
def guide_at(center,x,y):
 xx=np.clip(((center[0]+x+12000)//16).astype('int64'),0,G.shape[1]-1)
 yy=np.clip(((center[1]+y+9600)//16).astype('int64'),0,G.shape[0]-1)
 return G[yy,xx].astype(float)
def obstacle(i,center,X,Y,margin=0):
 b=np.zeros_like(X,dtype=bool)
 for x,y,w,h in GEOM[i]['walls']:
  b|=(X>=x-margin)&(X<x+w+margin)&(Y>=y-margin)&(Y<y+h+margin)
 # Station counter is a runtime collision slab on unlocked city routes.
 if i<7:b|=(X>=-69-margin)&(X<=69+margin)&(Y>=-85-margin)&(Y<=-54+margin)
 WX=center[0]+X;WY=center[1]+Y
 river=1780+98*np.sin((WY-900)/339)+26*np.sin((WY-900)/92)
 b|=np.abs(WX-river)<96+margin
 for cx,cy,rx,ry in LAKES:
  b|=((WX-cx)/(rx+margin))**2+((WY-cy)/(ry+margin))**2<1.026
 return b
def astar(start,end,valid,cost):
 ny,nx=valid.shape
 # nearest free point within 56 world units; no fake if point inaccessible.
 def nearest(p):
  ix=round((p[0]+NX)/8);iy=round((p[1]+NY)/8)
  candidates=[]
  for j in range(max(0,iy-7),min(ny,iy+8)):
   for k in range(max(0,ix-7),min(nx,ix+8)):
    if valid[j,k]:candidates.append(((k-ix)**2+(j-iy)**2,k,j))
  if not candidates:raise RuntimeError(("no point",p))
  _,i,j=min(candidates);return i,j
 start=nearest(start);end=nearest(end)
 q=[(0,0,start)];prev={start:None};dist={start:0}
 while q:
  _,d,p=heapq.heappop(q)
  if d!=dist[p]:continue
  if p==end:break
  x,y=p
  for dx,dy in [(1,0),(-1,0),(0,1),(0,-1),(1,1),(1,-1),(-1,1),(-1,-1)]:
   a,b=x+dx,y+dy
   if a<0 or b<0 or a>=nx or b>=ny or not valid[b,a]:continue
   if dx and dy and (not valid[y,a] or not valid[b,x]):continue
   v=(a,b);nd=d+math.hypot(dx,dy)*(1+cost[b,a])
   if nd<dist.get(v,1e10):
    dist[v]=nd;prev[v]=p;heapq.heappush(q,(nd+math.hypot(end[0]-a,end[1]-b),nd,v))
 if end not in prev:raise RuntimeError(("no path",start,end))
 pts=[];p=end
 while p is not None:pts.append((p[0]*8-NX,p[1]*8-NY));p=prev[p]
 return list(reversed(pts))
def route_mask(pts,w0,strength,clearance,shape=shape,origin=(-NX,-NY),taper=True):
 # Raster path at exact native pixel pitch; variable width around collision margins.
 im=Image.new('L',(shape[1],shape[0]),0);draw=ImageDraw.Draw(im)
 n=len(pts)
 for j,(x,y) in enumerate(pts):
  px=(x-origin[0])/2;py=(y-origin[1])/2
  ix=int(np.clip(round(px),0,shape[1]-1));iy=int(np.clip(round(py),0,shape[0]-1))
  r=max(3,min(w0*(.94+.1*math.sin(j*.62)),clearance[iy,ix]-6))/2
  ramp=max(.05,min(1,(n-j)/max(1,n*.26))) if taper else 1
  intensity=int(255*strength*ramp)
  if intensity<=8:continue
  draw.ellipse((px-r,py-r,px+r,py+r),fill=intensity)
 a=np.asarray(im).astype(float)/255
 return ndi.gaussian_filter(a,sigma=2.4)
def stones(i,strength,blocked,X,Y,plank_mask=None):
 rg=np.random.default_rng(8783+i*411)
 h,w=strength.shape; y,x=np.meshgrid(np.arange(h),np.arange(w),indexing='ij')
 # Randomized staggered Voronoi pavers: individual irregular edges and three material sizes.
 tw=[12,10,12,11,11,12,10,14][i];th=[8,8,10,8,8,9,8,11][i]
 seeds=[]
 for j,cy in enumerate(range(-th,h+th,th)):
  for cx in range(-tw,w+tw,tw):
   seeds.append((cx+(j%2)*tw*.45+rg.uniform(-tw*.37,tw*.37),cy+rg.uniform(-th*.35,th*.35)))
 seeds=np.array(seeds)
 point=np.column_stack([x.ravel()*0.88,y.ravel()])
 src=seeds.copy();src[:,0]*=.88
 # Use 2 nearest centres for precise mortar gap around all shapes.
 d,id=cKDTree(src).query(point,k=2)
 ids=id[:,0].reshape(h,w); gap=(d[:,1]-d[:,0]).reshape(h,w)
 cx=np.clip(np.round(seeds[:,0]).astype(int),0,w-1);cy=np.clip(np.round(seeds[:,1]).astype(int),0,h-1)
 s=strength[cy,cx]
 keep=(s>rg.uniform(.012,.69,len(seeds)))&(~blocked[cy,cx])
 use=keep[ids]&(gap>0.68)&(strength>.035)&(~blocked)
 base=np.asarray(PAL[i],dtype=float)[rg.integers(0,len(PAL[i]),len(seeds))]
 shade=rg.integers(-5,7,len(seeds)); rgb=base[ids]+shade[ids,None]
 # Mortar seams: narrow dark bottom-right and crisp upper-left top bevels.
 top=np.roll(ids,1,axis=0)!=ids;left=np.roll(ids,1,axis=1)!=ids
 bottom=np.roll(ids,-1,axis=0)!=ids;right=np.roll(ids,-1,axis=1)!=ids
 edge=gap<2.15
 # Directional edge highlight at actual stone contours (no blur).
 sign=(x-seeds[ids,0])+(y-seeds[ids,1])*1.3
 rgb=rgb+((edge&(sign<0))*13 - (edge&(sign>=0))*18)[...,None]
 # A few broad but low-contrast split material facets, deterministic per seed.
 facet=(np.abs(y-seeds[ids,1])<2.2)&(x>seeds[ids,0]+1)&(x<seeds[ids,0]+6)
 rgb=rgb+np.where(facet,6,0)[...,None]
 # Transparent mortar and edge chips keep the genuine underlying biome visible.
 if i==3 and plank_mask is not None:
  inside=(plank_mask>.64)&(~blocked)
  row=(y//10);col=((x+(row%2)*19)//31)
  wood=np.asarray([(136,96,64),(153,109,70),(120,86,61),(164,118,75),(138,106,76)],dtype=float)
  idx=(row*13+col*7+i)%5
  wrgb=wood[idx]
  grain=((y%10)==2)|((y%10)==7)
  wrgb=wrgb+np.where(grain,5,0)[...,None]
  wrgb=wrgb+np.where(y%10==1,17,np.where(y%10==8,-20,0))[...,None]
  wuse=inside&(y%10!=0)&((x+(row%2)*19)%31!=0)
  use=np.where(inside,wuse,use);rgb=np.where(inside[...,None],wrgb,rgb)
 out=np.zeros((h,w,4),dtype=np.uint8);out[:,:,:3]=np.clip(rgb,0,255).astype(np.uint8);out[:,:,3]=use.astype(np.uint8)*255
 if i<7:
  candidates=(strength>.10)&(strength<.40)&(~blocked)&(~use)
  # One or two small chips among exposed joints, keyed to native lattice. 
  chips=candidates & ((x*37+y*17+i*19)%83==0) & (rg.random((h,w))<.32)
  out[chips,:3]=np.array(PAL[i][2],dtype=np.uint8)
  out[chips,3]=255
 return out
def save(name,img,center,paths,blocked):
 path=ART/(name+'.png');Image.fromarray(img).save(path,optimize=True)
 assert np.count_nonzero((img[:,:,3]>0)&blocked)==0
 files.append({'file':path.name,'size':[img.shape[1],img.shape[0]],'sha256':hashlib.sha256(path.read_bytes()).hexdigest(),'visible_native_pixels':int((img[:,:,3]>0).sum()),'alpha':'0 or 255','source':'Original procedural paver shapes; actual runtime wall geometry from V21.1'})
 for kind,pts in paths:routes.append({'area':name,'anchor':center,'kind':kind,'points':[[round(center[0]+x,2),round(center[1]+y,2)] for x,y in pts]})
def city(i):
 center=GEOM[i]['center']; blocked=obstacle(i,center,XX,YY,4);cl=ndi.distance_transform_edt(~blocked)*2
 X8,Y8=np.meshgrid(np.arange(-NX,NX,8),np.arange(-NY,NY,8))
 # margin 16 means real path centers reserve player width (physical game point still unchanged).
 safe=~obstacle(i,center,X8,Y8,15)
 g=guide_at(center,X8,Y8)
 cost=np.maximum(0,(80-g)/65)**2*1.45
 if i==0:
  # Exclude the old broken Şafak north street from our paving; road worker re-routes it separately.
  # The other north exit follows the guide at x≈0.
  safe&=~((X8>140)&(X8<325)&(Y8<-326))
 # Exterior branches follow actual guide components reaching beyond the city.
 # Missing external direction becomes a residential-frontage lane, not a fake exit.
 # Coordinates come from G>=80 boundary-component scan (see exit_scan.json).
 ext=[
  [(-648,-128),None,(228,-310),(-264,474)],
  [(-648,304),(648,-32),(-408,-474),None],
  [(-648,-336),None,(304,-474),(-272,474)],
  [(-648,-248),(648,-456),None,(272,474)],
  [None,(648,-216),(0,-474),(-584,474)],
  [(-648,0),None,(-256,-474),None],
  [(-648,-64),(648,-480),None,(-360,474)]
 ][i]
 props=[p for p in GEOM[i]['props'] if p[5]==-4 and (p[0].startswith(('cityBlock','fort','war','roadMarket')))]
 local=[(-420,170),(420,170),(-221,-365),(221,438)]
 for k,t in enumerate(ext):
  if t is not None:continue
  # Nearest actual house front, avoid a dead-end in lawn or behind a facade.
  houses=[p for p in props if p[0].startswith(('cityBlock','fort')) and (abs(p[1])>240 if k<2 else abs(p[2])>290)]
  if houses:
   h=min(houses,key=lambda h:math.dist(local[k],(h[1],h[2]+32)))
   local[k]=(h[1],h[2]+32)
 names=['Batı','Doğu','Kuzey','Güney']
 paths=[]
 for j,name in enumerate(names):
  p=ext[j] if ext[j] is not None else local[j]
  path=astar((0,12),p,safe,cost)
  paths.append((name+(' çıkış' if ext[j] is not None else ' ev önü'),path))
 # Branches to actual main hall, opposite service building and guild/market forecourt.
 for j,p in enumerate(props[:3]+[q for q in props if q[0].startswith('roadMarket')][:1]):
  goal=(p[1],p[2]+32)
  try:path=astar((0,12),goal,safe,cost);paths.append((f'Yapı önü {j+1}',path))
  except RuntimeError:print('frontage omitted',i,p)
 cx,cy,rx,ry,rot=HUBS[i]
 x=(XX-cx)*math.cos(rot)+(YY-cy)*math.sin(rot);y=-(XX-cx)*math.sin(rot)+(YY-cy)*math.cos(rot)
 ang=np.arctan2(y/ry,x/rx);rad=np.hypot(x/rx,y/ry)
 contour=1+.11*np.sin(ang*5+i*.7)+.06*np.sin(ang*8-i*.4)
 hub=np.clip((contour-rad)/.18,0,1)
 # Narrow curved exit stones dissolve into the actual existing dirt guide at the outskirts.
 strength=hub.copy()
 for j,(name,p) in enumerate(paths):
  is_ext=j<4 and ext[j] is not None
  s=route_mask(p,([36,34,32,34][j] if is_ext else 23),1.0 if is_ext else .92,cl,taper=is_ext)
  strength=np.maximum(strength,s)
 strength*=np.clip((cl-3)/9,0,1)
 # guard cut9, even if later guide terrain moved beneath the overlay.
 if i==0:strength[(XX>135)&(XX<335)&(YY<-320)]=0
 # Do not start/finish with rectangular edges.
 strength*=np.clip(np.minimum(NX-np.abs(XX),NY-np.abs(YY))/27,0,1)
 img=stones(i,strength,blocked,XX,YY,hub if i==3 else None)
 # Subtle local crest inlaid in pavers, rather than broad flat commercial seal.
 # Each motif is only drawn on existing stone faces; joints and terrain separation survive.
 symbol=Image.new('L',(shape[1],shape[0]),0);d=ImageDraw.Draw(symbol)
 c=(round((cx+NX)/2),round((cy+NY)/2));x,y=c
 accent=[(188,156,91),(159,167,92),(192,219,232),(187,145,91),(211,153,72),(109,163,155),(175,114,67)][i]
 if i==0:
  d.polygon([(x-21,y),(x,y-15),(x+21,y),(x,y+15)],outline=255,width=2)
 elif i==1:
  d.arc((x-26,y-16,x+26,y+16),10,170,fill=255,width=2);d.arc((x-26,y-16,x+26,y+16),190,350,fill=255,width=2)
 elif i==2:
  for k in [-1,0,1]:d.line((x-18,y+k*6,x+18,y+k*6),fill=255,width=1)
 elif i==3:
  d.line((x-27,y-7,x+27,y-7),fill=255,width=2);d.line((x-27,y+7,x+27,y+7),fill=255,width=2)
 elif i==4:
  d.polygon([(x,y-17),(x+24,y),(x,y+17),(x-24,y)],outline=255,width=1);d.line((x-12,y,x+12,y),fill=255,width=2)
 elif i==5:
  d.ellipse((x-20,y-13,x+20,y+13),outline=255,width=2)
  for a in range(8):
   k=math.tau*a/8;d.line((x+13*math.cos(k),y+8*math.sin(k),x+21*math.cos(k),y+14*math.sin(k)),fill=255,width=2)
 else:
  d.polygon([(x-20,y-10),(x+20,y-10),(x+27,y),(x+20,y+10),(x-20,y+10),(x-27,y)],outline=255,width=2)
 use=(np.asarray(symbol)>0)&(img[:,:,3]>0)
 img[use,:3]=np.round(img[use,:3]*.54+np.array(accent)*.46).astype(np.uint8)
 save('cityRoad'+str(i),img,center,paths,blocked)
 print('CITY',i,'paths',len(paths),'stones',int((img[:,:,3]>0).sum()))
def starter():
 # Two small transition masks. The north path matches the independently verified east detour.
 for name,center,span,pts,reverse in [
  ('cityRoadStarterNorth',(1134,644),(150,116),[(1096,727)]+[tuple(p) for p in DETOURS['cut11']['path']],False),
  ('cityRoadStarterSouth',(1108,1328),(100,132),[(1100,1226),(1102,1242),(1106,1258),(1112,1274),(1116,1290),(1110,1306),(1104,1322),(1100,1338),(1098,1354),(1096,1370),(1098,1386)],False)]:
  ex,ey=span
  X,Y=np.meshgrid(np.arange(-ex,ex,2),np.arange(-ey,ey,2))
  wx=center[0]+X;wy=center[1]+Y
  blocked=obstacle(7,GEOM[7]['center'],wx-GEOM[7]['center'][0],wy-GEOM[7]['center'][1],4)
  clearance=ndi.distance_transform_edt(~blocked)*2
  local=[(x-center[0],y-center[1]) for x,y in pts]
  # Interpolate every ~8 units so tapered paving is continuous in the core.
  smooth=[]
  for a,b in zip(local,local[1:]):
   steps=max(1,math.ceil(math.dist(a,b)/8))
   smooth.extend([(a[0]+(b[0]-a[0])*j/steps,a[1]+(b[1]-a[1])*j/steps) for j in range(steps)])
  smooth.append(local[-1])
  strength=route_mask(smooth,20 if name.endswith('North') else 30,.72,clearance,X.shape,(-ex,-ey))
  strength*=np.clip((clearance-3)/9,0,1)
  strength*=np.clip(np.minimum(ex-np.abs(X),ey-np.abs(Y))/20,0,1)
  img=stones(7,strength,blocked,X,Y)
  save(name,img,center,[('Çanardı geçiş',local)],blocked)
  print(name,'pixels',int((img[:,:,3]>0).sum()))
for i in range(7):city(i)
starter()
(HERE/'provenance.json').write_text(json.dumps(files,indent=2,ensure_ascii=False))
(HERE/'route_geometry.json').write_text(json.dumps(routes,indent=2,ensure_ascii=False))
