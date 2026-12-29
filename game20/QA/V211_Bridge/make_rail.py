"""Derive an exact-source-pixel foreground bridge rail from the project's own house3.
No repaint, crop alignment change or third-party asset. Keep deck, rear posts and understructure
in ground layer; only nearest rail geometry can cover an actor.
"""
from pathlib import Path
from PIL import Image,ImageDraw
import numpy as np
ART=Path(__file__).resolve().parents[2]/'art'
src=Image.open(ART/'house3.png').convert('RGBA')
assert src.size==(544,250)
mask=Image.new('L',src.size,0);d=ImageDraw.Draw(mask)
# Foreground post silhouettes, selected from the original sprite (not reinterpreted art).
# Precise 544×250 source coordinates; post bottoms retained, deck gaps excluded.
d.polygon([(7,83),(13,82),(20,87),(22,96),(23,126),(29,130),(37,133),(36,145),(36,211),(34,231),(30,244),(8,247),(2,239),(1,220),(1,143),(3,132),(9,126),(9,96)],fill=255)
d.polygon([(138,131),(143,124),(150,122),(157,124),(162,130),(161,141),(161,163),(167,171),(167,184),(165,225),(162,241),(151,246),(138,244),(133,237),(133,192),(134,176),(140,165),(140,143)],fill=255)
d.polygon([(260,130),(265,122),(272,121),(281,125),(284,132),(282,143),(282,163),(287,171),(288,184),(287,226),(285,241),(273,246),(260,244),(257,238),(257,190),(257,174),(261,163),(261,143)],fill=255)
d.polygon([(380,131),(385,124),(392,123),(399,125),(403,132),(402,142),(402,165),(408,172),(409,184),(407,225),(403,241),(392,246),(381,244),(376,237),(375,191),(377,174),(382,164),(382,143)],fill=255)
d.polygon([(518,89),(525,83),(532,84),(538,89),(537,97),(537,126),(543,132),(543,232),(539,243),(529,248),(517,245),(511,237),(508,211),(508,150),(510,133),(516,128),(518,97)],fill=255)
# Nearest rope centerline and edging; only narrow actual suspended rails, never the wooden walkway.
for pts in [[(26,140),(43,145),(65,149),(84,151),(105,148),(126,144),(141,139)],
            [(160,140),(179,145),(205,150),(224,151),(244,147),(263,140)],
            [(282,140),(302,146),(326,150),(345,151),(367,146),(382,140)],
            [(402,140),(421,146),(447,151),(465,151),(488,147),(513,141)]]:
    d.line(pts,fill=255,width=8,joint='curve')
# Exact RGBA sample from source. Alpha zero outside the manually isolated rail polygons.
a=np.asarray(src).copy();m=np.array(mask)>0
a[~m]=0
out=Image.fromarray(a,'RGBA')
out.save(ART/'house3Rail.png',optimize=True)
print('FORE_RAIL',np.count_nonzero(a[:,:,3]),'of',np.count_nonzero(np.asarray(src)[:,:,3]),'opaque pixels')
