"""Original native pixel sluice state art. No downloaded or generated-source images."""
from PIL import Image,ImageDraw
import random
from pathlib import Path
out=Path(__file__).resolve().parents[2]/'art'
for state in range(3):
 im=Image.new('RGBA',(64,44));d=ImageDraw.Draw(im)
 r=random.Random(21222)
 # damp earth contact, root-bed contour, small oblique shallow water.
 bed=[(3,28),(11,22),(19,21),(25,16),(36,17),(46,13),(56,18),(60,26),(57,33),(48,37),(32,39),(19,42),(7,38)]
 d.polygon(bed,fill='#263e34')
 d.polygon([(5,28),(16,23),(26,20),(39,20),(46,16),(55,20),(59,26),(53,33),(47,35),(32,37),(18,40),(8,35)],fill='#4e5240')
 basin=[(12,28),(23,25),(31,22),(41,22),(49,19),(54,22),(51,26),(45,28),(38,27),(31,30),(23,34),(14,35),(9,32)]
 d.polygon(basin,fill='#394e48' if state==0 else '#1d6974')
 if state:
  d.polygon([(12,30),(24,28),(32,24),(40,24),(49,21),(52,23),(47,27),(39,26),(30,29),(23,32),(15,34)],fill='#308b91')
  for x,y in [(15,30),(23,29),(31,26),(41,25),(48,23),(22,32),(14,33)]:
   d.line((x,y,x+r.randrange(2,5),y),fill=r.choice(['#60bbad','#8ad4bc','#427f8e']))
 else:
  for x,y in [(15,28),(24,27),(34,25),(43,24),(18,33),(29,29)]:
   d.line((x,y,x+3,y),fill='#976842')
 # hand placed mossy bank rocks, lit upper-left.
 for (x,y,s) in [(5,32,4),(8,25,4),(13,23,4),(22,22,4),(28,18,4),(40,18,5),(47,16,4),(56,22,3),(52,31,5),(43,34,4),(32,36,4),(20,38,4),(10,36,3)]:
  c=r.choice(['#777d67','#6f6d5b','#667b67'])
  d.polygon([(x-s,y),(x-s+1,y-s),(x+1,y-s-1),(x+s,y-2),(x+s-1,y+2),(x,y+3)],fill='#303a32')
  d.polygon([(x-s+1,y-1),(x-s+2,y-s),(x+1,y-s),(x+s-1,y-2),(x,y+1)],fill=c)
  d.line((x-s+2,y-s,x+1,y-s),fill='#a4a17b')
  d.point((x-1,y),fill='#597b42')
 if state==0:
  # tangled roots close the mouth.
  for points in [[(29,9),(26,15),(29,20),(38,25),(42,28)],[(37,8),(37,13),(34,16),(27,21),(25,27)],[(45,10),(43,18),(35,21),(29,30)],[(24,11),(25,17),(20,24),(16,26)]]:
   d.line(points,fill='#342927',width=5)
   d.line(points,fill='#76543a',width=3)
   d.line([(x-1,y-1) for x,y in points],fill='#b28a59',width=1)
  for x,y in [(26,14),(37,17),(43,12),(30,24)]:
   d.rectangle((x,y,x+2,y+1),fill='#b9833e')
 elif state==1:
  # roots curl safely around banks; reeds reappear in open natural feeder.
  for x,y in [(13,24),(23,19),(46,13),(55,30),(21,37),(35,34)]:
   for j in range(5):
    end=(x+r.randrange(-4,5),y-r.randrange(3,9))
    d.line((x,y,*end),fill=r.choice(['#47673a','#72a34c','#9fc563']))
   d.point((x,y),fill='#365239')
  for pts in [[(26,9),(24,14),(17,19)],[(37,10),(40,14),(47,16)]]:
   d.line(pts,fill='#402f25',width=4);d.line(pts,fill='#8a6546',width=2)
 else:
  # Dry-stacked bypass with visible interior water, stone piers supporting a timber lip.
  d.polygon([(17,29),(41,17),(49,18),(25,33)],fill='#263a3d')
  d.polygon([(17,27),(41,15),(45,16),(21,29)],fill='#2e929b')
  for i in range(5):
   x=16+5*i;y=28-2*i
   d.polygon([(x-2,y-2),(x+2,y-5),(x+6,y-4),(x+7,y-1),(x+3,y+1),(x-1,y)],fill='#384345')
   d.polygon([(x-1,y-2),(x+2,y-5),(x+5,y-4),(x+5,y-2),(x+2,y)],fill=r.choice(['#888b78','#9b987f','#777f75']))
   d.line((x+1,y-4,x+4,y-4),fill='#b9b092')
  for x,y in [(39,13),(49,19)]:
   d.polygon([(x-3,y),(x-2,y-8),(x+1,y-10),(x+4,y-8),(x+4,y),(x+1,y+2)],fill='#343b38')
   d.polygon([(x-2,y-1),(x-1,y-8),(x+1,y-9),(x+2,y-8),(x+2,y)],fill='#92917b')
   d.point((x-1,y-8),fill='#c2b697')
  d.polygon([(37,5),(41,4),(53,11),(52,14),(47,14),(36,8)],fill='#56402d')
  d.line([(37,5),(41,4),(52,11)],fill='#b08c5f',width=2)
 im.save(out/f'rootDebt{state}.png')
