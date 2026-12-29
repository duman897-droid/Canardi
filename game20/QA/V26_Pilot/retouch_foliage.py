"""V26 authored foliage overlay in original source geometry.
Retains exact alpha, all original poses and tree wind/canopy class. No external art.
Run from this directory; previews are source normal-scale composites, not Godot.
"""
from pathlib import Path
from PIL import Image, ImageDraw
import numpy as np, json, hashlib
HERE=Path(__file__).resolve().parent
SRC=HERE.parent.parent/'integrated/game20/art'
COLORS=['263e2d','385b3e','4f7d4c','6ca35f','a2cf73']
def rgb(h):return tuple(bytes.fromhex(h))
P=[rgb(s) for s in COLORS]
def mask_tree(rgb, y):
 r,g,b=rgb.astype('int16').transpose(2,0,1)
 return (y<107.5)|((g>r+5)&(g>b*.73))|((b>r+15)&(g>r))
# Authored, tapered branch ridges following source needle strata: 2–5
# source pixels wide, down/up slope from west to central trunk.
RIDGES=[[(94,18),(100,10)],[(80,31),(94,25),(102,20)],[(66,45),(83,43),(96,31)],
 [(53,63),(74,58),(91,48)],[(48,88),(69,81),(84,73)],[(34,94),(48,91),(67,85)],
 [(22,121),(49,117),(70,108)],[(51,133),(73,122),(94,106)],
 [(82,95),(98,89),(102,79)],[(96,144),(111,130),(113,123)],
 [(67,150),(84,145),(97,133)],[(25,163),(44,155),(58,151)],
 [(52,186),(75,172),(90,162)],[(104,169),(119,155),(127,144)]]
SHADOW=[[(102,29),(115,43),(137,48)],[(99,59),(111,67),(141,76)],
 [(96,79),(109,91),(132,102)],[(110,107),(125,117),(145,125)],
 [(91,123),(108,140),(130,150)],[(126,151),(148,161),(175,171)],
 [(88,166),(107,180),(116,190)],[(65,190),(85,184)]]
WOOD=[[(98,191),(95,208),(88,218),(73,225)],[(111,185),(104,205),(110,224),(104,236)],
 [(118,193),(118,208),(127,221),(143,228)],[(93,213),(80,218),(64,231)]]
def lines(sz,paths,width):
 m=Image.new('1',sz);d=ImageDraw.Draw(m)
 for j,l in enumerate(paths):d.line(l,fill=1,width=width+(j%2))
 return np.asarray(m,dtype=bool)
def tree(key):
 src=Image.open(SRC/(key+'.png')).convert('RGBA'); a=np.asarray(src).copy();r,g,b,al=a.astype('int16').transpose(2,0,1)
 y,x=np.indices(al.shape);lum=.25*r+.58*g+.17*b;source_mask=mask_tree(a[:,:,:3],y)
 leaf=((g>r+5)&(g>b*.73))|((b>r+15)&(g>r))
 rgb_data=a[:,:,:3].astype('int16')
 # Keep original bright needles, push a connected NW branch rim toward warmer
 # living olive tone; retain existing cool shadow lobes, no blanket recolor.
 ridge=lines(src.size,RIDGES,6)&leaf&(al>=192)&(lum>=72)&(lum<185)
 rgb_data[ridge,0]+=12;rgb_data[ridge,1]+=22;rgb_data[ridge,2]+=3
 deep=lines(src.size,SHADOW,5)&leaf&(al>=192)&(lum>=22)&(lum<108)
 rgb_data[deep,0]-=5;rgb_data[deep,1]-=14;rgb_data[deep,2]-=4
 # Preserve twig/root contours; only strengthen a few central warm highlights.
 bark=lines(src.size,WOOD,5)&(r>g+13)&(r>b+13)&(y>180)&(al>=192)&(lum>=54)&(lum<170)
 rgb_data[bark,0]-=3;rgb_data[bark,1]+=22;rgb_data[bark,2]+=5
 q=np.clip(rgb_data,0,255).astype('uint8');new_mask=mask_tree(q,y)
 q[new_mask!=source_mask]=a[new_mask!=source_mask,:3]
 candidate=a.copy();candidate[:,:,:3]=q
 assert np.array_equal(a[:,:,3],candidate[:,:,3]);assert np.array_equal(source_mask,mask_tree(candidate[:,:,:3],y))
 im=Image.fromarray(candidate,'RGBA'); fn=HERE/(key+'_v26.png');im.save(fn)
 # Existing exact Land canopy predicate alpha (v23_missing true fallback has no extra for crown2).
 cover=candidate.copy(); affected=source_mask&(y<=src.height*.83)&(al>0)
 cover[affected,3]=np.floor(al[affected]*.34+.5).astype('uint8')
 Image.fromarray(cover,'RGBA').save(HERE/(key+'_v26_cover.png'))
 h=164; w=round((src.width+24)/src.height*h/2)*2
 c=Image.new('RGBA',(w*2,h),'#314035')
 for j,item in enumerate((src,im)):
  p=Image.new('RGBA',(src.width+24,src.height));p.paste(item,(12,0))
  c.alpha_composite(p.resize((w//2,h//2),Image.Resampling.LANCZOS).resize((w,h),Image.Resampling.NEAREST),(j*w,0))
 c.convert('RGB').resize((c.width*2,c.height*2),Image.Resampling.NEAREST).save(HERE/(key+'_v26_source_ab.png'))
 return metric(key,src,im,fn,True)
def metric(key,src,im,path,mask=False):
 a=np.asarray(src);b=np.asarray(im);assert np.array_equal(a[:,:,3],b[:,:,3])
 visible=a[:,:,3]>0; changed=np.any(a[:,:,:3]!=b[:,:,:3],axis=2)&visible
 return dict(key=key,size=list(src.size),alpha_exact=True,cover_class_exact=mask if mask else None,visible=int(visible.sum()),changed=int(changed.sum()),changed_pct=round(float(changed.sum()/visible.sum()*100),3),sha256=hashlib.sha256(path.read_bytes()).hexdigest())
# Base swatches are the project's V23 original foliage/wood/gold ramp only.
# Species differentiation without changing endpoints, roots, or pose geometry.
SEDGE={(32,70,44):P[0],(31,61,43):P[0],(43,75,44):P[1],(53,100,49):P[1],(68,114,53):P[2],
 (84,137,60):P[2],(88,137,58):P[3],(123,162,73):P[3],(151,180,85):P[4]}
RUSH={**SEDGE,(84,137,60):P[3],(88,137,58):P[2],(151,180,85):rgb('ae925f')}
FERN={(38,70,45):P[0],(48,95,50):P[1],(69,119,57):P[2],(87,139,62):P[2],(102,139,64):P[3],(125,166,75):P[3]}
# Seven curved frond spines per pose, drawn on source alpha. Neutral base
# at (13,20) invariant. Short alternating leaflets identify fern at small size.
FRONDS=[
 [[(13,20),(10,14),(7,10),(6,6)],[(13,19),(12,12),(14,7),(13,2)],[(14,20),(16,14),(18,9),(21,5)],[(14,20),(19,17),(24,13),(28,10)],[(12,19),(8,16),(3,13)],[(13,20),(12,18),(8,18)]],
 [[(13,20),(10,14),(8,10),(7,6)],[(13,19),(13,12),(15,7),(15,2)],[(14,20),(17,14),(19,9),(22,5)],[(14,20),(19,17),(25,13),(29,10)],[(12,19),(8,16),(3,13)],[(13,20),(12,18),(8,18)]],
 [[(13,20),(10,14),(9,10),(8,6)],[(13,19),(14,12),(16,7),(17,2)],[(14,20),(17,14),(20,9),(23,5)],[(14,20),(19,17),(25,13),(30,10)],[(12,19),(8,16),(3,13)],[(13,20),(12,18),(8,18)]],
 [[(13,20),(10,17),(7,14),(4,12)],[(13,20),(11,16),(10,12),(11,9)],[(14,20),(17,16),(19,12)],[(14,20),(20,18),(25,15),(28,14)],[(12,20),(7,18),(3,16)]],
 [[(13,20),(12,17),(10,14),(10,12)],[(13,20),(15,16),(18,12),(19,9)],[(14,20),(19,16),(25,12)],[(14,20),(20,18),(27,15),(30,14)],[(12,20),(8,18),(5,16)]]
]
def plant(kind,frame):
 key=kind+str(frame); src=Image.open(SRC/(key+'.png')).convert('RGBA');a=np.asarray(src).copy()
 al=a[:,:,3];v=al>0;out=a.copy()
 lookup={'forestSedge':SEDGE,'forestRush':RUSH,'forestFern':FERN}[kind]
 assigned=np.zeros_like(v)
 for old,new in lookup.items():
  m=np.all(a[:,:,:3]==old,axis=2)&v;out[m,:3]=new;assigned|=m
 if not np.all(assigned[v]):raise ValueError((key, 'unknown source swatch',np.unique(a[:,:,:3][v&~assigned],axis=0)))
 if kind=='forestFern':
  # Dark lines separate visible fronds from same-color interior; their
  # light ribs share the source pose's exact contour and parent coordinates.
  shadow=lines(src.size,FRONDS[frame],1)&v
  out[shadow,:3]=P[0]
  im=Image.fromarray(out,'RGBA');d=ImageDraw.Draw(im)
  for i,path in enumerate(FRONDS[frame]):
   points=[]
   for (x0,y0),(x1,y1) in zip(path,path[1:]):
    n=max(abs(x1-x0),abs(y1-y0)); points.extend([(round(x0+(x1-x0)*j/n),round(y0+(y1-y0)*j/n)) for j in range(n)])
   points.append(path[-1])
   for j,(x,y) in enumerate(points):
    if j<2 or not (0<=x<src.width and 0<=y<src.height) or not v[y,x]:continue
    # Ribs are mid-light green not glowing yellow; alternating leaflets.
    d.point((x,y),fill=P[3]+(255,))
    if j%3==1:
     for dx,dy in [(-1,-1),(1,0)]:
      xx=x+dx; yy=y+dy
      if 0<=xx<src.width and 0<=yy<src.height and v[yy,xx]:d.point((xx,yy),fill=P[2]+(255,))
   x,y=points[-1]
   if 0<=x<src.width and 0<=y<src.height and v[y,x]:d.point((x,y),fill=P[3]+(255,))
  out=np.asarray(im).copy();out[:,:,3]=al
  # Entire foliage silhouette and planted base retain source alpha.
  out[~v]=a[~v]
 im=Image.fromarray(out,'RGBA');fn=HERE/(key+'_v26.png');im.save(fn)
 return metric(key,src,im,fn)
if __name__=='__main__':
 report=[tree(k) for k in ('crown2','crownPilot2')]
 for kind in ('forestSedge','forestFern','forestRush'):
  for frame in range(5):report.append(plant(kind,frame))
 (HERE/'metrics.json').write_text(json.dumps(report,indent=2))
 # Source A/B filmstrip at 4px enlargement; native 1x inset for actual footprint.
 out=Image.new('RGBA',(1200,580),'#314035'); d=ImageDraw.Draw(out)
 for j,kind in enumerate(('forestSedge','forestFern','forestRush')):
  for f in range(5):
   key=kind+str(f); src=Image.open(SRC/(key+'.png')).convert('RGBA'); dst=Image.open(HERE/(key+'_v26.png')).convert('RGBA')
   x=f*240;y=j*190
   d.text((x,y),key+' A | B',fill='white')
   for i,item in enumerate((src,dst)):
    out.alpha_composite(item.resize((item.width*3,item.height*3),Image.Resampling.NEAREST),(x+i*112,y+18))
    out.alpha_composite(item,(x+i*112,y+110))
 out.convert('RGB').save(HERE/'plants_ab.png')
 print(json.dumps(report,indent=2))
