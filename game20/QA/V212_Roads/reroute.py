from pathlib import Path
import json,numpy as np
from PIL import Image
from scipy import ndimage as ndi
from heapq import heappop,heappush
import math,shutil
ROOT=Path(__file__).resolve().parents[2]; ART=ROOT/'art'; Q=Path(__file__).parent
guide=np.asarray(Image.open(ART/'guide.png')).copy();old=guide[:,:,1].copy()
new=old.copy()
runtime=json.loads((Q/'detour_runtime.json').read_text())
known=json.loads((Q/'detour_paths.json').read_text())
def getpos(gx,gy):return (gx*16-12000+8,gy*16-9600+8)
def grid(x,y):return (int((x+12000)//16),int((y+9600)//16))
def a_star(valid,clear,start,end,preferredx,oldcore):
 h,w=valid.shape; heap=[(0.,0.,start)];cost={start:0.};prev={}
 while heap:
  f,c,u=heappop(heap)
  if c!=cost.get(u):continue
  if u==end:
   out=[u]
   while u!=start:u=prev[u];out.append(u)
   return out[::-1]
  for dx,dy in [(1,0),(-1,0),(0,1),(0,-1),(1,1),(1,-1),(-1,1),(-1,-1)]:
   x,y=u[0]+dx,u[1]+dy
   if not(0<=x<w and 0<=y<h and valid[y,x]):continue
   if dx and dy and (not valid[u[1],x] or not valid[y,u[0]]):continue
   # Prefer tested side and generous road clearance, not cuts against solid geometry.
   gap=clear[y,x]*8
   penalty=max(0,28-gap)*.11+max(0,(u[0]-x)*0) +(0.30 if not oldcore[y,x] else 0.)
   # Don't cross on opposite side of blocked center.
   if (preferredx-32)*(x-32)<0:penalty+=1.4
   t=c+math.hypot(dx,dy)*(1+penalty)
   if t<cost.get((x,y),1e9):
    cost[(x,y)]=t;prev[(x,y)]=u
    heappush(heap,(t+math.dist((x,y),end),t,(x,y)))
 raise RuntimeError((start,end))
plans=[]
gates={'cut1':(2,6970,-6460),'cut2':(3,-9470,-5050),'cut7':(1,9010,-910),'cut8':(6,14900,-900),'cut10':(0,-6020,-610)}
def sprite_mask(key,foot,h,wx,wy):
 im=np.asarray(Image.open(ART/(key+'.png')).convert('RGBA'))
 sh,sw=im.shape[:2];w=round(h*sw/sh/2)*2
 sx=np.floor((wx-foot[0]+w/2)*sw/w).astype(int);sy=np.floor((wy-foot[1]+h)*sh/h).astype(int)
 inside=(sx>=0)&(sx<sw)&(sy>=0)&(sy<sh)
 out=np.zeros_like(inside,bool);out[inside]=im[sy[inside],sx[inside],3]>102
 return out
for r,k in zip(runtime,known):
 p=np.array(r['p']);cx,cy=grid(*p)
 valid=np.array(r['cells'],dtype=bool); assert valid.shape==(65,65)
 clear=ndi.distance_transform_edt(valid)
 yy,xx=np.mgrid[:65,:65]
 gx=(p[0]+(xx-32)*8+12000)//16;gy=(p[1]+(yy-32)*8+9600)//16
 oldc=old[gy.astype(int),gx.astype(int)]>=80
 visual=np.zeros_like(valid)
 gate=gates.get(r['name'])
 if gate:
  i,gxv,gyv=gate;wx=p[0]+(xx-32)*8;wy=p[1]+(yy-32)*8
  visual|=sprite_mask('cityVault'+str(i),(gxv,gyv-38),138,wx,wy)
  for sign in [-1,1]:visual|=sprite_mask('flora7',(gxv+sign*120,gyv-22),83,wx,wy)
  # One arcade/foliage overhang tile plus hero footprint, not a collider change.
  visual=ndi.binary_dilation(visual,iterations=2)
  clear=ndi.distance_transform_edt(valid&~visual)
 walk=valid&~visual
 preferred=int(round((np.mean(np.array(k['path'])[:,0])-p[0])/8+32))
 # select original road anchor on each side (near recorded runtime endpoints, slightly farther from wall)
 f=np.array(r['from']);t=np.array(r['to']);direct=np.sign(t[1]-f[1])
 def anchor(v,side):
  coords=np.argwhere(walk&oldc&(clear>=2.0)&((xx%2)==0)&((yy%2)==0))
  coords=coords[((coords[:,0]-32)*direct*side)>=3]
  world=p+(coords[:,::-1]-32)*8
  # target 36 farther from obstruction, stay on road with valid clearance.
  target=v+np.array([0,direct*side*32])
  if gate:
   target=np.array([gate[1],gate[2]+(-210 if direct*side<0 else 60)])
  idx=np.argmin(np.linalg.norm(world-target,axis=1)+np.maximum(0,24-clear[coords[:,0],coords[:,1]]*8)*1.0)
  z=coords[idx];return (int(z[1]),int(z[0]))
 start=anchor(f,-1);end=anchor(t,1)
 route=a_star(walk,clear,start,end,preferred,oldc)
 centers=p+(np.asarray(route)-32)*8
 pathmask=np.zeros((65,65),bool)
 for x,y in route:pathmask[y,x]=1
 dist=ndi.distance_transform_edt(~pathmask)*8
 # Region around structural blocker and corrected connector. Only core guide cells align with 16px world sample centers.
 minx,miny=np.min(centers,axis=0);maxx,maxy=np.max(centers,axis=0)
 gx0,gy0=grid(min(minx,p[0])-52,min(miny,p[1])-52);gx1,gy1=grid(max(maxx,p[0])+52,max(maxy,p[1])+52)
 for y in range(gy0,gy1+1):
  for x in range(gx0,gx1+1):
   wx,wy=getpos(x,y);ix=int((wx-p[0])/8+32);iy=int((wy-p[1])/8+32)
   if not(0<=ix<65 and 0<=iy<65):continue
   if not walk[iy,ix]:new[y,x]=0
   elif clear[iy,ix]<1.5: new[y,x]=min(new[y,x],64)
   # Real centreline and soft bevel (new road core >=80). Never paint solid pixels, approach near obstacles gradually.
   if walk[iy,ix] and dist[iy,ix]<=48:
    paint=max(0,int(135-dist[iy,ix]*2.0))
    if clear[iy,ix]<1.5:paint=min(paint,64)
    new[y,x]=max(new[y,x],paint)
 plans.append({'name':r['name'],'p':r['p'],'from':centers[0].tolist(),'to':centers[-1].tolist(),'path':centers.tolist(),'roi':[gx0,gy0,gx1,gy1]})
 print(r['name'],'start',centers[0],'end',centers[-1],'path approx',np.round(centers[::max(1,len(centers)//6)]).tolist(),'min clearance',round(min(clear[y,x]*8 for x,y in route)))
# Fishing trails within 98 units of actual hydro. Dry site behind south shore.
for j,(from_,to_,hyd) in enumerate([((5528,-536),(5520,-601),(5520,-664)),((-4376,6344),(-4360,6286),(-4360,6220)),((-1096,4936),(-1090,4878),(-1090,4810))]):
 x0,y0=grid(min(from_[0],to_[0])-45,min(from_[1],to_[1])-45);x1,y1=grid(max(from_[0],to_[0])+45,max(from_[1],to_[1])+45)
 a=np.array(from_);b=np.array(to_);delta=b-a
 for y in range(y0,y1+1):
  for x in range(x0,x1+1):
   c=np.array(getpos(x,y));t=np.clip(np.dot(c-a,delta)/np.dot(delta,delta),0,1);dist=np.linalg.norm(c-a-t*delta)
   if np.linalg.norm(c-np.array(hyd))<47:continue
   paint=max(0,int(123-dist*2.0))
   new[y,x]=max(new[y,x],paint)
 plans.append({'name':'fish'+str(j+1),'from':list(from_),'to':list(to_),'hydro':list(hyd),'path':[list(from_),list(to_)],'roi':[x0,y0,x1,y1]})
# Keep original geometry guide exact. The public/current guide now reflects physical roads.
shutil.copyfile(ART/'guide.png',ART/'generationGuide.png')
new[537,1684]=64 # remove isolated one-cell core at Köz Ocağı wall fringe
guide[:,:,1]=new
Image.fromarray(guide).save(ART/'guide.png',optimize=True)
(Q/'routes.json').write_text(json.dumps(plans,indent=2))
print('Guide changed',np.count_nonzero(old!=new),'core old',sum((old>=80).flat),'new',sum((new>=80).flat))
