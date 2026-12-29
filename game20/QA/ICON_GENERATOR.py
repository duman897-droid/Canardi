from PIL import Image,ImageDraw
from pathlib import Path
import hashlib,json
ROOT=Path(__file__).parent/'game12'/'art'; S=48
I='#0a1223'; M='#31445a'; LIGHT='#fbf6d8'; GOLD='#f8c975'; DARKGOLD='#9a593b'; RED='#f26e49'; GREEN='#96ed9b'; LEAF='#3b9371'; BLUE='#9deaff'; DEEP='#337bbd'; PURPLE='#d0adff'; VIOLET='#785cb6'; SILVER='#b9c8d7'
PAL={'blade':(GOLD,RED,DARKGOLD),'hunter':(GREEN,'#51bc9d','#2d675f'),'frost':(BLUE,'#63a5e9','#2d5d9c'),'hybrid':(PURPLE,'#a882e5','#55477e'),'utility':(GOLD,SILVER,'#957350')}

def fresh():
 im=Image.new('RGBA',(S,S));return im,ImageDraw.Draw(im)
def poly(d,p,c,o=I):d.polygon(p,fill=c,outline=o,width=2)
def line(d,p,c,w=2):d.line(p,fill=I,width=w+2,joint='curve');d.line(p,fill=c,width=w,joint='curve')
def spark(d,x,y,c,w=2):d.polygon([(x,y-w-2),(x+w,y),(x,y+w+2),(x-w,y)],fill=c)
def sword(d,c=GOLD,slash=False):
 poly(d,[(26,13),(42,5),(38,20),(18,38),(11,31)],SILVER);poly(d,[(26,13),(42,5),(34,22),(16,34)],LIGHT);d.line([(16,34),(38,14)],fill=c,width=2)
 poly(d,[(10,22),(27,39),(23,44),(6,27)],DARKGOLD);d.line([(9,25),(24,40)],fill=c,width=2)
 poly(d,[(14,33),(17,36),(9,44),(5,40)],'#82564b');d.rectangle((4,39,8,44),fill=c,outline=I)
 if slash:
  for p,n in [([(31,3),(43,3),(46,11),(45,22),(34,32),(23,34),(34,26),(42,16),(41,8)],RED), ([(37,6),(45,11),(43,19),(38,24),(41,14)],GOLD)]:d.polygon(p,fill=n)
def shield(d,c=GOLD):
 poly(d,[(7,7),(24,3),(41,7),(39,28),(33,36),(24,43),(15,36),(9,28)],c)
 poly(d,[(12,11),(24,7),(36,11),(35,27),(29,34),(24,38),(18,33),(13,25)],M)
 poly(d,[(24,9),(35,12),(34,27),(24,38)],'#23364d',None)
 line(d,[(24,11),(24,35)],SILVER,2);line(d,[(16,20),(32,20)],SILVER,2);d.rectangle((22,18,26,22),fill=c)
def heart(d,c=RED):
 poly(d,[(24,11),(18,6),(10,6),(5,12),(5,22),(24,42),(43,22),(43,12),(38,6),(30,6)],c)
 d.polygon([(24,15),(18,10),(11,10),(9,14),(9,20),(14,26),(14,16),(21,16)],fill=LIGHT);d.polygon([(24,36),(36,24),(39,16),(39,21),(24,39),(12,27)],fill='#9a3b49')
def arrow(d,a,b,c=GREEN):
 ax,ay=a;bx,by=b; vx=bx-ax;vy=by-ay;l=(vx*vx+vy*vy)**.5;ux=vx/l;uy=vy/l
 line(d,[a,b],c,4)
 d.polygon([(round(bx),round(by)),(round(bx-12*ux+6*uy),round(by-12*uy-6*ux)),(round(bx-8*ux),round(by-8*uy)),(round(bx-12*ux-6*uy),round(by-12*uy+6*ux))],fill=LIGHT,outline=I,width=1)
 poly(d,[(ax,ay),(round(ax+9*ux+4*uy),round(ay+9*uy-4*ux)),(round(ax+5*ux),round(ay+5*uy)),(round(ax+9*ux-4*uy),round(ay+9*uy+4*ux))],LEAF)
def bow(d):
 line(d,[(9,38),(12,19),(21,8),(37,5)],DARKGOLD,5);line(d,[(10,36),(14,19),(23,9),(37,5)],GOLD,2);line(d,[(9,38),(37,5)],LIGHT,1);arrow(d,(6,40),(42,16),GREEN);spark(d,41,8,GREEN,2)
def crystal(d,c=BLUE):
 poly(d,[(24,4),(34,16),(36,28),(24,44),(12,30),(14,16)],DEEP)
 d.polygon([(24,4),(24,34),(12,30),(14,16)],fill=c); d.polygon([(24,7),(31,17),(32,28),(24,34)],fill='#60a8e4');d.polygon([(16,18),(24,9),(22,25),(14,28)],fill=LIGHT);line(d,[(24,34),(24,41)],BLUE,1)
def snow(d):
 from math import sin,cos,pi
 for j in range(6):
  a=j*pi/3; x=24+20*cos(a);y=24+20*sin(a)
  line(d,[(24,24),(round(x),round(y))],BLUE,3)
  for k in [-1,1]:
   q=a+k*pi/3;x2=24+12*cos(a);y2=24+12*sin(a);line(d,[(round(x2),round(y2)),(round(x2+8*cos(q)),round(y2+8*sin(q)))],LIGHT,2)
 spark(d,24,24,LIGHT,4)
def flame(d):
 poly(d,[(24,3),(29,13),(28,20),(32,24),(38,15),(43,26),(38,40),(28,44),(14,42),(5,30),(9,17),(14,25),(20,17)],RED)
 d.polygon([(24,14),(22,25),(29,29),(34,23),(35,34),(29,41),(20,40),(13,32),(16,24),(19,29)],fill=GOLD)
 d.polygon([(25,26),(29,34),(26,40),(20,38),(19,34)],fill=LIGHT)
def flask(d,c=RED):
 poly(d,[(18,5),(30,5),(30,13),(37,19),(40,27),(40,35),(34,42),(14,42),(8,35),(8,27),(12,19),(18,13)],SILVER)
 d.polygon([(11,27),(15,24),(20,27),(32,24),(37,27),(37,34),(32,39),(16,39),(11,34)],fill=c)
 d.rectangle((16,5,32,10),fill=DARKGOLD,outline=I,width=2);d.line([(14,23),(11,28),(11,33)],fill=LIGHT,width=2);d.line([(18,14),(20,13)],fill=LIGHT,width=2)
def boot(d,c=GOLD,fast=True):
 poly(d,[(20,6),(35,9),(34,20),(27,33),(37,34),(42,38),(40,43),(9,43),(6,38),(10,29),(16,25),(21,16)],'#8c6652')
 d.polygon([(22,9),(33,11),(31,21),(26,28),(18,27)],fill=c);d.polygon([(10,36),(30,37),(39,39),(38,41),(10,41)],fill=SILVER)
 for y in (15,20,25):d.line([(19,y),(28,y+2)],fill=LIGHT,width=2)
 if fast:
  for x,y in [(4,12),(3,20),(3,27)]:line(d,[(x,y),(x+9,y)],c,2)
def eye(d,c=GREEN):
 poly(d,[(4,24),(12,14),(23,10),(34,14),(44,24),(34,34),(23,38),(12,34)],SILVER);d.ellipse((16,14,33,33),fill=c,outline=I,width=2);d.ellipse((21,19,28,29),fill=I);d.rectangle((20,18,23,21),fill=LIGHT)
def dash(d,c=GREEN):
 for x,y in [(4,8),(7,18),(3,32)]:line(d,[(x,y),(x+12,y)],c,2)
 poly(d,[(22,5),(44,24),(22,43),(22,33),(33,24),(22,15)],c);d.line([(25,10),(39,24),(25,36)],fill=LIGHT,width=2)
def target(d,c=GREEN):
 d.ellipse((6,6,42,42),fill=I,outline=c,width=3);d.ellipse((14,14,34,34),fill=None,outline=LIGHT,width=2);d.rectangle((21,21,27,27),fill=c)
 for a,b in [((24,2),(24,13)),((24,35),(24,46)),((2,24),(13,24)),((35,24),(46,24))]:line(d,[a,b],c,2)
def bolt(d,c=BLUE):
 poly(d,[(29,3),(9,27),(22,27),(16,45),(39,18),(26,18)],c);d.polygon([(27,11),(16,24),(24,24),(23,32),(32,21),(24,21)],fill=LIGHT)
def cross(d,c=BLUE):
 poly(d,[(17,5),(31,5),(31,17),(43,17),(43,31),(31,31),(31,43),(17,43),(17,31),(5,31),(5,17),(17,17)],c);d.line([(20,9),(20,20),(9,20)],fill=LIGHT,width=2);d.line([(28,39),(28,28),(39,28)],fill=DEEP,width=2)
def hourglass(d,c=BLUE):
 for y in [5,39]:poly(d,[(8,y),(40,y),(40,y+5),(8,y+5)],c)
 poly(d,[(12,10),(36,10),(33,18),(25,24),(33,30),(36,39),(12,39),(15,30),(23,24),(15,18)],'#32566d')
 d.polygon([(16,13),(32,13),(24,22)],fill=LIGHT);d.polygon([(24,27),(17,38),(31,38)],fill=c)
def book(d):
 poly(d,[(4,10),(20,8),(24,13),(28,8),(44,10),(44,39),(28,36),(24,42),(20,36),(4,39)],DARKGOLD)
 for a in [0,1]:
  p=[(8,13),(19,12),(23,16),(23,36),(19,33),(8,35)] if not a else [(40,13),(29,12),(25,16),(25,36),(29,33),(40,35)]
  d.polygon(p,fill=GOLD)
  x=11 if not a else 28
  for y in [18,23,28]:d.line([(x,y),(x+8,y)],fill='#a96a44',width=2)
def pack(d):
 poly(d,[(8,14),(15,8),(32,8),(40,14),(43,39),(37,44),(11,44),(5,39)],'#b97c4d');poly(d,[(11,11),(35,11),(39,18),(35,24),(13,24),(9,18)],GOLD)
 for x in (13,30):
  d.rectangle((x,19,x+5,39),fill=DARKGOLD,outline=I);d.rectangle((x-1,29,x+6,35),fill=GOLD,outline=I);d.rectangle((x+1,31,x+4,33),fill=I)
def hand(d):
 poly(d,[(14,7),(18,4),(22,7),(22,18),(26,8),(31,9),(31,20),(34,14),(39,16),(39,27),(35,38),(30,43),(14,43),(7,30),(6,22),(11,19),(15,26)],GOLD);d.line([(17,12),(17,29),(13,31)],fill=LIGHT,width=2);d.line([(22,21),(22,33),(30,33)],fill=DARKGOLD,width=2)
def ring_fire(d):
 for b,c in [((5,5,43,43),RED),((9,9,39,39),GOLD)]:d.arc(b,15,320,fill=c,width=5)
 for p in [(8,13),(38,9),(40,29),(12,38)]:spark(d,*p,LIGHT,2)
 d.polygon([(39,2),(46,17),(37,13),(29,15)],fill=RED);d.polygon([(38,5),(43,13),(37,11)],fill=GOLD)
def fracture(d):
 poly(d,[(5,31),(18,23),(30,25),(44,31),(40,41),(29,44),(12,40)],DARKGOLD)
 line(d,[(23,25),(18,32),(29,35),(23,43)],GOLD,3);line(d,[(9,32),(18,34),(12,40)],RED,2)
 for p in [[(21,5),(17,17),(24,22),(28,11)],[(10,11),(10,22),(15,23)],[(33,9),(30,22),(36,19)]]:d.polygon(p,fill=RED);d.polygon([(23,9),(22,18),(25,19)],fill=LIGHT)
def meteor(d):
 for p in [[(9,9),(16,13),(32,26),(25,34),(17,23)],[(22,4),(26,13),(40,29),(35,31)],[(33,5),(36,16),(43,24),(39,26)]]:d.polygon(p,fill=DEEP)
 poly(d,[(23,19),(38,16),(44,29),(39,39),(25,43),(16,34),(16,26)],BLUE);d.polygon([(24,21),(37,18),(40,27),(28,36),(20,30)],fill=LIGHT);d.polygon([(40,30),(38,38),(26,41),(29,37)],fill=DEEP)
def lock(d):
 d.rounded_rectangle((12,5,36,32),radius=9,fill=I,outline=SILVER,width=4);d.rectangle((7,20,41,43),fill='#536577',outline=I,width=2);d.rectangle((10,23,38,26),fill=SILVER);d.rectangle((21,29,27,37),fill=I)
def check(d):line(d,[(7,24),(19,36),(42,10)],GREEN,7)
def ambush(d):
 poly(d,[(24,4),(39,16),(42,32),(34,43),(14,43),(6,32),(10,16)],LEAF)
 poly(d,[(24,10),(36,20),(35,35),(24,39),(13,35),(12,21)],I)
 d.polygon([(12,23),(20,19),(24,24),(28,19),(36,23),(32,29),(16,29)],fill=GREEN)
 d.rectangle((21,22,26,26),fill=I);spark(d,39,8,LIGHT,2)
def fortitude(d):
 shield(d,RED)
 poly(d,[(7,6),(12,14),(18,7),(24,14),(31,7),(36,14),(41,6),(40,20),(8,20)],GOLD)
 d.rectangle((12,16,36,18),fill=LIGHT)
def breath(d):
 heart(d,RED);line(d,[(7,25),(15,25),(20,14),(25,32),(30,24),(41,24)],LIGHT,2)
def shatter(d):
 for p,c in [([(13,8),(21,6),(19,25),(8,20)],BLUE), ([(26,5),(34,15),(30,26),(23,19)],LIGHT), ([(32,28),(41,23),(43,36),(32,43),(25,37)],BLUE), ([(17,27),(21,34),(14,42),(7,34)],DEEP)]:poly(d,p,c)
 spark(d,24,27,LIGHT,3)
def dual(d,style):
 if style==0:dash(d,PURPLE);line(d,[(7,38),(33,11)],GOLD,3);spark(d,35,8,LIGHT,3)
 elif style==1:snow(d);arrow(d,(5,42),(43,8),GREEN)
 else:
  for x,y,c in [(24,12,GOLD),(12,31,GREEN),(36,31,BLUE)]:
   d.ellipse((x-9,y-9,x+9,y+9),fill=I,outline=PURPLE,width=2);spark(d,x,y,c,6)
  d.polygon([(24,22),(21,28),(27,28)],fill=LIGHT)
def make(fn,*args):
 im,d=fresh();fn(d,*args);return im
icons={
 'skillpix0':make(sword,GOLD,True),'skillpix1':make(ring_fire),'skillpix2':make(fracture),'skillpix3':make(bow),
 'skillpix4':make(lambda d:[arrow(d,(7,39),(9,7),GREEN),arrow(d,(13,42),(26,5),GREEN),arrow(d,(21,42),(43,12),GREEN)]),
 'skillpix5':make(lambda d:[arrow(d,(7,5),(7,35),GREEN),arrow(d,(23,5),(23,41),GREEN),arrow(d,(39,5),(39,35),GREEN)]),
 'skillpix6':make(lambda d:(line(d,[(7,41),(34,13)],DEEP,5),poly(d,[(29,4),(42,4),(44,14),(34,23),(24,18),(24,10)],BLUE),spark(d,35,12,LIGHT,4))),
 'skillpix7':make(snow),'skillpix8':make(meteor),
 'hud_dash':make(boot,BLUE,True),'hud_heal':make(flask,RED),'hud_pack':make(pack),'hud_interact':make(hand),'hud_run':make(boot,GOLD,False),'hud_book':make(book),'node_lock':make(lock),'node_check':make(check),'node_dim':make(lambda d:d.ellipse((3,3,44,44),fill=(5,12,26,108))),
 'path0':make(sword,GOLD,False),'path1':make(heart,GOLD),'path2':make(shield,GOLD),'path3':make(breath),'path4':make(sword,RED,True),'path5':make(flame),'path6':make(fortitude),
 'path7':make(bow),'path8':make(boot,GREEN,True),'path9':make(eye,GREEN),'path10':make(target,GREEN),'path11':make(dash,GREEN),'path12':make(lambda d:(arrow(d,(5,35),(40,10),GREEN),arrow(d,(9,43),(44,18),GREEN))), 'path13':make(ambush),
 'path14':make(crystal,BLUE),'path15':make(cross,BLUE),'path16':make(shield,BLUE),'path17':make(bolt,BLUE),'path18':make(lambda d:(crystal(d,BLUE),line(d,[(17,15),(28,23),(20,28),(31,36)],LIGHT,2))),'path19':make(hourglass,BLUE),'path20':make(shatter),
 'path21':make(dual,0),'path22':make(dual,1),'path23':make(dual,2)}
# Keep sprite-only icons as 48 native pixels; runtime nearest resizes them to the existing 30–82 logical px.
manifest=[]
for name,im in icons.items():
 file=ROOT/(name+'.png');im.save(file,optimize=True);manifest.append({'name':file.name,'source':'Original hand-directed integer-pixel geometry (make_icons.py)','third_party':False,'dimensions':[48,48],'sha256':hashlib.sha256(file.read_bytes()).hexdigest()})
(Path(__file__).parent/'provenance.json').write_text(json.dumps(manifest,indent=2))
print('ICON_SET',len(icons))
