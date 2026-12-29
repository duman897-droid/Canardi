"""Original native-pixel furnishings for Çanardı V22-C.
No third party pixels. Authored polygon/cluster art, no image model or resampler.
Canvas unit is 1 native raster cell = 2 Godot world pixels at nominal viewport scale.
All pivots center-bottom; exact physical footprints documented independently.
"""
from PIL import Image,ImageDraw,ImageFont
from pathlib import Path
import random,hashlib,json
OUT=Path('art');OUT.mkdir(exist_ok=True)
C={
'o':'#261b1a','b0':'#33221f','b1':'#4b3028','b2':'#654537','b3':'#895b3a','b4':'#a67749','b5':'#c18a53','b6':'#deb476',
's0':'#272830','s1':'#33363e','s2':'#454a53','s3':'#565c65','s4':'#6d6c69','s5':'#858078',
'g0':'#2e3439','g1':'#4e5558','g2':'#9c9b8d','g3':'#d0c8a9',
'r0':'#38262e','r1':'#604044','r2':'#91554a','r3':'#b87558','r4':'#d39f75',
'c0':'#62564b','c1':'#a18e72','c2':'#ccbb96','c3':'#e5d6ae',
'f0':'#51262a','f1':'#9a3729','f2':'#d45b32','f3':'#ec8b43','f4':'#ffd16b','f5':'#ffedaa',
'v0':'#40514d','v1':'#656f55','v2':'#a2a579','ink':'#1d1a1a'}
def c(n):return C[n]
def box(d,b,key):d.rectangle(b,fill=c(key))
def poly(d,p,key):d.polygon(p,fill=c(key))
def line(d,p,key,w=1):d.line(p,fill=c(key),width=w)
def ellipse(d,b,key):d.ellipse(b,fill=c(key))
def wood_grain(d,x,y,w,h,seed,palette=('b3','b4','b2')):
 rng=random.Random(seed)
 for _ in range(max(1,w*h//32)):
  xx=rng.randrange(x,max(x+1,x+w-3));yy=rng.randrange(y,y+h)
  end=min(x+w-1,xx+rng.choice([2,3,4,5]))
  line(d,[(xx,yy),(end,yy)],rng.choice(palette))
def leg(d,x,y,length=12):
 box(d,(x,y,x+4,y+length),'o');box(d,(x+1,y,x+3,y+length-1),'b2')
 line(d,[(x+1,y+1),(x+1,y+length-2)],'b4');box(d,(x,y+length-2,x+4,y+length),'b0')
def tankard(d,x,y):
 ellipse(d,(x-1,y+4,x+5,y+6),'b1')
 box(d,(x+3,y+1,x+5,y+4),'o');box(d,(x+4,y+2,x+4,y+3),'g2')
 box(d,(x-1,y,x+3,y+5),'o');box(d,(x,y+1,x+2,y+4),'g1')
 line(d,[(x,y+1),(x,y+4)],'g3');line(d,[(x-1,y),(x+3,y)],'g2')
def plate(d,x,y):
 ellipse(d,(x-4,y-1,x+4,y+3),'o');ellipse(d,(x-3,y-1,x+3,y+2),'c1')
 line(d,[(x-2,y),(x+2,y)],'c3');box(d,(x-1,y,x+1,y+1),'r2')
def candle(d,x,y):
 box(d,(x-3,y+4,x+3,y+5),'o');box(d,(x-2,y+4,x+2,y+4),'b5')
 box(d,(x-1,y,x+1,y+3),'c2');box(d,(x-1,y,x-1,y+2),'c3')
 box(d,(x,y-2,x,y-1),'f4')
def table():
 im=Image.new('RGBA',(56,31));d=ImageDraw.Draw(im)
 # legs and supporting rail, rendered behind slab
 for x,y,L in [(7,14,10),(43,12,9),(13,20,10),(48,19,11)]:leg(d,x,y,L)
 poly(d,[(13,22),(47,21),(47,23),(13,25)],'b0')
 line(d,[(15,22),(46,21)],'b3')
 # sloped top, front fascia and right edge
 poly(d,[(1,9),(11,2),(51,2),(55,11),(50,19),(8,20),(1,16)],'o')
 poly(d,[(2,10),(11,3),(50,3),(54,11),(49,15),(8,16),(2,13)],'b4')
 # planks and chips following perspective
 for x in [14,26,38,49]:
  line(d,[(x,3),(x-3,15)],'b2');line(d,[(x+1,4),(x-2,14)],'b5')
 wood_grain(d,12,5,36,9,501,('b3','b5','b4'))
 poly(d,[(2,13),(8,16),(49,15),(54,11),(54,14),(50,18),(8,19),(2,16)],'b1')
 line(d,[(8,16),(49,15),(53,12)],'b5');line(d,[(9,18),(49,17)],'b2')
 # irregular carving peg ends
 for x in (10,45):box(d,(x,17,x+1,18),'b4')
 plate(d,15,8);tankard(d,21,6);plate(d,35,10);tankard(d,41,5);candle(d,29,5)
 return im
def bench():
 im=Image.new('RGBA',(46,17));d=ImageDraw.Draw(im)
 leg(d,7,8,7);leg(d,36,7,8);line(d,[(9,12),(38,11)],'b0',2)
 poly(d,[(1,3),(5,0),(41,0),(45,4),(43,10),(5,11),(1,7)],'o')
 poly(d,[(2,3),(5,1),(40,1),(44,4),(41,6),(5,7),(2,6)],'b4')
 line(d,[(5,1),(40,1)],'b6');line(d,[(3,4),(42,3)],'b3')
 wood_grain(d,7,2,31,4,18)
 poly(d,[(2,6),(5,7),(41,6),(44,4),(43,8),(41,9),(5,10),(2,7)],'b2')
 line(d,[(5,7),(41,6)],'b5')
 return im
def counter():
 im=Image.new('RGBA',(62,35));d=ImageDraw.Draw(im)
 # Front bar chest carcass, panelled wood; offset left wing not blocked.
 poly(d,[(2,5),(50,3),(61,10),(61,26),(54,32),(9,34),(2,29)],'o')
 poly(d,[(4,10),(11,12),(54,11),(59,9),(59,25),(53,30),(10,32),(4,28)],'b1')
 poly(d,[(10,12),(54,11),(54,29),(10,31)],'b2')
 # Three recessed plank panels, rails and copper nails.
 for x in (12,25,38):
  poly(d,[(x,14),(x+10,13),(x+10,27),(x,28)],'b0')
  poly(d,[(x+1,15),(x+9,14),(x+9,26),(x+1,27)],'b3')
  line(d,[(x+1,15),(x+8,14)],'b4')
  line(d,[(x+5,15),(x+5,26)],'b2')
  for xx in (x+2,x+8):box(d,(xx,25,xx,25),'b5')
 line(d,[(10,12),(53,11)],'b4',2);line(d,[(10,29),(53,28)],'b0',2)
 # slab top
 poly(d,[(0,6),(9,0),(50,0),(61,7),(61,12),(53,15),(7,16),(0,11)],'o')
 poly(d,[(1,6),(9,1),(50,1),(60,7),(53,10),(7,11),(1,9)],'b4')
 line(d,[(9,1),(50,1),(59,7)],'b6')
 for x in (18,29,40,51):line(d,[(x,2),(x-2,10)],'b2')
 wood_grain(d,9,3,40,6,84)
 poly(d,[(1,9),(7,11),(53,10),(60,7),(60,11),(53,14),(7,15),(1,11)],'b1')
 line(d,[(7,11),(53,10),(58,8)],'b5')
 # ledger, tankards, wine bottle
 poly(d,[(10,4),(20,3),(22,7),(12,8)],'o');poly(d,[(11,4),(20,4),(21,6),(12,7)],'c1')
 line(d,[(16,4),(17,7)],'b2');line(d,[(13,5),(15,5)],'c3')
 tankard(d,33,4);tankard(d,38,4)
 box(d,(48,2,51,7),'o');box(d,(49,3,50,6),'v1');box(d,(49,0,50,2),'v0');box(d,(49,0,49,4),'v2')
 return im
def bed():
 im=Image.new('RGBA',(57,37));d=ImageDraw.Draw(im)
 # Real width 114 world; adult can lie along long axis.
 for x,y,L in [(4,17,10),(48,15,10),(11,25,10),(52,23,11)]:leg(d,x,y,L)
 poly(d,[(3,10),(44,6),(54,12),(55,24),(49,29),(12,31),(3,25)],'o')
 poly(d,[(4,18),(13,24),(51,22),(54,17),(54,24),(49,28),(12,30),(4,25)],'b2')
 line(d,[(13,25),(49,23)],'b5');line(d,[(13,28),(48,26)],'b0')
 # mattress, linen bottom, burgundy quilt area
 poly(d,[(5,10),(45,8),(53,13),(49,21),(13,23),(5,18)],'c0')
 poly(d,[(6,11),(45,9),(52,13),(48,19),(13,21),(6,17)],'c2')
 poly(d,[(19,10),(44,9),(52,13),(48,20),(19,21),(17,18)],'r1')
 poly(d,[(20,10),(44,10),(51,13),(47,18),(20,20),(18,17)],'r2')
 line(d,[(20,10),(44,10),(50,13)],'r4');line(d,[(20,19),(47,17)],'r3')
 # soft folds, no noise
 for y,xx in [(12,25),(15,27),(17,29)]:
  line(d,[(xx,y),(xx+14,y-1)],'r1')
 for x in (22,33,43):line(d,[(x,11),(x-2,17)],'r3')
 # pillow near headboard
 poly(d,[(7,11),(15,10),(20,13),(18,17),(9,18),(6,15)],'c0')
 poly(d,[(7,12),(15,11),(19,13),(17,16),(9,17),(7,15)],'c3')
 line(d,[(9,12),(15,12)],'c2');line(d,[(9,16),(16,15)],'c1')
 # Headboard with turned posts behind pillow, visible top on left
 poly(d,[(0,4),(4,1),(14,5),(17,8),(17,24),(13,27),(1,19)],'o')
 poly(d,[(1,5),(4,2),(14,6),(16,9),(16,23),(13,25),(2,18)],'b2')
 poly(d,[(3,7),(13,10),(13,21),(3,17)],'b4')
 line(d,[(4,8),(12,11),(12,19)],'b5')
 for x in (5,9):line(d,[(x,10),(x,18)],'b2')
 box(d,(1,3,3,21),'b0');line(d,[(1,5),(1,19)],'b4');box(d,(14,7,16,26),'b0')
 line(d,[(14,9),(14,24)],'b4')
 # footboard narrow right post
 poly(d,[(49,14),(54,11),(56,13),(56,28),(53,31),(49,26)],'o')
 poly(d,[(50,15),(54,12),(55,14),(55,27),(53,29),(50,25)],'b3')
 line(d,[(50,15),(50,25)],'b5')
 return im
def fireplace(phase=0):
 im=Image.new('RGBA',(52,52));d=ImageDraw.Draw(im)
 # foundation and roof/top, visible right side; foot at front of hearth.
 poly(d,[(4,4),(39,1),(49,6),(49,46),(39,51),(4,50),(1,44),(1,11)],'o')
 poly(d,[(5,5),(39,2),(48,7),(48,44),(39,49),(5,48),(2,43),(2,12)],'s2')
 poly(d,[(39,2),(48,7),(48,44),(39,49)],'s1')
 # irregular courses, staggered joints along front and side
 for row,y in enumerate(range(8,44,6)):
  line(d,[(3,y),(39,y-1),(47,y-4)],'s0')
  rng=random.Random(600+row)
  for x in range(5+(row%2)*4,38,10):
   line(d,[(x,y-5),(x,y-1)],'s0')
   line(d,[(x+1,y-5),(x+1,y-2)],'s3')
   length=rng.choice([3,4,5]); line(d,[(x+2,y-5),(min(x+length,38),y-5)],'s3')
  line(d,[(41,y-3),(46,y-5)],'s2')
 # dark firebox aperture with voussoir arch
 arch=[(9,42),(9,26),(11,21),(14,17),(19,15),(27,15),(32,18),(35,22),(36,27),(36,42)]
 poly(d,arch,'s0')
 poly(d,[(12,41),(12,27),(14,22),(17,19),(23,18),(29,19),(32,23),(33,27),(33,41)],'ink')
 # arch stones individually delineated, a warmer side around heat
 for pts,key in [
 ([(8,27),(10,21),(13,22),(12,28)],'s4'), ([(11,20),(15,16),(18,19),(14,23)],'s4'),
 ([(16,16),(21,14),(23,18),(18,19)],'s5'), ([(22,14),(27,14),(29,18),(24,18)],'s4'),
 ([(28,15),(33,19),(31,22),(28,19)],'s3'), ([(34,20),(37,26),(33,28),(31,23)],'s3'),
 ([(8,29),(12,29),(12,40),(8,40)],'s4'), ([(33,29),(37,28),(37,40),(33,41)],'s3')]:poly(d,pts,key)
 # broad mantle
 poly(d,[(2,10),(39,7),(50,11),(50,14),(39,17),(2,15)],'s0')
 poly(d,[(3,10),(39,8),(49,11),(39,13),(3,13)],'s4')
 line(d,[(3,11),(39,9),(47,11)],'s5');line(d,[(3,14),(39,15)],'s1')
 # flame, ember bed and short logs, three coherent variations
 box(d,(13,37,32,41),'f0');line(d,[(13,39),(31,35)],'b1',3);line(d,[(14,40),(31,39)],'f1',2)
 shapes=[[(13,39),(13,32),(18,34),(17,24),(23,29),(26,20),(28,31),(32,28),(31,39)],
 [(13,39),(15,28),(19,33),(21,21),(24,30),(28,26),(30,22),(32,39)],
 [(13,39),(16,31),(18,22),(21,31),(25,25),(27,19),(29,30),(33,33),(31,39)]]
 poly(d,shapes[phase],'f1')
 flames=[[(15,39),(16,33),(20,35),(19,28),(24,32),(26,25),(29,37),(31,39)],[(15,39),(17,32),(20,35),(21,26),(25,31),(29,28),(30,39)],[(15,39),(17,28),(21,34),(24,29),(27,25),(29,35),(31,39)]]
 poly(d,flames[phase],'f3')
 poly(d,[(18,39),(20,35),(23,37),(25,30),(28,38),(29,39)],'f4')
 box(d,(23,37,25,39),'f5')
 for x,y in [(13,38),(31,37),(17,40),(28,40)]:box(d,(x,y,x+1,y),'f2')
 # projected threshold/platform supports actual contact, front slab highlights
 poly(d,[(2,42),(38,42),(50,38),(51,44),(40,50),(3,51),(0,46)],'s0')
 poly(d,[(3,42),(38,42),(49,39),(50,43),(39,47),(3,48),(1,46)],'s4')
 poly(d,[(3,48),(39,47),(50,43),(50,45),(40,50),(3,50)],'s2')
 line(d,[(4,43),(36,43)],'s5')
 for x in (13,26,39):line(d,[(x,43),(x-1,47)],'s2')
 # warm spill clustered on the stone, no painted glow matte.
 line(d,[(15,42),(30,42)],'f2');line(d,[(19,43),(27,43)],'f3')
 return im
def lantern():
 im=Image.new('RGBA',(15,25));d=ImageDraw.Draw(im)
 line(d,[(7,0),(7,5)],'o',2);line(d,[(7,0),(7,5)],'s4')
 poly(d,[(3,6),(7,3),(11,6),(12,8),(11,10),(3,10),(2,8)],'o')
 poly(d,[(4,6),(7,4),(10,6),(11,8),(3,8)],'b4')
 line(d,[(4,6),(7,5),(10,6)],'b6')
 poly(d,[(3,9),(11,9),(12,19),(10,23),(4,23),(2,19)],'o')
 poly(d,[(4,10),(10,10),(10,19),(9,21),(5,21),(4,19)],'f2')
 box(d,(5,11,9,19),'f3');box(d,(6,14,8,19),'f4');box(d,(7,14,7,18),'f5')
 line(d,[(3,10),(3,19),(5,21)],'b5');line(d,[(10,10),(11,19),(9,21)],'b1')
 line(d,[(7,10),(7,21)],'o')
 poly(d,[(2,20),(12,20),(13,22),(10,24),(4,24),(1,22)],'o')
 line(d,[(3,21),(11,21)],'b5')
 return im
assets={
 'innHearth0':(fireplace(0),(96,28),'fixed to north wall, front threshold; glow center at anchor+(−5,−24)'),
 'innHearth1':(fireplace(1),(96,28),'same physical pivot as hearth0, flame frame'),
 'innHearth2':(fireplace(2),(96,28),'same physical pivot as hearth0, flame frame'),
 'innLongTable':(table(),(100,32),'long axis east-west; visible benches separate'),
 'innBench':(bench(),(88,16),'long axis east-west'),
 'innCounter':(counter(),(112,48),'west/east axis ledger front service; interact from south'),
 'innBed':(bed(),(104,42),'long axis east-west; pillow west, head north-west'),
 'innLantern':(lantern(),(0,0),'hanging prop; no collider, anchor fixed under light fixture')
}
meta=[]
for k,(im,foot,note) in assets.items():
 p=OUT/(k+'.png');im.save(p)
 a=im.getchannel('A');assert set(a.getdata())<={0,255}
 w,h=im.size
 meta.append({'key':k,'file':p.name,'native_px':[w,h],'world_px':[2*w,2*h],'pivot_native':[w/2,h],'pivot_world':[w,2*h],'footprint_world':list(foot),'guidance':note,'opaque_native_pixels':sum(v==255 for v in a.getdata()),'sha256':hashlib.sha256(p.read_bytes()).hexdigest(),'provenance':'Original project art drawn by Çırak; no external material'})
Path('manifest.json').write_text(json.dumps(meta,ensure_ascii=False,indent=2))
# illustration at exact game scale (2× native); benchmark hero existing source separately.
hero=Image.open('../../canardi_v22_a/integrated/game20/art/w0.png').convert('RGBA')
hero=hero.resize((round(hero.width*26/hero.height),26),Image.Resampling.LANCZOS).resize((round(hero.width*26/hero.height)*2,52),Image.Resampling.NEAREST)
o=Image.new('RGB',(760,410),'#4b3028');d=ImageDraw.Draw(o)
for y in range(0,410,18):
 line(d,[(0,y),(760,y)],'b1')
 for x in range((y//18%2)*26,760,52):line(d,[(x,y),(x,y+17)],'b0')
font=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf',13)
d.rectangle((0,0,759,40),fill='#29262a'); d.text((14,12),'ÇANARDI HAN FURNISHINGS | 2× native pixel source sheet · not engine frame',font=font,fill='#e8d3af')
pos=[('innHearth0',94,170),('innLongTable',286,170),('innBench',426,170),('innCounter',610,170),('innBed',142,337),('innLantern',354,337)]
for k,x,y in pos:
 im=assets[k][0];im=im.resize((im.width*2,im.height*2),Image.Resampling.NEAREST);o.paste(im,(x-im.width//2,y-im.height),im)
 d.text((x-58,y+8),k,font=font,fill='#e8d3af')
o.paste(hero,(500,337-52),hero);d.text((480,345),'Existing hero 52px',font=font,fill='#e8d3af')
o.save('source_sheet.png')
