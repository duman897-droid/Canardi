"""V21 original scoped pixel art. Source from V20-C (the project's own tree sprites).
Run only on V20-C copy. Generates 2x grid prepared tiles; existing 600x600 art elsewhere unchanged.
"""
from PIL import Image
from pathlib import Path
import numpy as np
ART=Path(__file__).resolve().parents[2]/'art'
guide=np.array(Image.open(ART/'guide.png'))
def hash2(x,y):
 return ((x.astype(np.int64)*73856093)^(y.astype(np.int64)*19349663))&0x7fffffff
def field(x,y,points,widths):
 best=np.full(x.shape,-9999.0)
 for (ax,ay),(bx,by),aw,bw in zip(points,points[1:],widths,widths[1:]):
  dx=bx-ax;dy=by-ay
  t=np.clip(((x-ax)*dx+(y-ay)*dy)/(dx*dx+dy*dy),0,1)
  dist=np.sqrt((x-ax-t*dx)**2+(y-ay-t*dy)**2)
  best=np.maximum(best,aw+(bw-aw)*t-dist)
 return best
def road_field(x,y):
 # Asymmetric plaza with winding organic branches terminating on existing route approaches.
 bias=np.sin(x/29+y/61)*4+np.cos(y/15-x/27)*3
 rx=(x-1108+19*np.sin(y/54))/308
 ry=(y-913+15*np.sin(x/75))/136
 plaza=(1-np.sqrt(rx*rx+ry*ry))*135
 # Worn compacted-earth outside and irregular limestone centers.
 west=field(x,y,[(280,901),(422,895),(563,920),(679,884),(782,918),(872,939),(985,926)],[20,27,25,29,33,39,44])
 east=field(x,y,[(1240,920),(1370,897),(1485,924),(1586,891),(1690,909)],[45,37,28,30,23])
 north=field(x,y,[(1095,836),(1085,780),(1109,735),(1097,697),(1078,653),(1098,608)],[39,33,27,25,23,16])
 south=field(x,y,[(1108,1000),(1118,1067),(1091,1110),(1124,1192),(1107,1294)],[43,35,31,26,16])
 # Small graded local approach to house and stall; path stays part of the existing traversable apron.
 return np.maximum.reduce([plaza,west,east,north,south])+bias
def stone_style(x,y):
 # Irregular pavers: globally anchored jittered Voronoi shards with offset masonry grain.
 # Three material family ramps: granite, worn sandstone and flint. Center distance yields
 # a narrow chisel bevel; visible chips and seams are native owned pixels.
 gy=np.floor_divide(y,15);gx=np.floor_divide(x,21)
 first=np.full(x.shape,1e8);second=first.copy();cx=x.copy();cy=y.copy();code=np.zeros(x.shape,np.int64)
 for j in [-2,-1,0,1,2]:
  for i in [-1,0,1]:
   ux=gx+i;uy=gy+j;z=hash2(ux,uy)
   px=ux*21+4+z%13+((uy%2)*9);py=uy*15+3+(z//7)%9
   dist=(x-px)**2+((y-py)*1.32)**2
   better=dist<first
   second=np.where(better,first,np.minimum(second,dist));first=np.where(better,dist,first)
   cx=np.where(better,px,cx);cy=np.where(better,py,cy);code=np.where(better,z,code)
 dx=x-cx;dy=y-cy
 family=code%3
 ramps=np.array([[143,132,113],[131,117,96],[126,132,126]],dtype=np.int16)
 value=((code//19)%5)-2
 color=ramps[family]+value[...,None]*np.array([5,5,4])
 seam=(second-first)<48
 bevel=(second-first)<126
 color+=np.where((bevel&((dx+dy)<0))[...,None],np.array([15,15,13]),0)
 color-=np.where((bevel&((dx+dy)>0))[...,None],np.array([16,17,15]),0)
 color-=np.where(seam[...,None],np.array([38,37,34]),0)
 # Small fracture facets, moss patches in selected joints, directional highlight specks.
 grain=hash2(x//4,y//4)
 color+=(((grain%3)-1)*3)[...,None]*np.array([1,1,1])
 chipped=((code%7==0)&(np.abs(dx-dy)<2)&(dy>0)&(first>36))
 color[chipped]-=[15,15,12]
 damp=seam&(code%13==0)
 color[damp]=[89,102,69]
 # Whole outer pavers are admitted or rejected from the contour at their centers.
 edge=road_field(cx,cy)
 keep=(edge>3)|((edge>-13)&((code%11)<np.clip((edge+13)*.50,0,11)))
 return np.clip(color,0,255).astype(np.uint8),keep,edge,code
for iy in (8,9):
 for ix in (10,11):
  n=ix+iy*24
  old=np.array(Image.open(ART/f'landpilot{n}.png').convert('RGB'))
  src=np.array(Image.open(ART/f'land{n}.png').convert('RGB'))
  yy,xx=np.mgrid[:600,:600]
  X=ix*1200-12000+xx*2;Y=iy*1200-9600+yy*2
  g=guide[np.clip((Y+9600)//16,0,guide.shape[0]-1),np.clip((X+12000)//16,0,guide.shape[1]-1)]
  allowed=(X>=285)&(X<1690)&(Y>=465)&(Y<1300)&(g[:,:,0]==0)
  if not np.any(allowed):continue
  # Preserve V20-C garden details while restoring base material at old paved pixels.
  src_green=src[:,:,1].astype(int)>src[:,:,0].astype(int)+15
  old_gray=(old[:,:,1].astype(int)<old[:,:,0].astype(int)+10)&(old[:,:,2].astype(int)>old[:,:,0].astype(int)-58)
  work=old.copy()
  restore=allowed&old_gray
  work[restore]=src[restore]
  fall=np.minimum.reduce([X-285,1690-X,Y-465,1300-Y])
  d=road_field(X,Y)
  # Preserve water and blend at strict mask boundaries. Irregular compacted dirt and scattered grit.
  sat=src[:,:,0].astype(int)-src[:,:,1].astype(int)
  water=src[:,:,2].astype(int)>src[:,:,0].astype(int)+22
  grain=(hash2(X//6,Y//4)%7)-3
  fringe=allowed&~water&(d>-27)&(fall>2)
  dirt=np.array([164,131,83])+grain[...,None]*np.array([2,2,1])
  alpha=np.clip((d+28)/16,0,1)*np.clip(fall/20,0,1)
  mix=src.astype(float)*(1-alpha[...,None])+dirt*alpha[...,None]
  work[fringe]=np.uint8(np.clip(mix[fringe],0,255))
  stones,keep,edge,cod=stone_style(X,Y)
  # Fade whole pavers across the last 90 world units, never a rigid straight cap.
  ends=np.minimum.reduce([X-285,1690-X,Y-465,1300-Y])
  endkeep=(ends>82)|(cod%17<np.clip(ends/5,0,17))
  mask=allowed&~water&keep&endkeep&(d>-18)
  work[mask]=stones[mask]
  work[~allowed]=old[~allowed]
  Image.fromarray(work).save(ART/f'landpilot{n}.png',optimize=True)
  assert np.array_equal(work[~allowed],old[~allowed])
  print('TILE',n,'changed',np.count_nonzero((work!=old).any(axis=2)), 'stone',mask.sum())
# Third and fourth silhouettes : recolor two owned 250px trees into matching forest gold/green
# foliage; maintain all original trunk pixels and alpha. Amber birch becomes olive leaf / ivory bark.
for original,dst in [('crown4','crownPilot4'),('crown0','crownPilot0')]:
 im=Image.open(ART/(original+'.png')).convert('RGBA')
 a=np.array(im);h,w=a.shape[:2];Y,X=np.mgrid[:h,:w]
 hsv=np.array(im.convert('RGB').convert('HSV')).astype(float)
 H,S,V=hsv[:,:,0],hsv[:,:,1],hsv[:,:,2]
 if original=='crown4':
  # The white trunk is not yellow/orange saturated; lower roots and red floor leaves stay intact.
  m=(a[:,:,3]>0)&(Y<190)&(H<45)&(S>125)
  H[m]=np.clip(79+(H[m]-20)*.65,63,103)
  S[m]*=.72;V[m]*=.65
  fallen=(Y>227)&(a[:,:,3]>0)&((H<9)|(H>244))&(S>145)
  H[fallen]=48; S[fallen]*=.64;V[fallen]*=.57
  m=m|fallen
 else:
  m=(a[:,:,3]>0)&(Y<194)&(H>30)&(H<185)&(S>95)
  H[m]=np.clip(81+(H[m]-66)*.55,48,115)
  S[m]*=.70;V[m]*=.84
 out=Image.fromarray(np.uint8(np.clip(hsv,0,255)),'HSV').convert('RGBA')
 # Convert only foliage; preserve original RGBA elsewhere rather than HSV round-trip.
 b=np.array(out);a[m,:3]=b[m,:3]
 result=Image.fromarray(a,'RGBA')
 result.save(ART/(dst+'.png'))
 print('NEW_TREE',dst,result.size,'folio',m.sum())
