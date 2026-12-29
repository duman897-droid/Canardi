"""Original deterministic pixel materials for V18. 1 art pixel = 2 world pixels."""
from PIL import Image, ImageDraw
import random, pathlib, math, hashlib, json
ROOT=pathlib.Path(__file__).resolve().parents[2]
ART=ROOT/'art'
PALETTES=[
 ((57,53,60),(103,94,95),(179,132,82)), # old limestone
 ((41,55,48),(77,99,81),(128,188,137)), # moss
 ((42,58,76),(88,123,143),(129,205,232)), # ice
 ((44,58,62),(79,108,108),(98,190,179)), # wet slate
 ((66,53,50),(117,89,62),(218,166,77)), # amber
 ((82,61,48),(139,104,69),(231,191,106)), # sandstone
 ((54,41,48),(102,65,66),(237,104,59)), # scorched
]
def shade(c,n):return tuple(max(0,min(255,x+n)) for x in c)
def rune(draw,x,y,r,col):
 draw.line([(x,y-r),(x+r,y),(x,y+r),(x-r,y),(x,y-r)],fill=col,width=1)
 draw.line([(x-r//2,y),(x+r//2,y)],fill=col,width=1)
 draw.line([(x,y-r//2),(x,y+r//2)],fill=col,width=1)
def hall(i,stage):
 floor,wall,accent=PALETTES[i]
 r=random.Random(8217+i*217+stage*313)
 im=Image.new('RGB',(640,352),shade(floor,-40)); d=ImageDraw.Draw(im)
 # Outer silhouette and stepped stone courses, shaded south/east faces.
 d.rectangle((23,14,616,334),fill=shade(wall,-35))
 d.rectangle((31,24,608,324),fill=shade(wall,-54))
 # separated irregular slabs at one shared logical pixel pitch
 for y in range(60,311,15):
  x=44-(r.randrange(0,12) if (y//15)%2 else 0)
  while x<596:
   w=r.choice([15,19,23,28,32]); l=max(44,x); rr=min(595,x+w-1)
   if rr-l>3:
    v=r.choice([-13,-9,-6,-3,0,3,6,9,12])
    col=shade(floor,v)
    pts=[(l+2,y+1),(rr-2,y+1),(rr,y+3),(rr,y+12),(rr-2,y+14),(l,y+14),(l,y+3)]
    d.polygon(pts,fill=col)
    d.line([(l+2,y+1),(rr-2,y+1)],fill=shade(col,18))
    d.line([(l+1,y+3),(l+1,y+11)],fill=shade(col,10))
    d.line([(l+1,y+14),(rr-2,y+14),(rr,y+12)],fill=shade(col,-15))
    if r.random()<.5:
     xx=r.randint(l+2,rr-2); yy=y+r.randint(5,11)
     d.line([(xx,yy),(min(rr-2,xx+5),yy)],fill=shade(col,-7))
    if r.random()<.065 and rr-l>12:d.line([(l+5,y+1),(l+8,y+5),(l+6,y+9),(l+12,y+12)],fill=shade(col,-23))
   x+=w+1
 # Wall before floor evidence: distinct courses and reinforced buttresses.
 d.rectangle((31,23,608,57),fill=shade(wall,-23))
 for y in range(24,57,8):
  for x in range(32-10*((y//8)%2),608,22):
   x0=max(32,x);x1=min(607,x+20)
   if x1<=x0:continue
   col=shade(wall,r.choice([-12,-7,0,5,10]))
   d.rectangle((x0,y,x1,y+6),fill=col)
   d.line((x0,y,x1,y),fill=shade(col,15))
   d.line((x0,y+6,x1,y+6),fill=shade(col,-20))
 for x in [31,602]:
  d.rectangle((x,57,x+7,317),fill=shade(wall,-6))
  d.line((x,57,x,317),fill=shade(wall,17))
 d.rectangle((31,316,608,327),fill=shade(wall,-27))
 d.line((32,315,607,315),fill=shade(wall,12))
 # Stage identity via distinct floor construction not repeated rings.
 if stage==0:
  # Entry: worn processional stripe and paired stone storage niches
  for x in [266,373]:
   d.line((x,62,x,306),fill=shade(accent,-65),width=2)
   for y in range(81,298,24):rune(d,x,y,4,shade(accent,-35))
  for x in [96,543]:
   for y in [119,212]:
    d.rectangle((x-35,y-19,x+35,y+15),outline=shade(wall,12),width=2)
    for k in range(5):d.rectangle((x-29+k*12,y-13,x-20+k*12,y+9),fill=shade(floor,-9+k*4))
 elif stage==1:
  # Gallery: side channels, cover columns, central crossings.
  for x in [146,494]:
   d.rectangle((x-19,62,x+19,303),fill=shade(floor,-22))
   for y in range(65,301,10):
    d.line((x-17,y,x+17,y),fill=shade(wall,-22))
    d.line((x-16,y+2,x+16,y+2),fill=shade(accent,-55))
   for y in [115,221]:
    d.rectangle((x-26,y-6,x+26,y+6),fill=shade(wall,-2))
    d.line((x-25,y-6,x+25,y-6),fill=shade(wall,22))
  for y in [103,250]:d.line((214,y,426,y),fill=shade(accent,-52),width=2)
 else:
  # Sanctuary: octagonal carved sigil dais in flat floor, no misleading obstacle.
  pts=[(246,118),(394,118),(435,159),(435,213),(394,254),(246,254),(205,213),(205,159)]
  d.polygon(pts,fill=shade(floor,10),outline=shade(accent,-46),width=3)
  d.line([(247,120),(393,120),(432,160)],fill=shade(accent,-11),width=2)
  d.line([(433,213),(393,252),(247,252),(207,213)],fill=shade(floor,-19),width=2)
  for y in [142,230]:
   for x in [255,320,385]:rune(d,x,y,8,shade(accent,-20))
  rune(d,320,186,24,shade(accent,8))
 # Material-specific localized wear. Keep center combat pixels readable.
 for k in range(23):
  x=r.choice([r.randint(48,106),r.randint(532,592)])
  y=r.randint(67,300)
  col=shade(accent,-75 if i not in [1,3] else -52)
  for j in range(r.randint(3,8)):
   dx=r.randint(-5,5);dy=r.randint(-3,3)
   d.rectangle((x+dx,y+dy,x+dx+2,y+dy+1),fill=col)
 # Region-specific structural motifs, not just palette swaps. All shallow / flat and
 # outside the combat center, with no implied raised collider.
 for side in [-1,1]:
  x=320+side*(252 if stage!=1 else 224)
  for y in [105,182,260]:
   if i==0: # broken stone inscriptions and copper seams
    for k in range(4):
     d.line((x-17+k*10,y-7,x-12+k*10,y-7),fill=shade(wall,32),width=2)
     d.line((x-15+k*10,y-4,x-15+k*10,y+2),fill=shade(wall,-5),width=1)
   elif i==1: # root-touched moss, branched tile joints
    pts=[(x+side*16,y-14),(x+side*4,y-3),(x-side*8,y+8),(x-side*19,y+13)]
    d.line(pts,fill=shade(floor,-24),width=4)
    d.line([(a,b-1) for a,b in pts],fill=shade(wall,13),width=2)
    for j in range(5):
     xx=x+r.randint(-17,17); yy=y+r.randint(-12,12)
     d.rectangle((xx,yy,xx+3,yy+2),fill=shade(accent,-68))
   elif i==2: # fractured ice in floor seams
    pts=[(x-19,y-10),(x-7,y-3),(x-1,y-7),(x+5,y+6),(x+17,y+10)]
    d.line(pts,fill=shade(accent,-30),width=1)
    d.line([(x-1,y-7),(x+5,y-15),(x+15,y-18)],fill=shade(accent,-60))
    d.polygon([(x-7,y-3),(x+5,y+6),(x-2,y+9)],fill=shade(accent,-93))
   elif i==3: # shallow reflective wet slate
    d.ellipse((x-22,y-11,x+22,y+11),fill=shade(floor,-12),outline=shade(wall,-17))
    d.line((x-13,y-5,x+14,y-5),fill=shade(accent,-62))
    d.line((x-16,y+1,x-5,y+1),fill=shade(accent,-44))
    d.line((x+3,y+4,x+17,y+4),fill=shade(accent,-54))
   elif i==4: # carved amber mosaic
    for j in [-1,0,1]:
     rune(d,x+j*13,y,5,shade(accent,-25))
     d.rectangle((x+j*13-1,y-1,x+j*13+1,y+1),fill=shade(accent,5))
   elif i==5: # sand-filled etched steps
    for k in range(4):
     d.line((x-20+k*3,y-8+k*5,x+20-k*3,y-8+k*5),fill=shade(accent,-31+k*3),width=2)
   else: # glowing hairline volcanic fissures
    pts=[(x-23,y+7),(x-12,y-1),(x-1,y+1),(x+9,y-13),(x+17,y-12)]
    d.line(pts,fill=shade(floor,-25),width=4)
    d.line(pts,fill=shade(accent,-25),width=1)
    d.line([(x-1,y+1),(x+6,y+8),(x+17,y+10)],fill=shade(accent,-44))
 # Gates align with the actual north/south centre approach at x=320.
 for y in [47,310]:
  d.rectangle((285,y-10,355,y+12),fill=shade(wall,-35))
  d.rectangle((289,y-6,351,y+9),fill=shade(wall,-16))
  for k in range(5):
   d.line((291,y-5+k*3,349,y-5+k*3),fill=shade(wall,14-k*5))
  d.line((285,y-10,355,y-10),fill=shade(wall,24),width=2)
 # Real locally baked warm lamp bounce onto surrounding masonry, discretized.
 pix=im.load()
 for lx in [94,546]:
  for ly in [73,277]:
   for yy in range(ly-33,ly+34):
    for xx in range(lx-46,lx+47):
     if not (43<=xx<=596 and 52<=yy<=312):continue
     q=((xx-lx)/46)**2+((yy-ly)/33)**2
     if q<1:
      v=int((1-q)*5)*3
      base=pix[xx,yy];pix[xx,yy]=(min(255,base[0]+v),min(255,base[1]+v//2),min(255,base[2]+v//5))
 d=ImageDraw.Draw(im)
 for x in [94,546]:
  for y in [73,277]:
   d.rectangle((x-3,y-3,x+3,y+3),fill=(49,39,44))
   d.rectangle((x-2,y-2,x+2,y+1),fill=(224,131,59))
   d.rectangle((x-1,y-2,x+1,y),fill=(255,224,146))
 im.save(ART/f'vaultHall{i}_{stage}.png')
def pillar(i):
 floor,wall,accent=PALETTES[i];im=Image.new('RGBA',(46,70));d=ImageDraw.Draw(im)
 d.ellipse((0,55,45,69),fill=(10,10,17,110))
 d.polygon([(6,53),(32,53),(42,59),(16,66),(6,61)],fill=shade(wall,-18))
 d.polygon([(6,52),(31,52),(31,60),(6,60)],fill=shade(wall,2))
 d.polygon([(31,52),(40,55),(40,61),(31,60)],fill=shade(wall,-26))
 d.polygon([(10,14),(27,14),(36,20),(36,54),(27,58),(10,53)],fill=shade(wall,-19))
 d.rectangle((10,14,27,53),fill=wall)
 for y in [21,32,43]:
  d.line((11,y,26,y),fill=shade(wall,-15))
  d.line((11,y+1,25,y+1),fill=shade(wall,10))
 d.polygon([(7,10),(28,10),(39,16),(16,23),(7,18)],fill=shade(wall,15))
 d.polygon([(7,10),(27,5),(39,11),(17,17)],fill=shade(wall,33))
 d.line((8,10,27,5,38,11),fill=shade(wall,48),width=1)
 d.line((10,24,10,51),fill=shade(wall,25),width=1)
 rune(d,19,35,5,shade(accent,4))
 im.save(ART/f'vaultPillar{i}.png')
def gate(i,opened):
 floor,wall,accent=PALETTES[i];im=Image.new('RGBA',(80,62));d=ImageDraw.Draw(im)
 d.ellipse((2,47,78,61),fill=(9,10,18,115))
 d.polygon([(7,56),(7,19),(15,8),(29,2),(51,2),(65,8),(73,19),(73,56)],fill=shade(wall,-28))
 d.polygon([(14,51),(14,20),(23,11),(32,8),(48,8),(57,11),(66,20),(66,51)],fill=(13,18,23))
 if opened:
  d.polygon([(19,51),(19,24),(29,15),(51,15),(61,24),(61,51)],fill=shade(accent,-85))
  for k in range(6):d.line((20+k*2,49-k*4,60-k*2,49-k*4),fill=shade(accent,-50+k*6),width=2)
 else:
  for x in range(21,61,7):
   d.rectangle((x,15,x+3,51),fill=shade(wall,10));d.line((x,16,x,50),fill=shade(wall,32))
  d.rectangle((20,25,60,28),fill=shade(wall,4));d.rectangle((20,41,60,44),fill=shade(wall,4))
  d.rectangle((36,33,44,41),fill=shade(accent,-15));d.rectangle((38,35,42,39),fill=shade(accent,30))
 for x in [7,64]:
  for y in [20,29,38,47]:
   d.rectangle((x,y,x+8,y+7),fill=shade(wall,8 if x==7 else -7));d.line((x,y,x+8,y),fill=shade(wall,28))
 for x,y in [(12,17),(21,9),(32,5),(44,5),(55,9),(64,17)]:
  d.rectangle((x,y,x+8,y+5),fill=shade(wall,17));d.line((x,y,x+7,y),fill=shade(wall,35))
 rune(d,40,7,4,shade(accent,25) if opened else shade(accent,-35))
 im.save(ART/f'vaultGate{i}_{int(opened)}.png')
for i in range(7):
 for st in range(3):hall(i,st)
 pillar(i)
 for op in [False,True]:gate(i,op)
out=[]
for p in sorted(ART.glob('vault*.png')):
 out.append({'name':p.name,'dimensions':Image.open(p).size,'sha256':hashlib.sha256(p.read_bytes()).hexdigest(),'source':'original deterministic draw_vaults.py, no third-party art'})
(ROOT/'QA/V18/ART_PROVENANCE.json').write_text(json.dumps(out,indent=2))
print(len(out),'original art assets')
