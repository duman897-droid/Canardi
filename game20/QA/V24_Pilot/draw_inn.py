from PIL import Image,ImageDraw
import pathlib, math, json, sys, os
from collections import Counter
import numpy as np
HERE=pathlib.Path(__file__).resolve().parent
SRC=pathlib.Path(sys.argv[1]) if len(sys.argv)>1 else HERE.parent.parent/'canardi_v23_pilot/game20/art/v23_palette_r2b/house2_220x220.png'
base=Image.open(SRC).convert('RGBA')
A=base.getchannel('A')
im=base.copy()
C={
'ink':'211d1c','wood0':'3a302a','wood1':'55463a','wood2':'78634e','wood3':'a4896d','wood4':'c4af90',
'stone0':'343941','stone1':'515963','stone2':'75808c','stone3':'9ba3ab','stone4':'c1c9cd',
'earth0':'433a32','earth1':'695344','earth2':'8c735a','earth3':'b59b7b','earth4':'d9c3a1',
'roof0':'412b29','roof1':'6e413b','roof2':'a65d57','roof3':'ce7870','roof4':'e4a795',
'slate0':'333245','slate1':'4d5071','slate2':'6979a0','slate3':'91a2be',
'gold0':'594833','gold1':'80694c','gold2':'ae925f','gold3':'d4b477','gold4':'ede0a0',
'leaf0':'263e2d','leaf1':'385b3e','leaf2':'4f7d4c','leaf3':'6ca35f'}
WARM=os.environ.get("INN_ROOF","slate")=="terracotta"
if WARM:
 C.update({'slate0':C['roof0'],'slate1':C['roof1'],'slate2':C['roof2'],'slate3':C['roof3']})
def col(n): return '#'+C[n]
def paint(poly,color):
 d=ImageDraw.Draw(im); d.polygon(poly,fill=col(color))
def line(pts,color,width=1):
 ImageDraw.Draw(im).line(pts, fill=col(color),width=width)
def box(coords,color): ImageDraw.Draw(im).rectangle(coords,fill=col(color))
def clipped(poly,draw):
 global im
 prev=im.copy(); draw()
 mask=Image.new('L',im.size,0); ImageDraw.Draw(mask).polygon(poly,fill=255)
 im=Image.composite(im,prev,mask)
# new slate shingle geometry is native hand-authored pixel clusters rather than resampling
# projection of the original hipped roof: ridge (39,13)-(86,5), fall toward southeast facade.
roofpoly=[(30,20),(39,15),(55,12),(85,5),(88,6),(106,30),(109,35),(106,38),(48,53),(43,47)]
def roof():
 paint(roofpoly,'slate1')
 # each course is a specific roof-coordinate repeated mortar joint; stagger joins,
 # use alternating material colors in larger clusters, limited highlights.
 for j in range(10 if WARM else 8):
  step=4 if WARM else 5
  tile=6 if WARM else 8
  y=16+j*step
  def f(x): return round(y-(x-39)*0.225)
  for i,x in enumerate(range(22-(j%2)*(tile//2),116,tile)):
   x1=x+tile-1
   poly=[(x,f(x)),(x1,f(x1)),(x1+2,f(x1)+4),(x+2,f(x)+4)]
   tone=(['slate2','slate2','slate1','slate2','slate2','slate1','slate1','slate2'] if WARM else ['slate1','slate2','slate1','slate1','slate2','slate1','slate0','slate1'])[(i+3*j)%8]
   paint(poly,tone)
   if (i+j)%3 != 1: line([(x+1,f(x)+1),(x1-1,f(x1)+1)],'slate2' if tone=='slate1' else 'slate3')
   line([(x+2,f(x)+step-1),(x1+2,f(x1)+step-1)],'slate1' if WARM else 'slate0')
   line([(x+1,f(x)+1),(x+2,f(x)+step-2)],'slate0' if not WARM or (i+j)%4==0 else 'slate1')
 # one authored tile repair at right eave, subdued ridge soil/moss
 line([(42,14),(60,10),(83,5),(86,5)],'wood3')
 line([(40,16),(65,11),(86,7)],'slate3')
 line([(35,13),(51,9),(67,5),(86,2)],'slate0',2)
 line([(47,51),(68,46),(88,41),(107,36)],'wood0',2)
 line([(46,50),(68,45),(88,40),(108,35)],'slate2')
clipped(roofpoly,roof)
# front left gable roof/fascia exact outline; deeper edge and timber frame
line([(37,13),(58,8),(85,3)],'slate1',2)
line([(40,13),(60,8),(84,3)],'slate3')
line([(5,40),(26,19),(29,20),(45,47)],'ink',3)
line([(5,39),(26,18),(29,19),(45,46)],'wood2',1)
line([(10,38),(28,22),(43,46)],'wood1',2)
# Dormer: retain original protrusion from x59..85/y18..38; original large roof
# and its side wall are re-authored in native pixels, with a lit front window.
# The left roof plane is broad and visible; the vertical side wall underneath
# gets deeper shadow, and the front gable has warm trim and recessed glass.
paint([(59,24),(65,27),(72,28),(73,36),(68,35),(64,31),(61,28)],'roof0')
paint([(63,27),(70,29),(71,35),(67,33)],'wood1')
line([(64,28),(70,30)],'wood2')
line([(68,33),(71,34)],'wood0')
# front gable and siding plane behind the window: separate outline,
# illuminated triangular face and vertical right edge.
paint([(71,29),(79,21),(84,26),(84,34),(75,37),(71,35)],'wood0')
paint([(73,28),(79,23),(82,27),(82,33),(75,35),(73,34)],'roof2')
paint([(75,28),(79,26),(81,27),(81,33),(75,34)],'wood0')
paint([(76,28),(79,27),(80,28),(80,32),(76,33)],'gold2')
line([(76,28),(78,27)],'gold4')
line([(76,30),(80,29)],'wood0')
line([(78,27),(78,33)],'wood1')
line([(73,35),(82,33)],'wood3')
# protruding twin roof slopes: ridge points toward the front peak; slope
# left projects far back, right slope is a narrow dark lip.
paint([(60,23),(69,16),(79,19),(84,24),(80,25),(73,28),(63,26)],'roof1')
paint([(61,23),(69,17),(78,20),(72,26),(64,25)],'roof2')
line([(61,23),(68,19),(77,21)],'roof3')
line([(65,25),(71,21),(76,22)],'roof3')
line([(59,24),(64,27),(73,29),(79,22),(85,25)],'ink',1)
line([(61,23),(65,26),(73,27),(79,21),(84,24)],'roof3')
line([(70,28),(73,28),(79,22),(84,26)],'wood0')
# Front gable ridge, no floating or oversized triangular black patch.
line([(74,28),(79,23),(83,27)],'wood2')
line([(74,36),(82,34),(84,34)],'roof0')
# chimney restore masonry courses, face north-west lit
paint([(28,6),(33,4),(39,7),(38,19),(35,21),(29,18)],'wood1')
paint([(29,6),(34,5),(35,19),(31,18)],'earth2')
for y in (7,11,15,18):
 line([(29,y),(34,y+1)],'wood0')
 line([(35,y+1),(38,y)],'wood0')
 line([(30,y-1),(33,y)],'earth3')
box((28,4,37,5),'earth3'); line([(28,6),(38,7)],'wood0')
# upper facade timber framing. Windows retain original positions and direction.
# explicit mullion/rim and warm interior contrast; windows are rectangular in their
# own front/right plane, matching the original façade.
def window(poly,inner,bar,ledge):
 paint(poly,'wood0'); paint(inner,'gold3')
 line([inner[0],inner[1]],'gold4')
 line(bar,'wood1',1)
 line(ledge,'wood2',1)
window([(20,32),(26,33),(27,40),(20,39)],[(21,33),(25,34),(25,38),(21,38)],[(23,34),(23,38)],[(19,40),(28,41)])
window([(28,34),(34,36),(35,42),(28,41)],[(29,35),(33,37),(33,40),(29,39)],[(31,36),(31,40)],[(27,42),(36,43)])
# Narrow glass-only edit of existing shuttered casements, no destruction of the original leaves.
for x,y in [(61,49),(81,43),(96,40)]:
 paint([(x,y+1),(x+4,y),(x+4,y+7),(x,y+8)],'wood1')
 paint([(x+1,y+2),(x+3,y+1),(x+3,y+6),(x+1,y+7)],'gold3')
 line([(x+1,y+2),(x+1,y+5)],'gold4')
 line([(x+1,y+4),(x+3,y+3)],'wood2')

# facade horizontal sill boards and raised porch, darker far right edge
line([(47,63),(65,59),(82,55),(100,51)],'wood1')
line([(48,64),(65,60),(82,56),(100,52)],'wood3')
# preserve base door shape and geometry, provide vertical plank clusters at precise doorway
paint([(21,79),(26,76),(31,78),(32,100),(22,99)],'wood0')
paint([(22,80),(26,77),(30,79),(30,98),(22,97)],'wood2')
line([(24,80),(24,97)],'wood1')
line([(27,79),(27,98)],'wood1')
line([(29,87),(29,91)],'wood3')
box((28,90,29,91),'gold3')
line([(19,80),(22,76),(27,73),(33,77),(35,81)],'wood0',2)
line([(19,81),(22,77),(27,74),(32,77)],'wood3')
# porch columns; native stone block clusters:
for x,y0,y1 in [(16,79,100),(34,82,105),(45,78,106),(76,73,96),(103,65,88)]:
 for y in range(y0,y1-1,4):
  line([(x,y),(x,y+2)],'earth3')
  line([(x+1,y),(x+1,y+2)],'earth2')
  line([(x+2,y),(x+2,y+2)],'wood1')
  line([(x,y+3),(x+2,y+3)],'wood0')
# porch front railing: distinct beams and muted highlight, preserve open door sides
line([(49,93),(65,89),(78,86),(99,80)],'wood1',2)
line([(49,92),(65,88),(78,85),(99,79)],'wood3')
line([(53,85),(53,96)],'wood1')
line([(61,83),(61,93)],'wood1')
line([(84,77),(84,88)],'wood1')
line([(93,75),(93,85)],'wood1')
# retain all original native alpha exactly; avoid any color alteration in fully transparent area
im.putalpha(A)
for y in range(im.height):
 for x in range(im.width):
  if A.getpixel((x,y))==0: im.putpixel((x,y),base.getpixel((x,y)))
im.save(HERE/('house2_220x220_terracotta.png' if WARM else 'house2_220x220.png'))
# native-only comparison, nearest scale
bg=(38,44,36,255)
canvas=Image.new('RGBA',(220,110),bg);canvas.alpha_composite(base,(0,0));canvas.alpha_composite(im,(110,0))
canvas.resize((880,440),Image.Resampling.NEAREST).save(HERE/('comparison_terracotta_4x.png' if WARM else 'comparison_native_4x.png'))
def metric(img):
 a=np.asarray(img); rgb=a[:,:,:3]; valid=a[:,:,3]>=128
 ys,xs=np.where(valid)
 r=rgb[valid].astype('float')/255; lum=(r@np.array([.2126,.7152,.0722]))
 sat=(np.max(r,axis=1)-np.min(r,axis=1))/(np.max(r,axis=1)+1e-9)
 return {'opaque_alpha_pixel_count':int(valid.sum()),'solid_bounds':[int(xs.min()),int(ys.min()),int(xs.max()),int(ys.max())],
 'rgb_unique':len(np.unique(rgb[valid],axis=0)), 'horizontal_change_percent':float((np.any(rgb[:,1:]!=rgb[:,:-1],axis=2)&valid[:,1:]&valid[:,:-1]).sum()/(valid[:,1:]&valid[:,:-1]).sum()*100),
 'mean_luminance_0_255':float(lum.mean()*255),'mean_saturation':float(sat.mean())}
out={'baseline':metric(base),'candidate':metric(im),'alpha_identical':list(base.getchannel('A').getdata())==list(im.getchannel('A').getdata()),'changed_nontransparent_rgb':int(((np.asarray(base)[:,:,:3]!=np.asarray(im)[:,:,:3]).any(2)&(np.asarray(A)>0)).sum())}
(HERE/('metrics_terracotta.json' if WARM else 'metrics.json')).write_text(json.dumps(out,indent=2));print(out)
