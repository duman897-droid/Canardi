"""Original articulated front/rear attack poses, retaining source face and clothes.
No external model/art; draw projected hands, sleeves, steel, bow and staff at authored joints.
"""
from PIL import Image,ImageDraw,ImageChops
from pathlib import Path
import math,json,hashlib
P=Path('game20/art')
BASE=[['w0','w4'],['hero0','hero2'],['hero8','hero10']]
# source x root, arm exclusion mask: head/cape, robe, lower body
MASK=[
[[(0,0),(89,0),(89,53),(75,54),(68,53),(67,69),(72,82),(80,91),(78,105),(70,128),(35,128),(30,103),(29,89),(33,69),(38,54),(0,58)],
 [(0,0),(86,0),(86,64),(67,63),(62,57),(61,73),(67,91),(65,104),(55,128),(22,128),(17,100),(13,91),(27,70),(28,54),(0,53)]],
[[(0,0),(83,0),(83,44),(65,54),(67,71),(64,79),(63,85),(76,105),(71,128),(18,128),(11,109),(0,110),(11,87),(19,75),(16,64),(0,62)],
 [(0,0),(84,0),(84,64),(69,67),(66,76),(82,100),(82,109),(67,128),(13,128),(9,108),(17,85),(16,71),(10,64),(0,55)]],
[[(0,0),(91,0),(91,29),(68,45),(66,49),(67,60),(64,70),(67,79),(74,97),(76,112),(68,128),(24,128),(19,111),(13,103),(22,84),(24,68),(0,89),(0,63),(18,48),(25,44)],
 [(0,0),(91,0),(91,29),(70,45),(68,57),(65,69),(68,81),(82,107),(80,113),(69,128),(22,128),(17,112),(20,104),(24,86),(25,66),(0,86),(0,60),(22,47)]]]
ROOT=[[53,40],[43,43],[44,47]]
# distinctive cloth & leather palette from original sprite.
PAL=[('28304b','4a5687','7284ad','53372d','906040','c89561'),('20372c','285f3c','4c9b58','4b3127','926847','d4a46b'),('2b2b63','414d9e','7386cf','4f3633','855b49','d5a36f')]
OUT='#281d2b'; SKIN='#d5966b'; HI='#ffcf9b'; STEEL='#d7e8f4'; DARK='#6f7899'; GOLD='#cf9850'; SHINE='#ffe2a0'
def poly(d,ps,c): d.polygon([(round(x),round(y)) for x,y in ps],fill=c)
def seg(d,a,b,r0,r1,c,sh,hi):
 dx,dy=b[0]-a[0],b[1]-a[1]; L=max(math.hypot(dx,dy),1); ux,uy=dx/L,dy/L; nx,ny=-uy,ux
 def f(t,r):return (a[0]+dx*t+nx*r,a[1]+dy*t+ny*r)
 poly(d,[f(0,r0),f(1,r1),f(1,-r1),f(0,-r0)],OUT)
 poly(d,[f(.06,r0-1.4),f(.94,r1-1.4),f(.94,-r1+1.4),f(.06,-r0+1.4)],'#'+c if not c.startswith('#') else c)
 poly(d,[f(.10,r0-2),f(.9,r1-2),f(.9,0),f(.1,0)],'#'+sh if not sh.startswith('#') else sh)
 poly(d,[f(.12,-r0+2),f(.87,-r1+2),f(.79,-r1+3),f(.2,-r0+3)],'#'+hi if not hi.startswith('#') else hi)
def arm(d,role,s,e,h):
 sh,c,l,bru,br,blr=PAL[role]
 seg(d,s,e,7,5,c,sh,l)
 seg(d,e,h,5.5,4.8,br,bru,blr)
 x,y=h
 d.ellipse((x-5,y-5,x+5,y+5),fill=OUT)
 d.ellipse((x-4,y-4,x+3,y+3),fill=SKIN)
 poly(d,[(x-3,y-3),(x+1,y-3),(x,y),(x-3,y+1)],HI)
def sword(d,h,tip):
 x,y=h; dx,dy=tip[0]-x,tip[1]-y; L=math.hypot(dx,dy); u=(dx/L,dy/L); n=(-u[1],u[0])
 def p(t,w):return(x+u[0]*t+n[0]*w,y+u[1]*t+n[1]*w)
 poly(d,[p(-7,3),p(10,3),p(10,-3),p(-7,-3)],OUT)
 d.line([p(-5,0),p(8,0)],fill='#826042',width=3)
 poly(d,[p(8,8),p(12,8),p(12,-8),p(8,-8)],OUT); d.line([p(10,6),p(10,-6)],fill=GOLD,width=3)
 poly(d,[p(12,5),p(L-7,4),p(L,0),p(L-7,-4),p(12,-5)],OUT)
 poly(d,[p(13,3),p(L-7,2.5),p(L-2,0),p(L-7,-2.5),p(13,-3)],STEEL)
 poly(d,[p(13,0),p(L-3,0),p(L-7,-2.5),p(13,-3)],DARK)
def bow(d,h,drawhand,phase,north):
 x,y=h
 # bow is viewed near edge along north/south firing axis; asymmetric limbs due camera.
 sign=-1 if north else 1
 pts=[(x-14,y-21),(x-19,y-11),(x-11,y-2),(x,y),(x+11,y+2),(x+19,y+10),(x+14,y+20)]
 d.line(pts,fill=OUT,width=6,joint='curve'); d.line(pts,fill=GOLD,width=3,joint='curve')
 d.line([(x-14,y-21),drawhand,(x+14,y+20)],fill='#f6ead0',width=1)
 # foreshortened arrow: clear direction, not side facing.
 if phase!=2:
  ytip=y+sign*(27 if phase==1 else 19)
  d.line([(x,y-sign*6),(x,ytip)],fill='#e1d0a3',width=2)
  poly(d,[(x,ytip+sign*5),(x-3,ytip-sign*1),(x+3,ytip-sign*1)],STEEL)
def staff(d,h,tip):
 x,y=h; gx,gy=tip
 dx,dy=gx-x,gy-y;L=max(math.hypot(dx,dy),1);u=(dx/L,dy/L)
 a=(round(x-u[0]*32),round(y-u[1]*32)); b=(gx,gy)
 d.line([a,b],fill=OUT,width=6); d.line([a,b],fill='#a3693e',width=3)
 d.line([(x,y),b],fill='#e8ae55',width=2)
 d.line([(gx-7,gy-5),(gx-4,gy+6),(gx+5,gy+6),(gx+8,gy-5)],fill=OUT,width=4)
 d.line([(gx-7,gy-5),(gx-4,gy+6),(gx+5,gy+6),(gx+8,gy-5)],fill=GOLD,width=2)
 poly(d,[(gx,gy-9),(gx+6,gy-2),(gx+3,gy+4),(gx-4,gy+4),(gx-6,gy-2)],OUT)
 poly(d,[(gx,gy-7),(gx+4,gy-2),(gx+2,gy+2),(gx-3,gy+2),(gx-4,gy-2)],'#6887cf')
 poly(d,[(gx,gy-6),(gx,gy+1),(gx-3,gy-2)],'#e0f6ff')
# real poses [left hand/right hand, weapon tip] in 160x128 anchored at (80,128)
# For rear, hands and projected weapon remain lateral to head, behind torso.
POSE={
(0,0):[((57,68),(105,53),(123,14)),((61,80),(105,82),(100,124)),((55,74),(103,86),(130,111))],
(0,1):[((55,70),(112,55),(135,14)),((58,70),(113,42),(116,1)),((62,73),(113,73),(139,41))],
(1,0):[((71,66),(101,77),(101,99)),((79,76),(96,77),(96,104)),((61,82),(102,82),(102,105))],
(1,1):[((58,56),(94,55),(94,28)),((59,48),(98,42),(98,15)),((57,70),(104,65),(104,43))],
(2,0):[((64,66),(104,60),(108,35)),((71,81),(99,85),(104,107)),((55,77),(106,74),(115,56))],
(2,1):[((57,70),(110,64),(116,25)),((65,54),(112,47),(121,12)),((59,73),(111,67),(126,43))]
}
keys=[]
for role in range(3):
 for north in range(2):
  src=Image.open(P/(BASE[role][north]+'.png')).convert('RGBA')
  m=Image.new('L',src.size);md=ImageDraw.Draw(m);md.polygon(MASK[role][north],fill=255)
  # Remove every remnant of the idle weapon outside body, before adding posed gear.
  if role==0 and north:md.polygon([(62,67),(86,67),(86,128),(59,128),(59,104),(64,91)],fill=0)
  if role==1:
   if north:md.polygon([(0,43),(17,43),(16,72),(12,90),(0,96)],fill=0)
   else:md.polygon([(68,41),(83,41),(83,115),(70,115),(72,98),(70,79),(68,61)],fill=0)
  if role==2:md.polygon([(71,22),(91,22),(91,78),(76,85),(68,76),(69,57),(67,44),(65,33)],fill=0)
  src.putalpha(ImageChops.multiply(src.getchannel('A'),m))
  x0=80-ROOT[role][north]
  for phase,(lh,rh,tip) in enumerate(POSE[(role,north)]):
   im=Image.new('RGBA',(160,128));d=ImageDraw.Draw(im)
   left_sh=(61,52 if role<2 else 59);right_sh=(98,52 if role<2 else 59)
   le=(min(lh[0]-5,58),round((left_sh[1]+lh[1])*.5+3));re=(max(rh[0]+4,102),round((right_sh[1]+rh[1])*.5+4))
   # Rear weapons and arms mostly occluded by the back, but tip must remain legible.
   if north:
    arm(d,role,left_sh,le,lh);arm(d,role,right_sh,re,rh)
   # Contact stance: asymmetric weight transfer. Legs widen toward boots and
   # shoulder/hips counter-turn by a few source pixels; head/hair stays original.
   posed=Image.new('RGBA',(src.width+16,128))
   for y in range(128):
    row=src.crop((0,y,src.width,y+1))
    shoulder=(1 if north else -1)*(3 if phase==1 else (1 if phase==2 else -1))*max(0,1-abs(y-58)/33)
    spread=(5 if phase==1 else (2 if phase==2 else 0))*max(0,(y-89)/38)
    shift=round(shoulder)
    target_w=src.width+round(2*spread)
    if target_w!=src.width:row=row.resize((target_w,1),Image.Resampling.NEAREST)
    posed.alpha_composite(row,(8+shift-round(spread),y))
   im.alpha_composite(posed,(x0-8,0))
   d=ImageDraw.Draw(im)
   if not north:
    arm(d,role,left_sh,le,lh);arm(d,role,right_sh,re,rh)
    if role==0:sword(d,rh,tip)
    if role==1:bow(d,rh,lh,phase,False)
    if role==2:staff(d,rh,tip)
    # Repaint grip atop tool handle.
    x,y=rh; d.ellipse((x-4,y-3,x+3,y+3),fill=OUT);d.ellipse((x-3,y-2,x+2,y+2),fill=SKIN)
   else:
    arm(d,role,right_sh,re,rh)
    if role==0:sword(d,rh,tip)
    if role==1:bow(d,rh,lh,phase,True)
    if role==2:staff(d,rh,tip)
    # hand physically attached to visible lateral wrist, not drawn over hood/head.
    if rh[0]>=100:
     x,y=rh; d.ellipse((x-3,y-3,x+3,y+3),fill=OUT);d.ellipse((x-2,y-2,x+2,y+2),fill=SKIN)
   key=f'heroAttack{role}_{"b" if north else "f"}{phase}'
   im.save(P/(key+'.png'))
   keys.append(dict(key=key,source=BASE[role][north],hand=rh,gem=tip,sha256=hashlib.sha256((P/(key+'.png')).read_bytes()).hexdigest()))
Path('attack_manifest.json').write_text(json.dumps(keys,indent=2))
# original size 128, enlarged contact sheet for inspection only
o=Image.new('RGB',(6*164,3*150),'#39424a');d=ImageDraw.Draw(o)
for idx,k in enumerate(keys):
 r=idx//6;c=idx%6;i=Image.open(P/(k['key']+'.png'));o.paste(i,(c*164,r*150),i);d.text((c*164+4,r*150+129),k['key'],fill='white')
o.save('authored_sheet.png')
