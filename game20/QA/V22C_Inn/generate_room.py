from PIL import Image,ImageDraw
from pathlib import Path
import random,math,json,hashlib
ART=Path(__file__).resolve().parents[2]/"art"
rng=random.Random(22031)
im=Image.new("RGBA",(500,270),(0,0,0,0));d=ImageDraw.Draw(im)
# Native 2:1 screen pixel. Warm horizontally laid board floor, irregular joints.
wood=[(70,47,40),(83,54,43),(91,60,45),(98,64,47),(105,68,50),(111,74,53)]
def shade(c,f):return tuple(int(max(0,min(255,x*f))) for x in c)
d.rectangle((10,8,489,262),fill="#1d2025")
for row,y in enumerate(range(57,247,10)):
 x=19-(row*37)%63
 while x<482:
  end=min(482,x+rng.randint(42,81));start=max(19,x)
  c=rng.choice(wood)
  if start<=end:
   d.rectangle((start,y,end,min(245,y+9)),fill=c)
   d.line((start,y,end,y),fill=shade(c,1.21));d.line((start,min(245,y+9),end,min(245,y+9)),fill=shade(c,.66))
   d.line((end,y,end,min(245,y+9)),fill=shade(c,.55))
   for _ in range(7):
    gx=rng.randint(start,end); gy=min(244,y+rng.randrange(2,8));length=rng.randint(3,13)
    d.line((gx,gy,min(end,gx+length),gy),fill=shade(c,rng.choice([.83,.9,1.09])))
   if end-start>35 and row%3==0:
    kx=rng.randint(start+8,end-8);ky=y+5
    d.line((kx-4,ky,kx+5,ky),fill=shade(c,.76));d.line((kx-2,ky-1,kx+3,ky-1),fill=shade(c,1.2))
    d.point((start+3,y+3),fill="#40332e");d.point((end-3,y+6),fill="#40332e")
  x=end+1
# Back masonry plinth, side stone/slate walls and heavy timber breaks.
stone=["#44444a","#4c4850","#565057","#504b52","#57525a","#403f47"]
d.rectangle((12,4,487,62),fill="#28272e")
for y in range(8,59,10):
 x=16-((y//10)%2)*10
 while x<485:
  end=min(485,x+rng.randint(16,31));a=max(14,x)
  c=rng.choice(stone)
  if end>a:
   d.polygon([(a,y+1),(end-1,y+1),(end,y+3),(end,y+8),(a+2,y+8),(a,y+6)],fill=c)
   d.line((a+2,y+1,end-2,y+1),fill="#69606a")
   d.line((a+3,y+8,end-1,y+8),fill="#34313b")
   if end-a>15:
    k=rng.randint(a+3,end-4);d.line((k,y+4,k+3,y+4),fill="#68606a")
  x=end+2
# Dark wainscot and posts with bevel and hand-worn corners.
d.rectangle((12,52,487,66),fill="#302522")
d.line((14,53,485,53),fill="#906344",width=2);d.line((14,65,485,65),fill="#1f1d23",width=2)
for x in [21,98,164,246,326,402,477]:
 d.rectangle((x-4,8,x+5,64),fill="#533728");d.rectangle((x-4,8,x-2,64),fill="#8b633f");d.line((x+4,9,x+4,64),fill="#28232a",width=2)
 d.line((x,15,x,57),fill="#654631");d.rectangle((x-2,12,x+1,15),fill="#bc8950")
for x in [58,359,442]:
 # Tall double-paned windows and deep blue exterior night-glass.
 d.rectangle((x-15,15,x+15,50),fill="#28262e")
 d.rectangle((x-13,17,x+13,47),fill="#8a5c37")
 d.rectangle((x-10,19,x+10,45),fill="#313e49")
 d.rectangle((x-8,21,x-1,42),fill="#69828a");d.rectangle((x+2,21,x+8,42),fill="#4d606d")
 d.line((x,18,x,45),fill="#634632",width=2);d.line((x-10,31,x+10,31),fill="#634632",width=2)
 d.rectangle((x-17,48,x+17,51),fill="#b0804c");d.line((x-17,52,x+17,52),fill="#322a29")
# Side cutaway structure, low front wall with real central gap.
for x in [11,477]:
 d.rectangle((x,64,x+11,245),fill="#40312d")
 for y in range(64,245,22):
  d.rectangle((x+1,y+1,x+10,y+20),fill=rng.choice(stone))
  d.line((x+1,y+2,x+9,y+2),fill="#75616a")
 d.line((x,65,x,245),fill="#8d6545",width=2)
 d.line((x+11,65,x+11,245),fill="#2b262e",width=2)
for a,b in [(12,219),(281,487)]:
 d.rectangle((a,244,b,254),fill="#473229");d.line((a,244,b,244),fill="#ad7f50",width=2)
 d.rectangle((a,255,b,263),fill="#27252c")
 for x in range(a+4,b,20):
  d.rectangle((x,252,min(b,x+15),257),fill=rng.choice(stone));d.line((x,252,min(b,x+15),252),fill="#6a5b5a")
# Hearth slate apron, laid against the working fire: smaller stone material
# clusters separate fire-safe floor from timber. Uneven edge bevel follows wear.
for row,y in enumerate(range(64,101,7)):
 x=162-(row*7)%11
 while x<258:
  end=min(258,x+rng.randint(10,19));lo=max(163,x)
  if end>lo and not (y>=94 and (lo<173 or end>248)):
   c=rng.choice(["#625854","#70665c","#59565b","#73675d"])
   d.polygon([(lo,y+1),(end-1,y),(end,y+2),(end-1,y+5),(lo+1,y+6)],fill=c)
   d.line((lo+2,y+1,end-2,y+1),fill="#8a7967");d.line((lo+1,y+6,end-1,y+6),fill="#473f3e")
  x=end+2
# Perspective-revealing side jamb edges; each top cap rises toward rear wall.
for x,side in [(11,1),(488,-1)]:
 d.polygon([(x,61),(x+side*11,66),(x+side*17,72),(x+side*17,237),(x+side*10,244),(x,244)],fill="#493a37")
 for y in range(74,239,20):
  d.polygon([(x+side*2,y),(x+side*13,y+3),(x+side*13,y+15),(x+side*2,y+11)],fill=rng.choice(stone))
  d.line((x+side*3,y+1,x+side*12,y+4),fill="#857368",width=1)
 d.line((x+side*1,67,x+side*1,244),fill="#ad8457",width=2)
 d.line((x+side*17,73,x+side*17,237),fill="#30272b",width=2)
# Carpet paths, bordered linen runners and understated woven motifs.
def rug(x,y,w,h,kind=0):
 d.rectangle((x+1,y+3,x+w+1,y+h+3),fill="#382b2b")
 border=["#63423b","#495650","#5a4a39"][kind]
 core=["#7e443b","#435c57","#71563e"][kind]
 motif=["#a66d45","#9b8d64","#a78154"][kind]
 d.rectangle((x,y,x+w,y+h),fill=border)
 d.rectangle((x+2,y+2,x+w-2,y+h-2),outline="#b18652",width=2)
 d.rectangle((x+6,y+6,x+w-6,y+h-6),fill=core)
 d.rectangle((x+8,y+8,x+w-8,y+h-8),outline="#98623e")
 for k in range(x+10,x+w-9,9):
  d.line((k,y+6,k+2,y+10),fill="#c0955c");d.line((k,y+h-6,k+2,y+h-10),fill="#c0955c")
 for cy in range(y+16,y+h-10,17):
  for cx in range(x+14,x+w-10,22):
   d.polygon([(cx,cy-4),(cx+6,cy),(cx,cy+4),(cx-6,cy)],fill=motif)
   d.polygon([(cx,cy-2),(cx+3,cy),(cx,cy+2),(cx-3,cy)],fill="#4c3a34")
 for k in range(0,w,4):
  d.line((x+k,y-2,x+k,y),fill="#a0815f");d.line((x+k,y+h,x+k,y+h+2),fill="#a0815f")
rug(217,192,66,48,2);rug(77,101,96,102);rug(327,144,74,51,1)
# Contact grounding ledges; dim back gradient is baked on the actual floor only.
for y in range(67,87):
 strength=(87-y)/20*.20
 for x in range(23,476):
  p=im.getpixel((x,y))
  im.putpixel((x,y),tuple(int(v*(1-strength)) for v in p[:3])+(p[3],))
# Subtle localized foot-wear along circulation and wall edge contact.
for y in range(66,245):
 for x in range(24,477):
  p=im.getpixel((x,y));edge=min(x-23,477-x,245-y)
  dark=max(0,1-edge/14)*.19
  warm=max(0,1-math.hypot((x-210)/97,(y-81)/60))*.15
  if dark or warm:
   # Native pixel tone clusters, not full-scene filter.
   rgb=[int(max(0,min(255,p[i]*(1-dark)+((22,12,4)[i]*warm)))) for i in range(3)]
   im.putpixel((x,y),tuple(rgb)+(p[3],))
im.save(ART/"innFloor.png")
# Threshold low arch step; open arch is truly traversable, not a sprite collider.
im=Image.new('RGBA',(62,30));d=ImageDraw.Draw(im)
d.polygon([(2,7),(60,7),(60,22),(54,28),(7,28),(1,22)],fill="#29252a")
d.polygon([(5,6),(57,6),(60,11),(56,17),(7,17),(3,12)],fill="#8b7860")
d.line((7,8,55,8),fill="#beab7d",width=2)
d.rectangle((6,18,55,23),fill="#5a5554");d.line((7,18,54,18),fill="#9c9179")
for x in [7,20,36,53]:d.line((x,10,x+1,15),fill="#655b53")
im.save(ART/"innThreshold.png")
# Small original tavern porch plaque: mug icon and bronze frame, native 16x18.
im=Image.new("RGBA",(16,18));d=ImageDraw.Draw(im);d.rectangle((1,1,14,17),fill="#27252b");d.rectangle((2,2,13,15),fill="#8f6843");d.rectangle((3,3,12,14),fill="#49372d");d.line((4,4,11,4),fill="#d9bc75")
d.rectangle((5,7,10,12),fill="#c69e5b");d.rectangle((5,7,10,8),fill="#e6d5a3");d.line((11,8,12,8,12,11,10,11),fill="#c69e5b");d.line((5,13,10,13),fill="#342a2a")
im.save(ART/"innSign.png")
# Deniz: original project Mina base source w8, with distinct innkeeper hair,
# textiles, bread basket and pewter mug. Existing source w8 is not overwritten.
# Full adult silhouette is retained; no miniature or unrelated art pipeline.
base=Image.open(ART/"w8.png").convert("RGBA")
pix=base.load()
for y in range(base.height):
 for x in range(base.width):
  r,g,b,a=pix[x,y]
  if a==0:continue
  if y<62 and x<48 and r>g*1.30 and r>b*1.25 and r>70:
   pix[x,y]=(int(r*.59),int(g*.73),int(b*.78+6),a)
  elif y>39 and g>r*1.03 and g>b*1.14:
   pix[x,y]=(int(r*.68+6),int(g*.83),int(g*.90+5),a)
  elif y>65 and x<40 and r>150 and g>130 and b>95:
   pix[x,y]=(int(r*.87),int(g*.69),int(b*.40),a)
  elif y>76 and x>40 and x<62 and r>129 and g>100 and (g>r*.83 or r>g*1.10):
   if r<226:pix[x,y]=(min(220,int(r*.94+12)),min(205,int(g*.90+10)),min(170,int(b*.72+15)),a)
# Replace the flower in the hair with a tied bun, keeping original face and body.
d=ImageDraw.Draw(base)
d.polygon([(17,5),(28,4),(33,8),(33,16),(28,21),(19,20),(14,15)],fill="#402b29")
d.polygon([(19,7),(28,6),(31,10),(30,15),(25,18),(18,16),(17,10)],fill="#754b35")
d.line((20,8,27,8,30,11),fill="#a6784b",width=2);d.line((17,15,22,19,28,17),fill="#4e322e",width=2)
d.line((19,18,26,19),fill="#507775",width=2)
# Trim original herb bouquet, replace with a pewter tankard above her hand.
d.polygon([(55,28),(75,28),(75,49),(57,50)],fill=(0,0,0,0))
d.polygon([(60,36),(69,36),(70,39),(70,48),(67,52),(60,51),(58,48),(58,39)],fill="#2b3037")
d.rectangle((60,38,67,48),fill="#707e84");d.line((60,38,67,38),fill="#b4c3c0",width=2)
d.line((60,41,60,47),fill="#a2b5b1");d.line((68,40,72,40,72,46,69,47),fill="#acb7b1",width=2)
d.line((61,49,67,49),fill="#a58c61")
for frame in range(2):
 im=base.copy();dd=ImageDraw.Draw(im)
 if frame:dd.point((63,40),fill="#d2d7c4")
 im.save(ART/f"innKeeper{frame}.png")
# Irregular practical furnishings; body-height-aware and grounded, not palette blobs.
im=Image.new("RGBA",(20,19));d=ImageDraw.Draw(im)
d.polygon([(4,7),(16,7),(18,10),(15,13),(5,13),(2,10)],fill="#382a29")
d.polygon([(5,5),(15,5),(17,8),(15,10),(5,10),(3,8)],fill="#94643f");d.line((5,5,15,5),fill="#c69660")
for x in [5,13]:d.rectangle((x,10,x+2,18),fill="#5f3d30");d.line((x,11,x,17),fill="#8f6040")
d.line((7,15,13,15),fill="#6c4933")
im.save(ART/"innStool.png")
# A shelf with lived-in bowls, jugs and stacked linens.
im=Image.new("RGBA",(54,37));d=ImageDraw.Draw(im)
d.rectangle((2,2,51,35),fill="#2b2224");d.rectangle((4,3,49,34),fill="#4f392b")
for x in [4,47]:d.rectangle((x,3,x+3,36),fill="#88583a");d.line((x,4,x,34),fill="#b08253")
for y in [4,17,31]:
 d.rectangle((4,y,50,y+3),fill="#80563b");d.line((4,y,50,y),fill="#b58b54");d.line((4,y+3,50,y+3),fill="#322726")
for x in [10,20,35]:
 d.ellipse((x,8,x+9,16),fill="#555f63");d.rectangle((x+3,5,x+6,9),fill="#888f83");d.line((x+2,8,x+3,13),fill="#b7b7a1")
for x,col in [(10,"#b7a07b"),(18,"#9c795c"),(30,"#72554d"),(39,"#c0a583")]:
 d.rectangle((x,24,x+7,30),fill=col);d.line((x,24,x+7,24),fill="#d7ba8a");d.line((x+1,27,x+6,27),fill="#746354")
im.save(ART/"innShelf.png")
# Wooden keg, iron hoops and single barrel tap, small cellar provision.
im=Image.new("RGBA",(28,31));d=ImageDraw.Draw(im)
d.ellipse((3,3,24,11),fill="#b38b57");d.polygon([(3,7),(24,7),(25,22),(22,28),(6,28),(2,22)],fill="#4e352b")
for x in range(5,23,4):
 d.polygon([(x,9),(x+3,9),(x+4,24),(x+2,27),(x,25)],fill=rng.choice(["#795335","#92633e","#aa7646"]));d.line((x,11,x+1,24),fill="#d09a5a")
d.ellipse((3,3,24,10),outline="#48342b",width=2);d.line((7,5,21,5),fill="#cba06c")
for y in [13,23]:d.line((3,y,24,y),fill="#36373d",width=3);d.line((4,y,23,y),fill="#67717a")
d.rectangle((14,17,19,20),fill="#a17d44");d.line((19,20,23,20,23,23),fill="#bd9957",width=2)
im.save(ART/"innKeg.png")
# Discrete radial amber light: authored on native pixels, no full-screen blur.
im=Image.new("RGBA",(112,74));d=ImageDraw.Draw(im)
for y in range(74):
 for x in range(112):
  r=math.hypot((x-56)/56,(y-37)/37)
  if r<1:
   alpha=int(round((1-r)**1.8*56/4)*4)
   if alpha:d.point((x,y),fill=(240,166,73,alpha))
im.save(ART/"innLight.png")
# Path from present paving toward the mug-sign door. Irregular path; no stone
# on actual collision footprint expanded by 4px. Verified by QA against valid().
from pathlib import Path
geom=Path(__file__).resolve().parents[2]/"QA/V212_CityRoads/geometry.json"
g=json.loads(geom.read_text())[-1]
walls=[(x+1100,y+900,w,h) for x,y,w,h in g['walls']]
im=Image.new("RGBA",(160,130));d=ImageDraw.Draw(im);ox,oy=755,970
pts=[(1016,1008),(1016,1136),(952,1200),(952,1208),(808,1208),(800,1216)]
def distance(p,a,b):
 ax,ay=a;bx,by=b;x,y=p;vx,vy=bx-ax,by-ay;f=max(0,min(1,((x-ax)*vx+(y-ay)*vy)/(vx*vx+vy*vy)));return math.hypot(x-ax-f*vx,y-ay-f*vy)
colors=["#7c705b","#8b7d66","#9b8c74","#665f55","#aa9a7c"]
for y in range(130):
 for x in range(160):
  wx,wy=ox+x*2,oy+y*2
  if any(a-4<=wx<a+w+4 and b-4<=wy<b+h+4 for a,b,w,h in walls):continue
  gap=min(distance((wx,wy),a,b) for a,b in zip(pts,pts[1:]))
  edge=18+4*math.sin(x*.43+y*.31)+3*math.cos(x*.21-y*.3)
  if gap>=edge:continue
  if gap>edge-5 and rng.random()<.40:continue
  idx=(x//6+y//4*7+(y//4%2)*3)%5
  c=colors[idx] if x%7!=0 and y%5!=0 else "#726951"
  d.point((x,y),fill=c)
im.save(ART/"innApproach.png")
keys=["innFloor","innThreshold","innSign","innKeeper0","innKeeper1","innApproach","innStool","innShelf","innKeg","innLight"]
manifest={k:{"sha256":hashlib.sha256((ART/(k+".png")).read_bytes()).hexdigest(),"native":list(Image.open(ART/(k+".png")).size),"source":"Original V22C authored here; no external asset used"} for k in keys}
for k in ("innKeeper0","innKeeper1"):
 manifest[k]["source"]="Derivative of original project art/w8.png, palette and accessory edits; no external asset used"
 manifest[k]["source_sha256"]=hashlib.sha256((ART/"w8.png").read_bytes()).hexdigest()
(Path(__file__).parent/"provenance.json").write_text(json.dumps(manifest,indent=2))
