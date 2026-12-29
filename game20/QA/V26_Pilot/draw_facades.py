"""Original pixel-cluster facade corrections, V25 prebaked source.
No filtering or external assets. Preserve source dimensions/RGBA alpha byte-for-byte.
Run from any cwd; outputs beside script. Existing silhouettes/details kept where valid.
"""
from pathlib import Path
from PIL import Image,ImageDraw
import numpy as np,json,math
P=Path(__file__).resolve().parent
SRC=P.parent/'integrated/game20/art/v23_palette_r2b'
names=['house0_204x202','house1_212x206','housePilot0_180x178','housePilot2_190x190']
rr={
'w':['3a302a','55463a','78634e','a4896d','c4af90'],
'e':['433a32','695344','8c735a','b59b7b','d9c3a1'],
's':['343941','515963','75808c','9ba3ab','c1c9cd'],
'g':['263e2d','385b3e','4f7d4c','6ca35f','a2cf73'],
'b':['333245','4d5071','6979a0','91a2be','bbc8d7'],
'r':['412b29','6e413b','a65d57','ce7870','e4a795'],
'y':['594833','80694c','ae925f','d4b477','ede0a0'],
'i':['211d1c'] }
def rgb(c): return '#'+rr[c[0]][int(c[-1])]
def poly(pts,c): ImageDraw.Draw(im).polygon(pts,fill=rgb(c))
def line(pts,c,w=1): ImageDraw.Draw(im).line(pts,fill=rgb(c),width=w)
def box(xy,c): ImageDraw.Draw(im).rectangle(xy,fill=rgb(c))
def clip(pts,func,exclude=()):
 global im
 before=im.copy();func()
 m=Image.new('L',im.size,0);d=ImageDraw.Draw(m);d.polygon(pts,fill=255)
 for shape in exclude:d.polygon(shape,fill=0)
 im=Image.composite(im,before,m)
def shingle(pts,ramp,origin,slope,tile=6,step=4,exclude=(),bright=False):
 """Authored discrete roof material; aligned joints along existing pitch and
 projected rows, staggered joins. Only face in mask painted. """
 def render():
  poly(pts,ramp+'1')
  left=min(x for x,y in pts)-tile-2;right=max(x for x,y in pts)+tile
  yrow=origin[1]-step*4
  for j in range(30):
   y=yrow+j*step
   def f(x):return round(y+slope*(x-origin[0]))
   for i,x in enumerate(range(left-(j%2)*(tile//2),right,tile)):
    z=x+tile-1
    shade=2 if bright or (i+j)%4!=0 else 1
    poly([(x,f(x)),(z,f(z)),(z+2,f(z)+step-1),(x+2,f(x)+step-1)],ramp+str(shade))
    line([(x+1,f(x)+1),(z-1,f(z)+1)],ramp+str(min(3,shade+1)) if (i+2*j)%3!=0 else ramp+str(shade))
    line([(x+2,f(x)+step-1),(z+2,f(z)+step-1)],ramp+'1')
    line([(x,f(x)),(x+2,f(x)+step-1)],ramp+'0' if (i+j)%4==0 else ramp+'1')
 clip(pts,render,exclude)
def outline(pts,c1,c2):
 line(pts,c1,2);line([(x,y-1) for x,y in pts],c2)
def window(x,y,w=7,h=9,side=-1):
 # projected frame around warm inset glass, narrow mullion, sill
 r=round(side*w*.25)
 poly([(x,y),(x+w,y+r),(x+w,y+h+r),(x,y+h)],'w0')
 poly([(x+1,y+1),(x+w-1,y+r+1),(x+w-1,y+h+r-1),(x+1,y+h-1)],'y2')
 line([(x+1,y+1),(x+w-1,y+r+1)],'y4')
 line([(x+1,y+2),(x+1,y+h-2)],'y3')
 line([(x+w//2,y+r//2+1),(x+w//2,y+h+r//2-1)],'w1')
 line([(x,y+h//2),(x+w,y+h//2+r)],'w1')
 line([(x-1,y+h+1),(x+w+1,y+h+r+1)],'w3')
def masonry_column(x,ytop,ybot,w=4):
 for y in range(ytop,ybot,4):
  box((x,y,x+w-1,min(y+2,ybot)),'e2');line([(x,y),(x+w-2,y)],'e3')
  line([(x+w-1,y),(x+w-1,min(y+3,ybot))],'w1')
  if y+3<=ybot: line([(x,y+3),(x+w-1,y+3)],'w0')
def door(x,y,w,h):
 # inset timber planks, rounded jamb at the already-existing threshold
 poly([(x,y+3),(x+3,y),(x+w-2,y+1),(x+w,y+4),(x+w,y+h),(x,y+h)],'w0')
 poly([(x+2,y+4),(x+4,y+2),(x+w-3,y+2),(x+w-2,y+5),(x+w-2,y+h-1),(x+2,y+h-1)],'w2')
 for xx in range(x+4,x+w-2,3):line([(xx,y+4),(xx,y+h-1)],'w1')
 line([(x,y+3),(x+3,y),(x+w-2,y+1)],'w3')
 box((x+w-4,y+h//2,x+w-3,y+h//2+1),'y3')
def moss(pts):
 for x,y,k in pts:
  poly([(x,y),(x+2,y-1),(x+k,y),(x+k-1,y+2),(x+2,y+2)],'g1')
  line([(x+1,y),(x+3,y)],'g2')
  if k>4:line([(x+3,y+1),(x+5,y)],'g3')
def awning(pts,x0,y0,width,slope=0.35,ramp='g'):
 def render():
  poly(pts,'y1')
  for i in range(0,width,5):
   x=x0+i;y=round(y0+i*(-0.30))
   poly([(x,y),(x+4,y-1),(x+15,y+8),(x+10,y+10)],ramp+'2' if (i//5)%2 else 'y4')
   tone=ramp+'0' if(i//5)%2 else 'y2'
   line([(x+1,y),(x+11,y+7)],ramp+'3' if(i//5)%2 else 'y3')
   line([(x+9,y+9),(x+14,y+7)],tone)
   line([(x+10,y+10),(x+15,y+8)],tone)
   line([(x+10,y+11),(x+15,y+9)],ramp+'1' if(i//5)%2 else 'y3')
  line([pts[-1],pts[-2]],'w0')
 clip(pts,render)
def house_shop(pilot):
 if pilot:
  roof=[(25,18),(37,13),(65,2),(70,6),(87,31),(43,49)]
  dormer=[(43,12),(51,12),(68,22),(70,34),(60,40),(50,32),(46,26)]
  shingle(roof,'b',(30,18),-.30,exclude=(dormer,))
  outline([(26,19),(65,3)],'b0','b2')
  outline([(43,49),(86,33)],'w0','b2')
  # Existing dormer broad upper-side plane only; preserve gable/window.
  shingle([(43,13),(48,12),(63,19),(57,28),(48,26),(44,23)],'b',(47,18),.30,tile=5,step=4)
  outline([(44,23),(48,27),(57,29),(63,20)],'w0','b2')
  # Door, posts, distinctive cream/cinnabar awning, warm windows.
  awning([(56,43),(70,40),(85,46),(78,53),(66,54)],56,43,25,ramp='r')
  door(53,61,10,18)
  masonry_column(39,61,86,4);masonry_column(64,61,77,3)
  window(16,34,5,7,1);window(24,36,5,7,1)
  moss([(38,36,4),(39,40,6),(43,43,5),(48,46,3)])
 else:
  roof=[(26,20),(44,13),(72,2),(76,7),(98,36),(48,58)]
  dormer=[(48,14),(56,13),(76,24),(80,39),(67,47),(57,40),(52,32)]
  shingle(roof,'g',(28,20),-.30,exclude=(dormer,))
  outline([(25,20),(72,3)],'g0','g2')
  outline([(48,58),(98,38)],'w0','g2')
  shingle([(48,15),(55,14),(73,22),(65,33),(56,31),(49,26)],'g',(51,19),.25,tile=5,step=4)
  outline([(49,26),(56,31),(65,33),(73,22)],'w0','g2')
  moss([(37,28,6),(44,34,5),(44,43,8),(47,48,7),(52,52,5),(84,30,5),(72,38,3)])
  awning([(65,48),(82,45),(97,52),(91,59),(78,60)],65,48,25,ramp='g')
  door(61,68,12,20)
  masonry_column(46,68,98,4);masonry_column(72,67,87,3)
  window(19,39,6,9,1);window(27,41,5,8,1)
def forge():
 # Main slate face, forge rear/left roof, right lean-to; tall chimney
 # explicitly masked out and rebuilt beside existing warm stone hearth.
 ch=[(69,1),(81,1),(84,6),(85,49),(79,55),(70,51),(69,17)]
 roof=[(30,25),(71,8),(82,9),(98,36),(55,54)]
 shingle(roof,'b',(33,25),-.31,tile=6,step=4,exclude=(ch,))
 outline([(31,24),(69,9)],'b0','b2')
 outline([(55,52),(70,47)],'w0','b2')
 shingle([(8,43),(25,45),(48,51),(24,66),(0,59)],'b',(7,44),.18,tile=6,step=4)
 outline([(1,58),(24,65),(48,51)],'w0','b2')
 shingle([(86,39),(99,44),(105,50),(93,58),(85,55)],'b',(84,41),.28,tile=5,step=4)
 outline([(86,54),(93,58),(104,51)],'w0','b2')
 # Existing masonry chimney geometry; stepped brick runs.
 poly([(70,6),(77,8),(83,6),(84,47),(78,52),(71,48)],'r1')
 poly([(70,6),(76,9),(76,49),(71,47)],'r2')
 poly([(77,9),(82,7),(83,47),(78,50)],'r1')
 for y in range(10,49,4):
  line([(70,y),(76,y+2)],'r0');line([(77,y+2),(83,y)],'r0')
  line([(71,y-1),(75,y+1)],'r3')
  x=72 if y%8 else 74
  line([(x,y+1),(x,y+3)],'r1')
  line([(79 if y%8 else 81,y+1),(79 if y%8 else 81,y+3)],'r0')
 paint=poly
 paint([(69,4),(75,1),(82,2),(84,5),(78,8),(72,7)],'r2')
 paint([(72,4),(76,3),(80,4),(78,6),(74,5)],'i0')
 line([(71,3),(75,1),(81,2)],'e3')
 line([(69,5),(73,7),(78,8),(84,5)],'r3')
 line([(70,8),(76,11),(83,8)],'r0')
 # Small timber gable window, exposed beam and load bearing posts,
 # original open hearth/anvil/log pile left untouched.
 window(29,36,6,8,1);window(36,39,4,7,1)
 masonry_column(58,66,87,5);masonry_column(84,58,89,4)
 line([(18,66),(31,58),(45,53)],'w0',2)
 line([(18,65),(31,57),(45,52)],'w3')
def manor():
 roof=[(26,19),(35,12),(75,3),(79,4),(94,29),(42,43)]
 dormer=[(49,10),(57,10),(74,21),(74,33),(62,35),(54,32),(49,26)]
 shingle(roof,'b',(35,12),-.23,exclude=(dormer,),tile=6,step=4)
 outline([(34,12),(75,3)],'b0','b3')
 outline([(42,43),(94,30)],'w0','b2')
 # recreate protruding dormer, retain front window in exact position.
 poly([(50,20),(56,24),(62,25),(64,31),(59,32),(55,27)],'w0')
 poly([(53,23),(60,26),(61,30),(57,28)],'w1')
 poly([(62,24),(67,18),(73,23),(73,29),(66,32),(62,30)],'w0')
 poly([(64,24),(67,20),(71,24),(71,28),(66,30),(64,29)],'e2')
 shingle([(50,17),(58,10),(68,16),(74,22),(69,22),(62,26),(55,23)],'b',(51,18),.24,tile=5,step=4)
 outline([(50,18),(55,23),(62,26),(68,18),(74,23)],'w0','b2')
 line([(63,25),(68,20),(72,24)],'w3')
 window(65,24,5,7,-1)
 window(17,28,5,8,1);window(24,30,5,7,1)
 # bright upper casement panes, existing surrounding vegetation untouched
 for x,y in [(52,41),(67,37),(80,34)]:
  window(x,y,4,8,-1)
 door(21,71,9,16)
 masonry_column(15,71,88,3);masonry_column(37,69,93,4)
 line([(43,79),(55,76),(75,71),(88,67)],'w0',2)
 line([(43,78),(55,75),(75,70),(88,66)],'w3')
def metrics(base,new):
 a=np.asarray(base);b=np.asarray(new)
 def m(z):
  v=z[:,:,3]>=128;r=z[:,:,:3]/255.;q=r[v]
  return {'size':list(z.shape[:2][::-1]),'visible':int(v.sum()),'colors':len(np.unique(z[:,:,:3][v],axis=0)), 'horizontalChangePct':round(float(np.sum((z[:,1:,:3]!=z[:,:-1,:3]).any(2)&v[:,1:]&v[:,:-1])/np.sum(v[:,1:]&v[:,:-1])*100),3),'meanLum255':round(float((q@np.array([.2126,.7152,.0722])).mean()*255),3), 'meanSat':round(float(((q.max(1)-q.min(1))/(q.max(1)+1e-9)).mean()),4)}
 return {'before':m(a),'after':m(b),'exactAlpha':bool(np.array_equal(a[:,:,3],b[:,:,3])),'changedVisibleRGB':int(((a[:,:,:3]!=b[:,:,:3]).any(2)&(a[:,:,3]>0)).sum())}
allm={}
out=Image.new('RGBA',(900,1420),(38,44,36,255)); dd=ImageDraw.Draw(out)
for i,n in enumerate(names):
 base=Image.open(SRC/(n+'.png')).convert('RGBA')
 im=base.copy()
 if i==0:house_shop(False)
 elif i==1:forge()
 elif i==2:house_shop(True)
 else:manor()
 im.putalpha(base.getchannel('A'))
 a=np.array(im);b=np.array(base);a[b[:,:,3]==0]=b[b[:,:,3]==0];im=Image.fromarray(a)
 im.save(P/(n+'.png'))
 allm[n]=metrics(base,im)
 for k,img in enumerate([base,im]):
  out.alpha_composite(img.resize((img.width*3,img.height*3),Image.Resampling.NEAREST),(60+k*440,i*350+25))
 dd.text((20,i*350+5),n+'  baseline / candidate',fill='white')
out.save(P/'native_ab.png');(P/'metrics.json').write_text(json.dumps(allm,indent=2));print(json.dumps(allm,indent=2))
