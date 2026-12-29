"""Original hand-pixel artwork, no external graphics. 56×41 native, 2x at runtime."""
from PIL import Image, ImageDraw
from pathlib import Path
import hashlib, math, random, json
A=Path(__file__).resolve().parents[2]/"art"
O=(17,21,23,255)
B=(52,42,34,255)
M=(103,72,45,255)
W=(147,104,62,255)
L=(188,140,83,255)
H=(226,178,109,255)
G=(61,90,44,255)
GL=(101,137,63,255)
GH=(170,183,83,255)
AM=(250,163,64,255)
AL=(255,224,110,255)
T=(0,0,0,0)
created=[]
def put(im,name):
 p=A/(name+".png"); im.save(p,optimize=True);created.append(p)
def p(d,pts,fill,outline=O):d.polygon(pts,fill=fill,outline=outline)
def ln(d,pts,fill,width=1):d.line(pts,fill=fill,width=width)
def arm(d,x,y,dx,dy,front,raised=False,fan=False):
 # Jointed tree limbs are built at native pixels, never rotated painted photographs.
 k=1 if dx>=0 else -1
 elbow=(x+dx,y+dy//2)
 hand=(x+dx+k*2,y+dy)
 if raised:elbow=(x+dx-2*k,y-7);hand=(x+dx+k*2,y-13)
 if fan:elbow=(x+dx-2*k,y+1);hand=(x+dx+k*2,y-2)
 pts=[(x-3,y-3),(x+3,y-4),(elbow[0]+3,elbow[1]-3),(hand[0]+3,hand[1]-1),(hand[0]+2,hand[1]+4),(hand[0]-3,hand[1]+4),(elbow[0]-4,elbow[1]+2),(x-4,y+4)]
 p(d,pts,W if front else B)
 ln(d,[(x-1,y-3),(elbow[0]-2,elbow[1]-2),(hand[0]-1,hand[1])],L if front else W,2)
 ln(d,[(x+3,y+1),(elbow[0]+1,elbow[1]+2),(hand[0]+2,hand[1]+3)],M if front else O,2)
 # Two bark claw forks, not mechanical fingers.
 for j in [-1,1]:
  q=(hand[0]+j*2,hand[1]+3 if not raised else hand[1]-1)
  tip=(q[0]+k*j, q[1]+4 if not raised else q[1]-4)
  ln(d,[q,tip],O,3);ln(d,[q,tip],W,1)
 d.point((hand[0]-2,hand[1]+1),fill=H)
 if front and not raised:
  # Broad bark shoulder and jagged moss cover.
  p(d,[(x-3,y-4),(x+1,y-5),(x+4,y-3),(x+5,y),(x+2,y-1),(x-1,y+1),(x-4,y)],G)
  ln(d,[(x-3,y-3),(x+1,y-4),(x+3,y-3)],GH)
def antler(d,base,pts,bright=True):
 seq=[base]+pts
 ln(d,seq,O,4);ln(d,seq,M,2)
 if bright:ln(d,[(x,y-1) for x,y in seq],H)
def foot(d,x,y,dx,bright=True):
 p(d,[(x-4,y-8),(x+3,y-8),(x+4+dx,y-3),(x+6+dx,y),(x+1+dx,y),(x-2+dx,y-2),(x-8+dx,y),(x-8+dx,y-3),(x-4+dx,y-5)],M if bright else B)
 ln(d,[(x-3,y-6),(x-2+dx,y-3),(x-7+dx,y-2)],L if bright else W)
 ln(d,[(x+2,y-5),(x+4+dx,y-1)],W)
 d.point((x+1,y-6),fill=H if bright else M)
def torso(d,cx,top,back=False,side=False,fan=False):
 # Woody fluted chest and bark collar with dark edge/light upper left.
 p(d,[(cx-8,top),(cx+8,top-1),(cx+12,top+6),(cx+9,top+18),(cx+5,top+23),(cx-5,top+23),(cx-10,top+18),(cx-13,top+6)],M)
 p(d,[(cx-8,top),(cx-4,top+3),(cx-6,top+13),(cx-3,top+21),(cx-8,top+19),(cx-12,top+7)],W)
 p(d,[(cx+3,top+1),(cx+9,top),(cx+11,top+6),(cx+6,top+18),(cx+4,top+22),(cx+2,top+15)],B)
 ln(d,[(cx-8,top+1),(cx-10,top+7),(cx-7,top+11)],H)
 ln(d,[(cx-4,top+3),(cx-3,top+9),(cx-5,top+15),(cx-2,top+20)],L)
 ln(d,[(cx+7,top+2),(cx+7,top+8),(cx+4,top+12),(cx+5,top+19)],W)
 p(d,[(cx-9,top+2),(cx-6,top),(cx-3,top+3),(cx-5,top+8),(cx-10,top+7)],G)
 ln(d,[(cx-8,top+2),(cx-5,top+1),(cx-4,top+3)],GH)
 p(d,[(cx+4,top+18),(cx+8,top+15),(cx+6,top+21),(cx+1,top+21)],G)
 if back:
  # Well-defined rear spine, sap scar and bark ridges.
  ln(d,[(cx-1,top+1),(cx+1,top+7),(cx,top+14),(cx+2,top+20)],O,3)
  ln(d,[(cx-2,top+2),(cx,top+7),(cx-1,top+14),(cx+1,top+19)],W,2)
  for yy in [top+5,top+10,top+16]:d.rectangle((cx-4,yy,cx-2,yy+1),fill=L)
 else:
  sx=cx+2 if side else cx
  p(d,[(sx-4,top+6),(sx,top+3),(sx+5,top+7),(sx+5,top+14),(sx,top+18),(sx-4,top+15),(sx-6,top+11)],O)
  p(d,[(sx-3,top+8),(sx,top+6),(sx+3,top+9),(sx+3,top+13),(sx,top+16),(sx-3,top+13)],AM if fan else (184,116,54,255),outline=None)
  ln(d,[(sx-1,top+8),(sx-2,top+11),(sx,top+14)],AL if fan else H)
  d.point((sx+1,top+10),fill=AL if fan else AM)
def head(d,cx,y,back=False,side=False,fan=False):
 # Split crown, moss and carved bark mask. Front face has two ember eyes.
 antler(d,(cx-5,y+1),[(cx-8,y-4),(cx-15,y-6),(cx-17,y-8)])
 antler(d,(cx-10,y-5),[(cx-12,y-7),(cx-10,y-9)],False)
 antler(d,(cx+4,y+1),[(cx+8,y-4),(cx+15,y-6),(cx+17,y-8)])
 antler(d,(cx+12,y-6),[(cx+9,y-7),(cx+11,y-9)],False)
 p(d,[(cx-8,y-4),(cx-3,y-3),(cx,y-6),(cx+4,y-3),(cx+8,y-4),(cx+9,y+4),(cx+6,y+10),(cx,y+12),(cx-6,y+9),(cx-9,y+3)],W)
 p(d,[(cx-7,y-2),(cx-3,y-4),(cx,y-3),(cx+1,y+8),(cx-4,y+10),(cx-8,y+4)],L)
 p(d,[(cx+2,y-3),(cx+7,y-3),(cx+8,y+4),(cx+5,y+9),(cx+1,y+8)],M)
 ln(d,[(cx-6,y-1),(cx-5,y+3),(cx-6,y+6)],H)
 # Moss crown on top, high silhouette contrast.
 p(d,[(cx-8,y-5),(cx-5,y-7),(cx-2,y-6),(cx+1,y-8),(cx+6,y-6),(cx+7,y-3),(cx+3,y-1),(cx,y-3),(cx-6,y-2)],G)
 ln(d,[(cx-6,y-5),(cx-3,y-5),(cx,y-6),(cx+3,y-5),(cx+5,y-4)],GH)
 if back:
  ln(d,[(cx-2,y),(cx-1,y+5),(cx+1,y+9)],B,2)
  ln(d,[(cx-5,y+1),(cx-5,y+5)],W)
  return
 # Deep bark cut, dark angular eye line and light amber, not red aura.
 if side:
  p(d,[(cx+3,y+1),(cx+9,y+2),(cx+10,y+5),(cx+5,y+6),(cx+3,y+4)],O)
  d.rectangle((cx+5,y+2,cx+8,y+3),fill=AL if fan else AM)
  p(d,[(cx+4,y+7),(cx+9,y+6),(cx+10,y+9),(cx+6,y+11)],M)
  ln(d,[(cx+7,y+8),(cx+10,y+8)],H)
 else:
  p(d,[(cx-7,y+1),(cx-1,y+2),(cx-2,y+5),(cx-6,y+4)],O)
  p(d,[(cx+1,y+2),(cx+7,y+1),(cx+6,y+4),(cx+2,y+5)],O)
  ln(d,[(cx-6,y+2),(cx-3,y+2)],AL if fan else AM)
  ln(d,[(cx+3,y+2),(cx+6,y+2)],AL if fan else AM)
  ln(d,[(cx,y+5),(cx-2,y+8),(cx-1,y+10)],O,2)
  ln(d,[(cx+1,y+6),(cx+2,y+8)],L)
def keeper(direction,phase):
 im=Image.new("RGBA",(56,41),T);d=ImageDraw.Draw(im)
 # Phase i, two locomotion poses and two distinct readable windups. All anchor y40.
 side=direction in [1,3]
 back=direction==2
 raised=phase=="slam"
 fan=phase=="fan"
 cycle=0 if phase=="idle" or phase in ["slam","fan"] else (1 if phase=="walk1" else -1)
 cx=28 if not side else 27
 # This head/torso depth keeps the feet below the mass.
 body_y=14+int(raised)*1
 head_y=11+int(raised)*1
 if side:head_y+=1
 foot(d,cx-7,40-int(cycle>0)*2,cycle*3,True);foot(d,cx+7,40-int(cycle<0)*2,-cycle*3,not back)
 if side:
  foot(d,cx-10,36,-cycle,False)
  foot(d,cx+9,40,cycle*2,True)
  arm(d,cx+5,20,12,8,False,raised,fan)
  torso(d,cx,body_y,back,True,fan)
  head(d,cx+3,head_y,False,True,fan)
  arm(d,cx-7,20,-11,8,True,raised,fan)
 else:
  if back:
   arm(d,cx-9,19,-11,9,False,raised,fan)
   arm(d,cx+9,19,11,9,True,raised,fan)
   torso(d,cx,body_y,True,False,fan)
   head(d,cx,head_y,True,False,fan)
  else:
   torso(d,cx,body_y,False,False,fan)
   arm(d,cx-9,20,-11,8,True,raised,fan)
   arm(d,cx+9,20,11,8,True,raised,fan)
   head(d,cx,head_y,False,False,fan)
 if fan:
  # Lit thorn tips surround the actual projected fan origin.
  for x,y in [(8,14),(47,14),(14,9),(42,9)]:
   d.polygon([(x-1,y+1),(x,y-2),(x+1,y+1)],fill=AM)
   d.point((x,y),fill=AL)
 if direction==3:im=im.transpose(Image.Transpose.FLIP_LEFT_RIGHT)
 return im
for direction in range(4):
 for phase in ("idle","walk1","walk2","slam","fan"):
  put(keeper(direction,phase),f"rootKeeper{direction}_{phase}")
# Needles: actual projectile heading, no resampled rotation of imported art.
for h in range(16):
 im=Image.new("RGBA",(18,18),T);d=ImageDraw.Draw(im)
 a=h*math.tau/16;vx,vy=math.cos(a),math.sin(a);nx,ny=-vy,vx
 def v(t,s=0):return(round(9+vx*t+nx*s),round(9+vy*t+ny*s))
 p(d,[v(7),v(-4,3),v(-7),v(-4,-3)],B)
 p(d,[v(5),v(-3,2),v(-5),v(-3,-2)],AM,outline=None)
 ln(d,[v(-5),v(4)],AL)
 put(im,f"rootNeedle{h}")
# Root area's ground warning aligns exactly with radial collision; broken rings and dark wedges.
for rage in range(2):
 r=83 if rage else 68
 im=Image.new("RGBA",(r,r),T);d=ImageDraw.Draw(im)
 # Warning diameter 2r world -> r native. Color strong but transparent; geometry always unchanged.
 c=(r-1)/2
 d.ellipse((0,0,r-1,r-1),outline=(250,103,56,244),width=2)
 d.ellipse((3,3,r-4,r-4),outline=(123,53,44,190),width=1)
 for sect in range(12):
  ang=sect*math.tau/12; tip=(round(c+math.cos(ang)*(c-1)),round(c+math.sin(ang)*(c-1)))
  q=(round(c+math.cos(ang)*(c-9)),round(c+math.sin(ang)*(c-9)))
  d.line((q,tip),fill=(241,161,64,245),width=2)
 # Inside fills are subtle clustered roots, not different implied damage extents.
 for sect in range(5):
  a=sect*math.tau/5
  coords=[(round(c+math.cos(a+v)*z),round(c+math.sin(a+v)*z)) for v,z in [(0,2),(.08,c*.27),(-.11,c*.43),(.03,c*.69)]]
  d.line(coords,fill=(108,48,36,170),width=3)
  d.line(coords,fill=(183,78,44,195),width=1)
 put(im,f"rootWarning{rage}")
# Root eruption on release: clustered bark spikes from real marked area, no damage by artwork.
for rage in range(2):
 r=83 if rage else 68
 im=Image.new("RGBA",(r,r),T);d=ImageDraw.Draw(im)
 c=(r-1)/2
 d.ellipse((2,2,r-3,r-3),outline=(190,90,48,135),width=2)
 for idx in range(11):
  a=idx*math.tau/11
  x=round(c+math.cos(a)*(c*.69));y=round(c+math.sin(a)*(c*.69))
  tall=8 if idx%2 else 11
  d.polygon([(x-4,y),(x-1,y-tall),(x+2,y-4),(x+5,y)],fill=(29,26,25,245),outline=(20,18,19,255))
  d.polygon([(x-3,y-1),(x-1,y-tall+2),(x+1,y-4),(x+3,y-1)],fill=(137,81,41,255))
  d.line([(x-3,y),(x-1,y-tall+2)],fill=(224,153,69,255),width=1)
  d.line([(x-5,y+2),(x,y+4),(x+6,y+1)],fill=(143,68,37,200),width=1)
 put(im,f"rootBurst{rage}")
# Ground material enhancement uses original V20-C assets, not new floor geometry.
for stage in range(3):
 path=A/f"vaultHall1_{stage}.png"
 im=Image.open(Path(__file__).parent/"baseline_art"/path.name).convert("RGB")
 pix=im.load(); r=random.Random(987123+stage)
 # Existing depth cues: explicit quantized AO along side-wall foot and pillar footprint.
 pillars=[[(150,140),(490,208)],[(176,144),(459,120),(196,232),(475,201)],[(161,163),(479,189)]][stage]
 for y in range(68,289):
  for x in range(73,568):
   # Relatively open center, dark niches and pillar contact; no collision change.
   edge=min(x-73,567-x, y-68,288-y)
   shadow=int(max(0,(19-edge)*0.92))
   for px,py in pillars:
    dist=((x-px)/34)**2+((y-py-4)/15)**2
    if dist<1:shadow+=int((1-dist)*23)
   # Four lamp pools, soft in segmented pixel clusters; retain material tints.
   heat=0
   for lx in (94,546):
    for ly in (73,279):
     q=((x-lx)/87)**2+((y-ly)/65)**2
     if q<1:heat=max(heat,int((1-q)**2*7))
   # subtle central floor lifting, dark borders, discrete tones
   center=6 if 190<x<450 and 82<y<270 else 0
   rr,gg,bb=pix[x,y]
   pix[x,y]=(max(0,min(255,rr-shadow+heat*6+center)),max(0,min(255,gg-shadow+heat*3+center)),max(0,min(255,bb-shadow+center)))
 d=ImageDraw.Draw(im)
 # Plant root motifs in floor patches adjacent to existing root-channel region, no blocking prop.
 if stage==2:
  # Stone sanctuary ring receives small bevel fragments along existing outer ring.
  for n in range(40):
   ang=n*math.tau/40
   x=320+round(120*math.cos(ang));y=177+round(85*math.sin(ang))
   if x<210 or x>430:continue
   d.line((x,y,x+3,y-1),fill=(121,105,72),width=1)
   d.line((x,y+2,x+3,y+1),fill=(31,38,39),width=1)
   # Worn dark mortar and bevels within the slate disk. Keep the bright original
  # heraldic lines untouched, so floor relief is material rather than a new collider.
  for yy in range(112,240,11):
   for xx in range(225+(yy%2)*4,417,16):
    dx=(xx-320)/98;dy=(yy-176)/63
    if dx*dx+dy*dy>.78:continue
    col=im.getpixel((xx,yy))
    if col[0]-col[2]>14:continue
    for offset in range(9):
     x=xx+offset; base=im.getpixel((x,yy))
     if base[0]-base[2]>14:continue
     d.point((x,yy),fill=tuple(max(0,v-10) for v in base))
     base=im.getpixel((x,yy+1))
     if base[0]-base[2]>14:continue
     d.point((x,yy+1),fill=tuple(min(255,v+5) for v in base))
 # Short roots coming from the perimeter make this a root keeper sanctuary.
  for side in (-1,1):
   for y in (108,228):
    x=77 if side==-1 else 563
    q=[(x,y),(x-side*13,y+4),(x-side*21,y+2),(x-side*30,y+9)]
    d.line(q,fill=(31,35,32),width=4)
    d.line(q,fill=(70,61,42),width=2)
    d.line([(q[1][0],q[1][1]),(q[1][0]-side*10,q[1][1]-5)],fill=(62,64,41),width=2)
 put(im,path.stem)
provenance={"origin":"Original hand-pixel artwork via procedural pixel-level polygons; no external art imported or copied. Floors derivative of original project V20-C vaultHall1 assets.","source":"V20-C exact archive SHA256 bb62266f684b2d6281ad4ab115807e0225d2cf2f873ae6bfd9251c3c61364e2b","assets":[{"name":p.name,"dimensions":Image.open(p).size,"sha256":hashlib.sha256(p.read_bytes()).hexdigest(),"license":"Original project artwork, provided with source"} for p in created]}
(A.parent/"QA/V21_Vault/root_keeper_provenance.json").write_text(json.dumps(provenance,indent=2))
