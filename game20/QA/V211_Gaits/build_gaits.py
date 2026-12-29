"""Original authored pose paths and redrawn lower-limb pixel art from approved existing sprites.
Upper sprites/cloth/weapon details sampled from local project art only, no external material.
"""
from PIL import Image, ImageDraw, ImageFont
from pathlib import Path
import math,json,hashlib
P=Path('game20/art')
OUT=Path('game20/art')
S={k:Image.open(P/(k+'.png')).convert('RGBA') for k in ['a0','a1','a2','a3']+['w'+str(i) for i in range(8)]+['hero'+str(i) for i in range(16)]}
# Positions are an authored native 128px canvas. Each cycle has eight different knee/ankle paths.
SIDE_RUN=[(18,18,28,39),(12,23,16,43),(2,25,-2,43),(-13,21,-24,39),(-19,14,-32,27),(-7,9,-25,14),(17,9,1,28),(25,14,24,33)]
SIDE_WALK=[(7,22,14,42),(5,25,8,43),(0,25,-1,43),(-7,24,-10,42),(-12,22,-19,36),(-7,14,-16,31),(6,14,0,36),(13,18,13,39)]
# front/back projected swing paths: knee lateral shift, knee vertical, ankle lateral shift, ankle vertical.
FRONT_RUN=[(3,23,3,42),(1,26,0,43),(0,25,-1,40),(-2,19,-3,31),(-3,12,-3,23),(-2,9,-2,20),(2,12,5,29),(4,21,4,37)]
FRONT_WALK=[(2,23,3,41),(1,26,1,42),(0,26,-1,42),(-1,23,-2,37),(-2,18,-2,32),(-1,16,-1,31),(1,18,3,35),(3,22,3,39)]
# Distinct material ramps: preserved role palette, outlined leather knee and strapped boot.
PAL=[
 {'outline':'281c2a','cloth':'c89b80','cloth_sh':'88616c','cloth_hi':'e5c29c','boot':'714432','boot_sh':'432632','boot_hi':'aa6b42','strap':'d49358','edge':'2b202b'},
 {'outline':'242029','cloth':'594033','cloth_sh':'362b29','cloth_hi':'8f6850','boot':'744631','boot_sh':'4e3030','boot_hi':'b87d43','strap':'d1a861','edge':'282027'},
 {'outline':'292231','cloth':'6273be','cloth_sh':'374470','cloth_hi':'96a4df','boot':'5d4942','boot_sh':'392e38','boot_hi':'95776b','strap':'d8ad68','edge':'29232e'}
]
def poly(d,pts,c):d.polygon([(round(x),round(y)) for x,y in pts],fill='#'+c)
def rgbhex(c):return tuple(int(c[i:i+2],16) for i in (0,2,4))
def dark(c,k=.76):return ''.join(f'{round(a*k):02x}' for a in rgbhex(c))
def vadd(a,b,k=1):return(a[0]+b[0]*k,a[1]+b[1]*k)
def norm(a,b):
 dx=b[0]-a[0];dy=b[1]-a[1];l=max(math.hypot(dx,dy),1)
 return dx/l,dy/l
def segment(d,a,b,r0,r1,pal,far=False,boot=False):
 u=norm(a,b);n=(-u[1],u[0])
 p=[vadd(a,n,r0),vadd(b,n,r1),vadd(b,n,-r1),vadd(a,n,-r0)]
 poly(d,p,pal['outline'])
 # draw interior on absolute ends 1.5px inward and local upper-left light
 aa=vadd(a,u,1.2);bb=vadd(b,u,-.5)
 rr0=max(2,r0-1.5);rr1=max(2,r1-1.5)
 base='boot' if boot else 'cloth'
 c=dark(pal[base],.82) if far else pal[base]
 poly(d,[vadd(aa,n,rr0),vadd(bb,n,rr1),vadd(bb,n,-rr1),vadd(aa,n,-rr0)],c)
 sh=dark(pal[base+'_sh'],.86) if far else pal[base+'_sh']
 # shaded lower-right third, never broad noisy grain
 poly(d,[vadd(aa,n,-rr0),vadd(bb,n,-rr1),vadd(bb,n,-rr1*.35),vadd(aa,n,-rr0*.45)],sh)
 hi=dark(pal[base+'_hi'],.82) if far else pal[base+'_hi']
 poly(d,[vadd(aa,n,rr0-.4),vadd(bb,n,rr1-.4),vadd(bb,n,rr1*.5),vadd(aa,n,rr0*.5)],hi)
 if boot:
  # leather bands wrap across shin in its local coordinate frame
  for t in [.23,.58]:
   m=(aa[0]+(bb[0]-aa[0])*t,aa[1]+(bb[1]-aa[1])*t)
   r=(rr0+(rr1-rr0)*t)-.2
   poly(d,[vadd(vadd(m,u,-1.2),n,r),vadd(vadd(m,u,1.2),n,r),vadd(vadd(m,u,1.2),n,-r),vadd(vadd(m,u,-1.2),n,-r)],dark(pal['strap'],.65 if far else .85))
 # knit/armour fold near knee visible as a short articulated edge
 if not boot:
  m=vadd(b,u,-4)
  poly(d,[vadd(m,n,rr1*.75),vadd(vadd(m,u,2),n,rr1*.55),vadd(vadd(m,u,2),n,-rr1*.75),vadd(m,n,-rr1*.75)],sh)

def foot(d,ank,pal,far,view,phase):
 x,y=ank
 # side foot extends in front; toe angle follows foot lift at recovery.
 if view=='s':
  lift=[-2,-1,0,-1,-7,-8,-4,-1][phase]
  f=[(x-5,y-4),(x+2,y-6),(x+10,y-2+lift),(x+13,y+1+lift),(x+10,y+5+lift),(x-3,y+6),(x-7,y+2)]
  inside=[(x-4,y-2),(x+2,y-4),(x+9,y+lift),(x+11,y+1+lift),(x+8,y+3+lift),(x-2,y+4),(x-5,y+1)]
  stripe=[(x-2,y-1),(x+5,y-2+lift),(x+9,y+lift),(x+5,y+1+lift),(x,y+1)]
 else:
  # front toe elongated, back heel small; preserve source-scale grounded projected shape.
  b=6 if view=='f' else 4
  f=[(x-6,y-5),(x+5,y-5),(x+8,y+1),(x+7,y+b),(x-7,y+b),(x-8,y+1)]
  inside=[(x-5,y-4),(x+4,y-4),(x+6,y),(x+5,y+b-2),(x-5,y+b-2),(x-6,y)]
  stripe=[(x-4,y-1),(x+4,y-1),(x+5,y+1),(x-5,y+1)]
 poly(d,f,pal['outline'])
 poly(d,inside,dark(pal['boot'],.8) if far else pal['boot'])
 poly(d,stripe,dark(pal['boot_hi'],.7) if far else pal['boot_hi'])

# Explicit source crop polygons, joints and class-specific original boots.  Rotations are
# local to one limb, not full-character mirroring or whole-sprite resampling.  Each frame
# assembles two distinct lower-limb drawings and retains the original shaded texture.
BOOT_SOURCE={
 (0,'s'):('a3',[(82,91),(97,88),(103,100),(109,106),(120,104),(123,112),(121,121),(103,127),(94,121),(89,108),(84,103)],(91,96),(100,115)),
 (1,'s'):('hero4',[(68,91),(81,87),(88,92),(93,103),(104,107),(109,110),(109,120),(101,127),(91,127),(83,116),(76,106),(71,102)],(81,95),(91,115)),
 (2,'s'):('hero12',[(69,91),(84,91),(90,95),(95,105),(105,103),(109,107),(109,114),(101,123),(93,127),(84,120),(80,110),(75,104)],(82,100),(91,114)),
 (0,'f'):('w0',[(55,93),(73,93),(74,101),(72,115),(77,119),(77,126),(57,127),(53,121),(56,111)],(64,96),(64,117)),
 (0,'b'):('w4',[(34,97),(49,96),(50,109),(48,117),(51,121),(49,126),(34,126),(32,122),(36,116)],(42,100),(42,118)),
 (1,'f'):('hero0',[(53,102),(68,101),(71,106),(68,116),(78,120),(78,127),(58,127),(52,122),(53,113)],(61,105),(61,119)),
 (1,'b'):('hero2',[(48,104),(67,104),(68,115),(73,121),(73,127),(52,127),(47,122)],(58,107),(59,119)),
 (2,'f'):('hero8',[(51,102),(66,101),(67,113),(70,119),(70,126),(51,127),(49,121)],(58,105),(59,119)),
 (2,'b'):('hero10',[(53,105),(68,105),(69,116),(75,121),(75,127),(55,127),(51,122)],(61,108),(62,120)),
}
THIGH_SOURCE={
 0:('a3',[(59,75),(74,73),(88,78),(96,86),(97,93),(90,98),(78,96),(70,86),(61,86)],(70,78),(89,92)),
 1:('hero4',[(57,77),(70,76),(82,84),(85,91),(79,96),(73,95),(63,89),(57,86)],(65,80),(79,91)),
 2:('hero12',[(65,82),(79,80),(85,88),(86,95),(80,100),(74,96),(68,89)],(72,84),(80,96)),
}
from PIL import ImageChops
def piece_data(spec):
 key,polygon,a,b=spec
 src=S[key].copy()
 m=Image.new('L',src.size,0);ImageDraw.Draw(m).polygon(polygon,fill=255)
 src.putalpha(ImageChops.multiply(src.getchannel('A'),m))
 return src,a,b
BOOTS={k:piece_data(v) for k,v in BOOT_SOURCE.items()}
THIGHS={k:piece_data(v) for k,v in THIGH_SOURCE.items()}
def reposed(im,piece,a,b,far=False,darken=.80):
 src,sa,sb=piece
 u=norm(sa,sb);v=(-u[1],u[0]);t=norm(a,b);n=(-t[1],t[0])
 ls=max(math.dist(sa,sb),1);ld=max(math.dist(a,b),1)
 # Keep source width; collapse/stretch length moderately as knee bends; preserve texel-cluster silhouette.
 p=ls/ld
 q=1.0
 m00=u[0]*t[0]*p+v[0]*n[0]*q;m01=u[0]*t[1]*p+v[0]*n[1]*q
 m10=u[1]*t[0]*p+v[1]*n[0]*q;m11=u[1]*t[1]*p+v[1]*n[1]*q
 m02=sa[0]-m00*a[0]-m01*a[1];m12=sa[1]-m10*a[0]-m11*a[1]
 result=src.transform(im.size,Image.Transform.AFFINE,(m00,m01,m02,m10,m11,m12),Image.Resampling.NEAREST)
 if far:
  lr,lg,lb,la=result.split()
  result=Image.merge('RGBA',(lr.point(lambda c:round(c*darken)),lg.point(lambda c:round(c*darken)),lb.point(lambda c:round(c*darken)),la))
 im.alpha_composite(result)

def leg(im,hip,knee,ank,pal,far,view,phase,role):
 d=ImageDraw.Draw(im)
 # Underpaint the seam between separate illustrated thigh and boots.
 segment(d,hip,knee,8.0,7.0,pal,far,False)
 if view=='s':reposed(im,THIGHS[role],hip,knee,far)
 # Original highly detailed leather/metal boot, relocated on authored joint path.
 # Foot pivots end at ankle, then original source toe silhouette rotates naturally.
 # Projected front/back leg boots use view-specific artwork, no side pieces pasted vertically.
 reposed(im,BOOTS[(role,view)],knee,ank,far)

def body_mask(k,role,view,gait):
 im=S[k].copy();w,h=im.size
 m=Image.new('L',im.size,0);d=ImageDraw.Draw(m)
 def draw(p):d.polygon(p,fill=255)
 # Preserve the actual illustrated upper face, gear / cape. Shape-specific cut-outs exclude original foot/leg.
 if view=='s':
  if role==0:
   if k=='a0':
    draw([(0,0),(w,0),(w,77),(79,77),(70,85),(63,91),(45,97),(30,94),(0,85)])
    draw([(57,65),(65,70),(91,103),(101,116),(91,115),(59,91),(50,82)])
    hip=(66,79)
   elif k=='a1':
    draw([(0,0),(w,0),(w,74),(85,74),(74,80),(67,88),(49,94),(23,90),(5,82),(0,82)])
    draw([(45,58),(55,64),(51,74),(29,97),(6,109),(8,99),(32,70)])
    hip=(75,79)
   elif k=='a2':
    draw([(0,0),(w,0),(w,74),(83,74),(74,79),(63,89),(43,91),(24,89),(0,80)])
    draw([(45,58),(55,65),(49,74),(27,98),(8,111),(9,100),(31,70)])
    hip=(68,80)
   else:
    draw([(0,0),(w,0),(w,74),(88,74),(76,81),(64,89),(43,96),(22,91),(0,84)])
    draw([(52,60),(64,67),(55,80),(37,101),(26,113),(25,105),(40,80)])
    hip=(76,80)
  elif role==1:
   draw([(0,0),(w,0),(w,74),(82,74),(75,79),(65,87),(53,88),(45,82),(0,88)])
   hip=(68 if k=='hero4' else 62,79)
  else:
   draw([(0,0),(w,0),(w,73),(80,73),(76,86),(75,95),(66,101),(42,101),(29,100),(4,102),(0,89)])
   # Preserve diagonal gold staff to base; blade/tool remains in the actual illustrated hand.
   # hero12/13 staff points up-right and ends around lower diagonal at x48,y105.
   draw([(w-27,42),(w,31),(w,60),(78,76),(64,91),(47,106),(43,104),(57,85),(69,69)])
   hip=(64 if k=='hero12' else 60,81)
 else:
  if role==0:
   draw([(0,0),(w,0),(w,94),(w-12,96),(w-24,95),(22,95),(0,89)])
   if view=='f':draw([(14,69),(33,68),(30,92),(23,112),(14,122),(12,114),(20,89)])
   else:draw([(w-33,65),(w-13,68),(w-10,92),(w-3,116),(w-12,119),(w-22,94)])
   hip=(int(w*(.58 if view=='f' else .47)),83)
  elif role==1:
   if view=='f':
    # Central waist above new knee; preserve separate green side cloth and bow.
    draw([(0,0),(w,0),(w,94),(w-12,108),(w-18,108),(w-21,94),(w-26,90),(w-35,86),(w-47,87),(w-50,93),(w-62,105),(0,105)])
   elif k=='hero3':
    # Follow raised patterned hem, deliberately exclude old two boot (brown) pixels below.
    draw([(0,0),(w,0),(w,99),(w-10,101),(w-19,96),(w-18,90),(w-26,91),(w-37,96),(w-46,96),(w-55,100),(w-64,105),(0,99)])
   else:
    draw([(0,0),(w,0),(w,100),(w-14,104),(w-27,104),(w-40,110),(w-52,106),(11,106),(0,101)])
   hip=(w//2,87)
  else:
   if view=='f':
    # Robe split sides preserved, old sole directly beneath white tabard removed.
    draw([(0,0),(w,0),(w,105),(w-11,107),(w-20,108),(w-32,104),(w-39,96),(w-48,96),(w-55,106),(w-68,108),(0,105)])
   elif k=='hero11':
    draw([(0,0),(w,0),(w,106),(w-13,107),(w-25,105),(w-36,100),(w-45,97),(w-55,97),(w-64,103),(0,100)])
   else:
    draw([(0,0),(w,0),(w,107),(w-13,110),(w-28,110),(w-42,112),(w-58,109),(12,109),(0,106)])
   # Keep staff, which projects into the lower row, with a narrow source-specific mask.
   draw([(w-26,41),(w-5,32),(w,85),(w-4,122),(w-12,123),(w-19,83),(w-22,50)])
   hip=(w//2,90)
 # Use intersection of source alpha and mask, restore original upper detail and preserve true transparency.
 alpha=im.getchannel('A')
 from PIL import ImageChops
 im.putalpha(ImageChops.multiply(alpha,m))
 return im,hip

def pick(role,view,kind,phase):
 # Different original upper poses carry real arm motion + cloth motion rather than mirrored whole frames.
 if role==0:
  if view=='s':
   return (['a3','a1','a2','a2','a3','a1','a2','a2'][phase] if kind=='Run' else 'a0')
  z=0 if view=='f' else 4
  return 'w'+str(z+[1,1,2,2,3,3,2,2][phase])
 offset=0 if role==1 else 8
 if view=='s':return 'hero'+str(offset+4+int(phase in (0,1,4,5)))
 if view=='f':return 'hero'+str(offset+int(phase in (0,1,4,5)))
 return 'hero'+str(offset+2+int(phase in (0,1,4,5)))

def frame(role,view,kind,phase):
 run=kind=='Run'
 face=view
 width=144 if face=='s' else 112
 height=128
 im=Image.new('RGBA',(width,height));cx=width//2
 body_bob=([0,2,1,-2,0,2,1,-2] if run else [0,1,0,-1,0,1,0,-1])[phase]
 # Base hip at original height. Mage robe covers the upper shin.
 hip_y=[78,80,81][role] if face=='s' else [83,84,85][role]
 if face!='s' and role==2:hip_y=85
 hip_y+=body_bob
 if run:hip_y-=1
 k=pick(role,face,kind,phase)
 torso,old_hip=body_mask(k,role,face,kind)
 hip_y=max(hip_y,old_hip[1]-torso.getbbox()[1])
 # chest/hip anchored central in all eight frames. True leg phase shift walks alternating left/right.
 legs=[]
 for side in [1,-1]:
  idx=(phase+(0 if side==1 else 4))%8
  g=(SIDE_RUN if run else SIDE_WALK)[idx] if face=='s' else (FRONT_RUN if run else FRONT_WALK)[idx]
  if face=='s':
   a=(cx+side*5,hip_y+1)
   knee=(a[0]+g[0],a[1]+g[1]);ank=(a[0]+g[2],min(119,a[1]+g[3]))
  else:
   a=(cx+side*9,hip_y)
   knee=(a[0]+side*g[0],a[1]+g[1]-4)
   ank=(a[0]+side*g[2],min(119,a[1]+g[3]-4))
  legs.append((side,a,knee,ank,idx))
 if face=='s':
  # Far arm/leg stays behind, near leg stays in front. No silhouette swapping at crossing.
  legs.sort(key=lambda v:v[0])
 else:
  # Foot closest to viewer (lowest y) overlays rear limb at front; rear view reverses depth.
  legs.sort(key=lambda v:v[3][1] if face=='f' else -v[3][1])
 for side,a,knee,ank,idx in legs:
  leg(im,a,knee,ank,PAL[role],side<0,face,idx,role)
 # body stays nearly stable; upper lean and cloth/weapon poses come from approved art. A slightly shorter
 # return of the hand/arm is original from source frames, while lower path is independently authored.
 target_x=cx+(2 if face=='s' and run else 0)
 x=target_x-old_hip[0];y=hip_y-old_hip[1]
 im.alpha_composite(torso,(int(x),int(y)))
 # Existing head art can touch the top edge; stabilise crop target for whole loop.
 return im,k

manifest={}
for role in range(3):
 for face in ('s','f','b'):
  for kind in ('Run','Walk'):
   for phase in range(8):
    im,source=frame(role,face,kind,phase)
    if not im.getbbox():raise RuntimeError('empty')
    k=f'hero{kind}{role}_{face}{phase}'
    im.save(OUT/(k+'.png'),optimize=True)
    manifest[k]={'source_upper':source+'.png','source_boot':BOOT_SOURCE[(role,face)][0]+'.png','source_thigh':THIGH_SOURCE[role][0]+'.png' if face=='s' else 'authored polygons','original_authored_lower_pose':phase,'role':role,'direction':face,'kind':kind,'size':list(im.size),'sha256':hashlib.sha256((OUT/(k+'.png')).read_bytes()).hexdigest(),'license':'Derived exclusively from existing Canardi project-owned approved sprites; new limb drawings and phase paths by project, no external source.'}
Path('provenance.json').write_text(json.dumps(manifest,indent=2))
