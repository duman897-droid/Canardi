"""Original local hand-pixel root relief and stone materials; no new assets."""
from PIL import Image,ImageDraw
from pathlib import Path
import math,numpy as np
ROOT=Path(__file__).resolve().parents[2];ART=ROOT/'art'
# Upper-left directional palette: dark split bark -> warm wood ridge -> muted living moss.
BARK=[(31,35,32),(48,47,35),(71,61,40),(105,81,46),(134,104,59)]
MOSS=[(42,59,42),(57,77,47),(78,96,53),(101,113,63)]
def vine(d,pts,width=5,accent=True):
 d.line(pts,fill=BARK[0],width=width+2,joint='curve')
 d.line(pts,fill=BARK[2],width=width,joint='curve')
 d.line([(x-1,y-1) for x,y in pts],fill=BARK[3],width=max(1,width//3),joint='curve')
 if accent:
  for j,(x,y) in enumerate(pts[1:-1]):
   if j%2==0:d.point((x-2,y-1),fill=BARK[4])
def moss(d,x,y,size=9):
 d.polygon([(x-size//2,y+2),(x-size//2+1,y-1),(x-2,y-2),(x,y-4),(x+3,y-2),(x+size//2,y),(x+size//2-2,y+2)],fill=MOSS[0])
 d.line([(x-size//2+1,y),(x-2,y-2),(x+1,y-2),(x+3,y-1)],fill=MOSS[2],width=1)
 d.point((x-1,y-2),fill=MOSS[3])
# Preserve original pillar alpha and silhouette; cap bevel, fissures, actual winding root.
p=ART/'vaultPillar1.png';orig=Image.open(p).convert('RGBA')
alpha=orig.getchannel('A')
out=orig.copy();d=ImageDraw.Draw(out)
# Crisp small patches imply stone slab faces; only native source alpha is retained.
d.polygon([(8,14),(13,11),(19,10),(24,14),(20,18),(13,18)],fill=(121,123,99,255))
d.polygon([(23,9),(27,8),(36,12),(36,15),(30,17),(24,14)],fill=(103,108,94,255))
d.line([(9,14),(15,11),(19,10)],fill=(162,152,114,255))
d.line([(20,14),(24,15),(28,14)],fill=(78,83,73,255))
d.line([(17,17),(16,19),(20,20)],fill=(76,80,69,255))
# Stone courses on left face and recessed relief on right; keep dark underhang.
d.line([(12,30),(18,32),(23,31)],fill=(117,117,88,255))
d.line([(12,41),(19,43),(23,42)],fill=(118,115,89,255))
d.line([(13,51),(17,53),(24,54)],fill=(107,109,86,255))
d.line([(32,36),(36,33),(39,33)],fill=(66,76,66,255))
d.line([(31,49),(35,46),(39,45)],fill=(60,68,61,255))
# RGB-only root overlays clipped by exact original alpha.
rgb=out.convert('RGB');dr=ImageDraw.Draw(rgb)
vine(dr,[(29,17),(27,24),(29,29),(25,36),(26,44),(22,51),(24,59),(29,63)],3)
vine(dr,[(26,44),(19,47),(14,49),(11,55)],2,False)
vine(dr,[(27,25),(33,29),(36,34)],1,False)
for x,y,z in [(9,14,6),(22,20,6),(24,39,6),(19,55,7),(31,63,8),(10,63,8)]:moss(dr,x,y,z)
rgb.putalpha(alpha);rgb.save(p,optimize=True)
# Each hall uses the same floor/geometry. Relief decorates only side walls and
# upper/lower corners beyond the physically walkable rectangle [78..562]×[69..283].
# No central inlay/telegraph, gate, torch or playable floor art is rewritten.
layout=[
 # Entry roots: timber fibres break through old foundation.
 [[(38,19),(38,35),(53,52),(60,70),(55,86),(58,104)],[(29,320),(44,300),(59,280),(56,260),(61,247)]],
 # Gallery: long damp sheaths stand beside channels, capped with moss shelves.
 [[(50,17),(45,35),(58,52),(55,76),(63,92),(58,114),(66,135)],[(36,327),(48,306),(62,285),(60,265),(53,246),(61,227),(54,210)]],
 # Seal: twisted encroachment framing older masonry, doesn't enter rune or doorway.
 [[(55,18),(47,33),(54,48),(61,62),(53,83),(63,99),(58,118)],[(40,330),(47,308),(61,291),(55,274),(65,259),(57,237),(62,220)]],
]
for stage in range(3):
 p=ART/f'vaultHall1_{stage}.png';start=Image.open(p).convert('RGB');out=start.copy();d=ImageDraw.Draw(out)
 for side in [0,1]:
  for j,pts0 in enumerate(layout[stage]):
   pts=[(x if side==0 else 639-x,y+(0 if side==0 else (j*4-3))) for x,y in pts0]
   vine(d,pts,5 if stage==2 else 4)
   for n in range(2,len(pts)-1,2):
    x,y=pts[n];sgn=1 if side==0 else -1
    branch=[(x,y),(x-sgn*(8+(n%3)*2),y+(-8 if j==0 else 8)),(x-sgn*(13+n%4),y+(-14 if j==0 else 14))]
    vine(d,branch,2,False)
    moss(d,x-sgn*4,y+2,8+(n%2)*2)
  # Irregular moss ledges, tiny bright ends follow top-left tone rather than neon.
  for j in range(5):
   x=(65 if side==0 else 574)+(j%3-1)*3
   y=[96,134,198,235,272][j]+side*4+stage%2*5
   moss(d,x,y,11 if stage==1 else 7)
 # Clip to non-walkable border. Avoid actual north/south central gate art completely.
 old=np.asarray(start);changed=np.asarray(out).copy();yy,xx=np.indices((352,640))
 mask=(xx<76)|(xx>563)
 changed=np.where(mask[:,:,None],changed,old)
 Image.fromarray(changed,'RGB').save(p,optimize=True)
 print(p.name,int(np.any(changed!=old,axis=2).sum()),'native border pixels')
