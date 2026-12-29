"""Canardi V20 C: authored original 1x native pixel root dungeon. No third-party art."""
from PIL import Image, ImageDraw
from pathlib import Path
import random,math,hashlib,json
A=Path(__file__).resolve().parents[1]/"art"
NAMES=[]
def save(im,name):
 p=A/(name+".png");im.save(p);NAMES.append(p)
def tone(c,n):return tuple(max(0,min(255,c[i]+n)) for i in range(3))
def block(d,x,y,w,h,c,lit=12):
 d.rectangle((x,y,x+w-1,y+h-1),fill=c)
 d.line((x,y,x+w-1,y),fill=tone(c,lit))
 d.line((x,y,x,y+h-2),fill=tone(c,lit//2))
 d.line((x,y+h-1,x+w-1,y+h-1),fill=tone(c,-17))
 d.line((x+w-1,y+1,x+w-1,y+h-1),fill=tone(c,-10))
def stonecourses(d,box,base,r,row=11,low=19,high=36):
 l,t,rr,b=box
 d.rectangle(box,fill=tone(base,-25))
 for y in range(t,b,row):
  x=l
  while x<rr:
   n=r.randint(low,high);n=min(n,rr-x+1)
   if n>2:block(d,x,y,n-1,min(row-1,b-y+1),tone(base,r.choice([-11,-6,-3,0,3,7,11])))
   x+=n
def roots(d,x,y,side,r,scale=1):
 # Root strands flatten into the ground, no collision suggested.
 for k in range(4):
  pts=[(x,y),(x+side*(9+5*k)*scale,y+4*scale),(x+side*(17+8*k)*scale,y+(10+7*k)*scale),(x+side*(35+9*k)*scale,y+(15+5*k)*scale)]
  d.line(pts,fill=(29,30,28),width=5 if k==0 else 3)
  d.line([(xx,yy-1) for xx,yy in pts],fill=(66,56,41),width=2 if k==0 else 1)
  if k<3:
   xx,yy=pts[-2]
   branch=[(xx,yy),(xx+side*5,yy+5),(xx+side*3,yy+11),(xx+side*13,yy+14)]
   d.line(branch,fill=(29,33,28),width=2)
   d.line([(qx,qy-1) for qx,qy in branch],fill=(75,62,44))
   for j in range(2):
    qx,qy=pts[j+1]
    d.line((qx,qy,qx-side*3,qy+6,qx+side*5,qy+10),fill=(41,48,34))
 for i in range(10):
  xx=x+r.randint(-12,12);yy=y+r.randint(-8,12)
  d.rectangle((xx,yy,xx+2,yy+1),fill=r.choice([(62,72,44),(73,84,47),(88,93,50)]))
def arch(d,x,y,w,h,base,accent):
 # Deep wall-recess: closed architecture lies wholly outside the playable rectangle.
 l=x-w//2;r=x+w//2;mid=y+h//4;bottom=y+h
 pts=[(l,bottom),(l,mid),(l+7,y+7),(x-10,y),(x+10,y),(r-7,y+7),(r,mid),(r,bottom)]
 d.polygon(pts,fill=(18,21,25),outline=tone(base,25))
 d.polygon([(l+5,bottom-4),(l+5,mid+1),(l+10,y+12),(x-8,y+6),(x+8,y+6),(r-10,y+12),(r-5,mid+1),(r-5,bottom-4)],fill=(21,24,24))
 for sx in [-1,1]:
  a=x+sx*(w//2)
  for yy in range(mid,bottom,9):
   block(d,a-3,yy,6,min(8,bottom-yy+1),tone(base,7 if sx==-1 else -4))
 for i in range(4):
  sx=-1 if i<2 else 1
  xx=x+sx*(10+10*(i%2));yy=y+(i%2)*6
  d.line((xx-4,yy+1,xx+4,yy+5),fill=tone(base,18),width=2)
 d.line((l,bottom,r,bottom),fill=tone(base,24),width=2)
 d.line((l+7,bottom-4,r-7,bottom-4),fill=accent)
def floor_tile(d,x,y,w,h,c,r):
 # Irregular worn-corner polygon, chisel bevel, micro stone strata in solid clusters.
 h=max(6,h-1);w=max(7,w-1)
 tl=r.choice([1,2,3]);tr=r.choice([1,2]);br=r.choice([1,2,3]);bl=r.choice([1,2])
 pts=[(x+tl,y),(x+w-tr,y),(x+w,y+tr),(x+w,y+h-br),(x+w-br,y+h),(x+bl,y+h),(x,y+h-bl),(x,y+tl)]
 d.polygon(pts,fill=c)
 d.line((x+tl,y,x+w-tr,y),fill=tone(c,16))
 d.line((x,y+tl,x,y+h-bl),fill=tone(c,8))
 d.line((x+bl,y+h,x+w-br,y+h,x+w,y+h-br),fill=tone(c,-23))
 d.line((x+w,y+tr,x+w,y+h-br),fill=tone(c,-13))
 if w>=10 and h>=8:
  # Flat contiguous patches, not point-noise. Directional stone stratum.
  xx=x+r.randint(3,w-5);yy=y+r.randint(3,h-3)
  n=min(r.randrange(3,8),x+w-xx-1)
  d.polygon([(xx,yy),(xx+n,yy),(xx+n-1,yy+1),(xx+1,yy+2),(xx,yy+1)],fill=tone(c,r.choice([-12,-8,4,7])))
  if w>15 and r.random()<.45:
   xx=x+r.randint(4,w-4)
   d.line([(xx,y+1),(xx+1,y+3),(xx-2,y+5),(xx-1,y+7)],fill=tone(c,-21))
   d.line([(xx+1,y+1),(xx+2,y+3)],fill=tone(c,12))
  if r.random()<.38:
   xx=x+r.randint(3,w-6);yy=y+h-3
   d.rectangle((xx,yy,xx+3,yy+1),fill=tone(c,-8))
def hall(stage):
 r=random.Random(20201229+stage*736)
 base=[(63,69,63),(47,64,63),(61,60,69)][stage];wall=(70,77,76)
 im=Image.new("RGB",(640,352),(14,17,23));d=ImageDraw.Draw(im)
 # Rim silhouettes and side architecture, taller than previous flat strip.
 d.polygon([(17,7),(622,7),(630,24),(630,329),(611,345),(29,345),(11,329),(11,24)],fill=(27,32,35))
 d.rectangle((32,10,607,335),fill=(38,43,43))
 # walkable floor exact limits x79..561, y70..282 plus perimeter border strip
 d.rectangle((72,63,568,291),fill=tone(base,-21))
 for y in range(65,290,10 if stage==0 else 12):
  x=73
  while x<567:
   w=min(r.choice([13,17,22,27,32]),568-x)
   if w>4:floor_tile(d,x,y,w,11 if stage else 9,tone(base,r.choice([-9,-6,-2,0,3,6,9])),r)
   x+=w
 # Raised building fabric is outside collision; side walls have explicit inner face cut line
 stonecourses(d,(17,12,622,62),wall,r,10,20,37)
 d.rectangle((17,55,622,67),fill=(36,42,42))
 d.line((17,54,622,54),fill=(102,106,95),width=2)
 d.line((18,67,622,67),fill=(15,19,24),width=2)
 for side in [-1,1]:
  lo,hi=(19,70) if side==-1 else (569,620)
  stonecourses(d,(lo,67,hi,287),tone(wall,-8 if side==-1 else -18),r,14,18,25)
  inn=hi if side==-1 else lo
  d.line((inn,67,inn,287),fill=(94,99,86) if side==-1 else (61,69,65),width=3)
  d.line((inn+side*-3,68,inn+side*-3,285),fill=(26,30,29),width=2)
  for j,yy in enumerate((97,183,247)):
   # Repeating architectural bays with masonry sides, custom content.
   x=45 if side==-1 else 594
   arch(d,x,yy-21,28,38,tone(wall,-8),(69,59,41))
   if stage==0:
    # recessed barrel and crate, not part of navigable geometry
    d.rectangle((x-8,yy,x+7,yy+11),fill=(68,49,35),outline=(23,25,24))
    for dx in [-6,0,6]:d.line((x+dx,yy+1,x+dx,yy+10),fill=(101,76,45))
    d.line((x-8,yy+3,x+7,yy+3),fill=(50,53,50),width=2)
    d.line((x-8,yy+8,x+7,yy+8),fill=(50,53,50),width=2)
   elif stage==1:
    roots(d,x,yy,1 if side==-1 else -1,r)
   else:
    d.rectangle((x-5,yy-3,x+5,yy+11),fill=(50,57,64),outline=(104,91,71))
    d.line((x,yy-2,x,yy+8),fill=(151,116,64),width=2)
 # Lower wall front face frames entrance, no cover on bottom walkable zone
 stonecourses(d,(18,291,622,337),tone(wall,-19),r,12,23,39)
 d.line((19,292,621,292),fill=(102,101,90),width=2)
 d.line((20,332,621,332),fill=(17,20,23),width=2)
 # top wall bays flanking actual center gates
 for x in [119,209,431,521]:
  arch(d,x,14,49,43,tone(wall,-3),(86,80,59))
  if stage==0:
   for yy in (35,45):
    d.line((x-13,yy,x+13,yy),fill=(88,73,49),width=2)
    for xx in (x-10,x-2,x+7):d.rectangle((xx,yy-4,xx+3,yy-1),fill=(103,78,45))
  elif stage==1:
   roots(d,x,48,1 if x<320 else -1,r)
  else:
   d.polygon([(x,25),(x+9,34),(x,43),(x-9,34)],fill=(82,74,52),outline=(154,115,54))
 # Stage-specific material and space construction.
 if stage==0:
  # processional longitudinal paving, flanking storeroom work areas in darker olive slate
  for y in range(70,285,17):
   for x in [265,293,321,349]:
    floor_tile(d,x,y,26,15,tone((78,77,65),r.choice([-8,-4,0,3,7,11])),r)
  for x in [258,376]:
   d.line((x,70,x,283),fill=(98,91,64),width=2)
   d.line((x+2,70,x+2,283),fill=(36,41,41))
  for x in [147,491]:
   for y in [115,223]:
    # low flat footprints of old shelving on ground, NOT props
    d.rectangle((x-51,y-19,x+51,y+19),outline=(95,89,65),width=2)
    d.rectangle((x-47,y-15,x+47,y+15),outline=(31,37,36))
    for xx in range(x-40,x+40,13):d.line((xx,y-14,xx,y+14),fill=(73,78,65))
 elif stage==1:
  # flooded root-gallery: bends, branch crossing and inset tiled water-looking channels.
  for side in [-1,1]:
   pts=[(320+side*187,70),(320+side*162,123),(320+side*185,176),(320+side*148,224),(320+side*186,284)]
   d.line(pts,fill=(33,46,45),width=44)
   d.line([(x+side*17,y) for x,y in pts],fill=(82,90,70),width=2)
   d.line(pts,fill=(36,57,57),width=31)
   for i in range(31):
    y=r.randrange(76,279);x=320+side*(169+r.randint(-12,12))
    d.line((x-3,y,x+6,y),fill=r.choice([(57,77,71),(41,62,63),(71,85,76)]))
   for y in [123,226]:
    x=320+side*167
    for j in range(6):block(d,x-27+j*9,y-9,8,17,(78,79,61),10)
   for y in [89,150,228]:
    roots(d,79 if side==-1 else 561,y,-side,r)
  for y in range(75,281,15):
   for x in [276,306,336]:
    floor_tile(d,x,y,28,13,tone((69,81,73),r.randint(-8,8)),r)
  # floor tesserae at transverse bridge
  for x in range(225,415,14):
   block(d,x,174,12,10,(81,84,69))
 else:
  # Ancient keeper's sanctuary. Flat concentric inlaid tesserae rather than a raised octagon.
  d.ellipse((195,86,445,268),fill=(39,46,49),outline=(82,87,77),width=4)
  d.ellipse((207,96,433,257),fill=(69,70,64),outline=(116,97,58),width=3)
  d.ellipse((220,109,420,244),fill=(51,59,59),outline=(33,38,41),width=4)
  for ang in range(0,360,15):
   a=math.radians(ang); b=math.radians(ang+9)
   poly=[(320+int(105*math.cos(a)),176+int(72*math.sin(a))),(320+int(105*math.cos(b)),176+int(72*math.sin(b))),(320+int(89*math.cos(b)),176+int(58*math.sin(b))),(320+int(89*math.cos(a)),176+int(58*math.sin(a)))]
   d.polygon(poly,fill=(108,95,63) if ang%30==0 else (88,85,67))
  # The inlay is weathered over individual cut stones; break up wide flat surfaces.
  for yy in range(103,253,9):
   for xx in range(210,431,13):
    dx=(xx-320)/102;dy=(yy-176)/70
    if dx*dx+dy*dy<.87:
     col=im.getpixel((xx,yy))
     if r.random()<.7:
      d.line((xx,yy,min(xx+9,430),yy),fill=tone(col,-12))
      d.line((xx,yy+1,min(xx+6,430),yy+1),fill=tone(col,7))
     if r.random()<.23:d.line((xx,yy,xx,yy+6),fill=tone(col,-15))
  d.polygon([(320,117),(364,158),(351,205),(320,229),(289,205),(276,158)],outline=(114,94,51),width=3)
  d.line((320,120,320,226),fill=(121,101,56),width=2)
  d.line((278,158,362,158),fill=(121,101,56),width=2)
  d.line((289,204,320,174,351,204),fill=(127,101,54),width=2)
  for k in range(29):
   ang=r.random()*math.tau
   xx=320+int(103*math.cos(ang))
   yy=176+int(70*math.sin(ang))
   c=im.getpixel((xx,yy))
   d.polygon([(xx-2,yy),(xx,yy-2),(xx+4,yy),(xx+2,yy+2)],fill=tone(c,-17))
   if k%3==0:
    ss=1 if xx>320 else -1
    d.line([(xx,yy),(xx+ss*4,yy+4),(xx+ss*3,yy+8)],fill=(35,42,45))
  for x in [119,521]:
   for y in [110,239]:
    d.ellipse((x-23,y-13,x+23,y+13),fill=(43,49,48),outline=(83,85,68))
    d.line((x-14,y,x+14,y),fill=(98,81,48))
    d.line((x,y-8,x,y+8),fill=(98,81,48))
 # Ground moss in organically localized bands at side seam; warm stone stays readable.
 for side in [-1,1]:
  for k in range(50):
   x=79+r.randrange(0,27) if side==-1 else 561-r.randrange(0,27)
   y=r.randrange(77,282)
   d.rectangle((x,y,x+r.randrange(2,7),y+r.randrange(1,3)),fill=r.choice([(57,68,43),(69,77,46),(48,60,43)]))
 # Actual gate thresholds, on the original center axes.
 for y in [66,288]:
  d.rectangle((274,y-10,366,y+10),fill=(37,42,43))
  for j in range(8):
   block(d,277+j*11,y-7,10,14,(81,82,73),13)
  d.line((275,y-9,365,y-9),fill=(119,108,82),width=2)
 # Baked quantized, warm local lamp pools; dark core remains gray/green.
 pix=im.load()
 for y in range(68,289):
  for x in range(73,568):
   dist=min(x-73,567-x,y-68,288-y)
   if dist<8:
    n=(8-dist)*2;cr,cg,cb=pix[x,y]
    pix[x,y]=(max(0,cr-n),max(0,cg-n),max(0,cb-n))
 for lx in [94,546]:
  for ly in [73,279]:
   for y in range(max(0,ly-49),min(352,ly+50)):
    for x in range(max(0,lx-65),min(640,lx+66)):
     q=((x-lx)/65)**2+((y-ly)/49)**2
     if q>=1:continue
     steps=int((1-q)**2*10)
     if not steps:continue
     cr,cg,cb=pix[x,y]
     pix[x,y]=(min(255,cr+steps*9),min(255,cg+steps*4),min(255,cb+steps))
 save(im,f"vaultHall1_{stage}")
def pillar():
 im=Image.new("RGBA",(46,70));d=ImageDraw.Draw(im)
 # exactly same native dimensions and original 140 world height.
 d.ellipse((1,58,44,69),fill=(12,18,21,154))
 d.polygon([(3,55),(30,50),(43,56),(43,64),(17,68),(3,62)],fill=(34,40,40))
 d.polygon([(3,55),(28,50),(43,56),(17,62)],fill=(102,105,82),outline=(24,30,32))
 d.polygon([(17,62),(43,56),(43,64),(17,68)],fill=(51,58,52))
 d.polygon([(10,16),(31,9),(37,16),(37,57),(28,62),(10,55)],fill=(35,44,45))
 d.polygon([(10,16),(28,21),(28,60),(10,55)],fill=(82,88,76))
 d.polygon([(28,21),(37,16),(37,57),(28,60)],fill=(55,64,59))
 for y in [27,40,52]:
  d.line((11,y,27,y+5),fill=(47,53,48))
  d.line((11,y-1,27,y+4),fill=(119,119,90))
  d.line((28,y+5,37,y),fill=(35,44,44))
 d.polygon([(3,12),(26,4),(43,11),(17,20)],fill=(121,125,104),outline=(32,39,41))
 d.polygon([(3,12),(17,20),(17,28),(3,20)],fill=(78,89,77))
 d.polygon([(17,20),(43,11),(43,19),(17,28)],fill=(50,60,58))
 d.line((4,12,26,5,42,11),fill=(164,155,120))
 d.line((11,30,11,52),fill=(131,120,87))
 for xx,yy in [(13,31),(18,43),(13,49),(31,39),(32,51)]:
  d.polygon([(xx,yy),(xx+4,yy+1),(xx+3,yy+3),(xx,yy+2)],fill=(65,75,66) if xx<28 else (45,57,53))
  d.line((xx,yy,xx+3,yy+1),fill=(118,120,95) if xx<28 else (83,93,75))
 d.line((6,57,13,60,20,62),fill=(104,111,66),width=2)
 d.line((18,65,27,63,33,61),fill=(79,94,57),width=2)
 d.rectangle((10,59,14,60),fill=(125,125,72))
 d.line([(26,28),(22,36),(27,45),(22,51)],fill=(64,73,48),width=3)
 d.line([(26,28),(22,36),(27,45),(22,51)],fill=(99,106,57))
 save(im,"vaultPillar1")
def gate(opened):
 im=Image.new("RGBA",(80,62));d=ImageDraw.Draw(im)
 d.ellipse((1,50,78,61),fill=(8,12,17,140))
 pts=[(4,56),(4,20),(12,8),(24,2),(56,2),(68,8),(76,20),(76,56)]
 d.polygon(pts,fill=(43,51,50),outline=(17,23,26))
 d.polygon([(15,54),(15,24),(24,13),(34,9),(46,9),(56,13),(65,24),(65,54)],fill=(13,19,23))
 for x in (5,65):
  for y in range(22,55,8):block(d,x,y,10,7,(92,96,81),15)
 for x,y in [(8,17),(15,9),(25,5),(37,3),(49,5),(59,9),(66,17)]:
  block(d,x,y,9,6,(100,103,87),17)
 if opened:
  for k in range(6):
   d.line((19+k*2,51-k*5,61-k*2,51-k*5),fill=(88-k*5,94-k*5,79-k*5),width=1)
 else:
  for x in range(22,61,8):
   d.rectangle((x,22,x+3,54),fill=(66,73,66));d.line((x,22,x,54),fill=(123,118,89))
  for y in [28,45]:d.rectangle((20,y,61,y+3),fill=(88,84,64))
  d.rectangle((35,34,45,42),fill=(130,93,46),outline=(43,40,33))
  d.rectangle((39,36,41,39),fill=(28,30,29))
 d.line((6,53,14,53),fill=(158,142,99))
 save(im,"vaultGate1_"+str(int(opened)))
def torch(i):
 im=Image.new("RGBA",(16,35));d=ImageDraw.Draw(im)
 d.ellipse((2,28,14,34),fill=(12,14,18,170))
 d.line((8,18,8,31),fill=(45,37,32),width=3)
 d.line((7,20,7,30),fill=(103,84,50))
 d.polygon([(4,19),(12,19),(10,24),(6,24)],fill=(110,65,35),outline=(33,33,28))
 tip=[7,9,8][i]
 d.polygon([(4,18),(3,10),(6,5),(tip,1),(10,10),(13,13),(11,19),(7,21)],fill=(171,65,29))
 d.polygon([(6,18),(5,12),(tip,5),(10,13),(11,17),(9,20)],fill=(234,135,48))
 d.polygon([(7,17),(8,10),(10,15),(9,19)],fill=(255,221,133))
 save(im,"vaultTorch1_"+str(i))
for st in range(3):hall(st);torch(st)
pillar();gate(False);gate(True)
(Path(__file__).parent/"vault_c_provenance.json").write_text(json.dumps([{"file":p.name,"size":Image.open(p).size,"sha256":hashlib.sha256(p.read_bytes()).hexdigest(),"original":"vault_c_art.py; no third-party asset"} for p in NAMES],indent=2))
