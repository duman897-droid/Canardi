#!/usr/bin/env python3
"""V26 manual native paintover: fountain + local bazaar canvas.
Input rasters extracted by unchanged V25 Painter.baked() in isolated probe.
All output RGB colors are exact ArtPilot.COLORS (environment) and alpha is identical.
No project file edited; original/ contains exact native baseline, native/ candidates.
"""
from pathlib import Path
from PIL import Image,ImageDraw,ImageFont
from collections import Counter
import numpy as np,json,hashlib
P=Path(__file__).resolve().parent
O=P/'original'; N=P/'native'; PROOF=P/'proof'
N.mkdir(exist_ok=True); PROOF.mkdir(exist_ok=True)
PALETTE=set(["3a302a","55463a","78634e","a4896d","c4af90","433a32","695344","8c735a","b59b7b","d9c3a1","343941","515963","75808c","9ba3ab","c1c9cd","263e2d","385b3e","4f7d4c","6ca35f","a2cf73","2d4652","426d7c","5b94ab","7eb7cc","b2d8df","333245","4d5071","6979a0","91a2be","bbc8d7","412b29","6e413b","a65d57","ce7870","e4a795","594833","80694c","ae925f","d4b477","ede0a0","211d1c"])
R=lambda c:tuple(bytes.fromhex(c))
def rgba(c):return R(c)+(255,)
def fountain():
 old=Image.open(O/'tree5_112x110.png').convert('RGBA')
 im=Image.new('RGBA',old.size,rgba("343941"))
 d=ImageDraw.Draw(im)
 def pol(pts,c):d.polygon(pts,fill=rgba(c))
 def rect(box,c):d.rectangle(box,fill=rgba(c))
 def ln(pts,c,width=1):d.line(pts,fill=rgba(c),width=width)
 def px(points,c):d.point(points,fill=rgba(c))
 # Foundation: darker planes under the upper masonry and behind the two living ivy wings.
 pol([(24,1),(31,1),(44,9),(52,16),(50,28),(46,33),(10,33),(4,25),(4,17),(10,8)],"343941")
 # Rooted clusters of leaves: broad stepped fans, 5 controlled green tones.
 for pts in (
  [(5,15),(8,10),(13,9),(17,14),(16,19),(10,22),(5,19)],
  [(4,21),(8,18),(13,18),(16,23),(13,28),(8,27),(4,24)],
  [(40,12),(44,8),(48,10),(51,14),(50,20),(46,25),(40,20)],
  [(41,21),(46,17),(51,19),(52,23),(48,28),(42,29)],
 ):pol(pts,"263e2d")
 for pts in (
  [(8,11),(12,10),(15,12),(14,16),(11,18),(7,16)],
  [(6,18),(11,16),(14,19),(14,22),(11,24),(6,23)],
  [(8,24),(12,22),(14,24),(13,27),(9,28)],
  [(43,10),(47,10),(49,14),(48,17),(43,16),(41,13)],
  [(46,17),(51,19),(49,23),(45,25),(41,22),(43,19)],
  [(43,24),(48,23),(49,27),(45,30),(41,27)],
 ):pol(pts,"385b3e")
 for pts in (
  [(9,11),(12,11),(13,13),(11,15),(8,14)],[(6,17),(9,17),(11,19),(8,21),(5,20)],
  [(10,23),(13,23),(14,25),(11,27),(8,26)],[(43,12),(46,10),(48,13),(45,15),(42,15)],
  [(45,18),(49,18),(50,20),(48,22),(44,21)],[(43,24),(46,24),(48,26),(45,28),(42,27)],
 ):pol(pts,"4f7d4c")
 ln([(9,11),(11,11),(12,13)],"6ca35f");ln([(6,18),(8,18),(9,19)],"6ca35f")
 ln([(10,24),(12,24)],"6ca35f");ln([(44,11),(46,11),(47,12)],"6ca35f")
 px([(10,10),(8,17),(46,10),(48,18),(11,24)],"a2cf73")
 # Arch pediment: stepped voussoirs (sandstone upper left, cool carved depth right).
 pol([(26,1),(30,1),(37,4),(43,10),(44,16),(41,20),(14,20),(11,15),(15,9),(20,4)],"343941")
 pol([(26,1),(30,1),(34,3),(39,7),(42,11),(42,15),(14,15),(15,11),(19,6),(23,3)],"75808c")
 pol([(26,1),(30,1),(33,3),(30,4),(24,4),(20,7),(17,10),(15,13),(13,15),(14,10),(19,5),(23,3)],"b59b7b")
 ln([(25,1),(29,1),(32,2)],"d9c3a1")
 # Deliberate masonry joints and crest cap.
 ln([(20,5),(22,8)],"515963");ln([(35,4),(33,8)],"515963")
 ln([(17,9),(20,11)],"515963");ln([(39,8),(36,11)],"515963")
 pol([(23,4),(31,4),(35,7),(35,11),(22,11),(20,8)],"695344")
 pol([(24,5),(29,5),(32,7),(32,10),(24,10),(22,8)],"d4b477")
 ln([(24,5),(29,5),(31,7)],"ede0a0")
 rect((26,5,29,9),"ae925f");px([(27,6),(28,6)],"ede0a0")
 # Arch columns and niche; base left/right remain centered under the same water source.
 pol([(14,15),(19,12),(25,11),(31,11),(37,13),(42,17),(42,30),(14,30)],"515963")
 pol([(18,17),(22,14),(26,13),(31,13),(35,15),(38,18),(37,30),(18,30)],"333245")
 pol([(20,18),(24,15),(29,15),(34,17),(36,20),(36,29),(20,29)],"2d4652")
 # Stone arch voussoirs, five distinct planes and compact chiselled seams.
 pol([(14,16),(18,12),(23,11),(24,14),(20,15),(17,19),(14,20)],"b59b7b")
 ln([(14,16),(17,13),(21,12)],"d9c3a1")
 pol([(24,11),(29,11),(33,12),(31,15),(26,14),(24,14)],"a4896d")
 ln([(25,11),(29,11)],"d9c3a1")
 pol([(33,12),(38,14),(42,18),(39,20),(37,17),(31,15)],"75808c")
 ln([(33,13),(37,15),(40,18)],"9ba3ab")
 rect((13,19,17,30),"8c735a");rect((38,19,42,30),"515963")
 rect((13,19,14,30),"b59b7b");rect((38,19,39,30),"9ba3ab")
 for y in (21,26):ln([(13,y),(17,y)],"695344");ln([(38,y),(42,y)],"343941")
 rect((11,29,18,32),"695344");rect((12,29,18,30),"d9c3a1")
 rect((37,29,44,32),"515963");rect((37,29,43,30),"9ba3ab")
 # Relief badge and bronze spout. Bell-shaped emblem preserves the narrative fountain identity.
 pol([(24,17),(31,17),(34,20),(34,24),(31,27),(24,27),(21,24),(21,20)],"343941")
 pol([(24,18),(31,18),(33,20),(32,24),(30,26),(24,26),(22,23),(22,20)],"80694c")
 ln([(24,18),(30,18),(32,19)],"d4b477")
 pol([(27,19),(29,19),(30,21),(30,23),(32,24),(24,24),(26,22),(26,20)],"ae925f")
 rect((27,20,28,22),"d4b477")
 ln([(25,24),(31,24)],"ede0a0")
 rect((27,25,29,25),"594833")
 rect((26,26,30,27),"343941");rect((27,27,29,28),"9ba3ab")
 # Bowl back rim, interior and water: actual cascade is blue, not grass green.
 pol([(10,30),(45,30),(50,32),(53,35),(55,38),(53,42),(49,43),(7,43),(3,41),(0,37),(2,34),(6,32)],"343941")
 pol([(10,31),(43,31),(49,32),(53,35),(51,38),(46,39),(9,39),(4,37),(3,35),(6,33)],"8c735a")
 ln([(4,34),(8,32),(12,31),(19,31)],"d9c3a1")
 ln([(42,31),(47,32),(51,34)],"9ba3ab")
 pol([(11,33),(44,33),(48,34),(50,36),(46,38),(39,39),(13,39),(7,38),(5,36),(8,34)],"2d4652")
 pol([(12,34),(42,34),(47,35),(48,36),(43,38),(35,39),(20,39),(9,37),(8,36)],"426d7c")
 pol([(18,35),(23,33),(31,33),(38,35),(42,37),(34,38),(19,38),(14,37)],"5b94ab")
 # Cascading source x≈28; particle anchor p+(-51..-20) untouched.
 rect((27,28,29,35),"5b94ab");rect((28,28,28,35),"b2d8df")
 ln([(27,30),(27,34)],"7eb7cc");px([(29,32),(28,36),(26,37),(31,37)],"b2d8df")
 ln([(23,37),(25,38),(30,38),(33,37)],"7eb7cc")
 ln([(13,36),(17,36)],"5b94ab");ln([(38,35),(41,35)],"7eb7cc")
 # Front rolled lip, left sunlit rim; segmented masonry edge instead of noisy single pixels.
 pol([(0,37),(5,39),(11,40),(44,40),(51,39),(55,37),(54,41),(50,43),(42,44),(13,44),(5,42),(1,41)],"75808c")
 pol([(0,37),(5,39),(12,40),(44,40),(51,39),(55,37),(53,39),(49,41),(42,42),(14,42),(7,41),(2,39)],"d9c3a1")
 ln([(2,38),(7,40),(13,41),(27,41)],"c4af90")
 ln([(42,41),(50,40),(53,39)],"9ba3ab")
 for x in (9,19,28,38,47):ln([(x,41),(x+1,43)],"8c735a")
 # Real supporting stone drums and a carved central plaque; ground foot unchanged.
 pol([(5,42),(13,44),(42,44),(51,42),(53,47),(51,50),(47,52),(9,52),(4,50),(3,46)],"515963")
 pol([(7,44),(14,45),(42,45),(49,44),(49,48),(45,50),(11,50),(6,48)],"75808c")
 pol([(7,45),(14,46),(22,46),(22,49),(12,49),(7,47)],"b59b7b")
 pol([(34,45),(41,45),(48,44),(48,48),(43,49),(34,49)],"695344")
 rect((17,44,38,49),"594833")
 rect((18,45,37,48),"80694c")
 # Plaque bell mark / engraved line clustered into a clear central design.
 poly=[(27,45),(29,45),(30,47),(32,48),(24,48),(26,47)]
 pol(poly,"d4b477");rect((27,49,29,49),"ae925f")
 ln([(9,44),(10,47),(12,49)],"695344");ln([(44,44),(43,47),(41,49)],"343941")
 # Foundation ground tier and small moss strips.
 pol([(3,47),(8,50),(13,51),(43,51),(49,50),(53,47),(53,49),(49,52),(47,54),(9,54),(6,52),(3,50)],"343941")
 pol([(6,50),(12,51),(43,51),(49,50),(47,52),(11,52),(8,51)],"9ba3ab")
 pol([(10,53),(19,53),(23,54),(10,54)],"4f7d4c")
 pol([(37,52),(44,51),(47,52),(45,54),(39,54)],"385b3e")
 px([(6,48),(8,49),(45,51),(43,52),(11,53)],"6ca35f")
 # Finishing pass: deliberate small material clusters, carved stone bevels,
 # not independent noise. Retain the warm sandstone identity of the old shrine.
 # The crest has a stepped bronze rim and low-relief bell rather than a solid blob.
 ln([(23,5),(21,7),(21,9),(23,11)],"594833")
 ln([(32,5),(34,7),(34,10)],"80694c")
 ln([(24,6),(24,8),(26,10)],"b59b7b")
 ln([(31,7),(31,9),(29,10)],"ae925f")
 rect((26,5,28,6),"ede0a0")
 pol([(26,7),(29,7),(30,9),(25,9)],"d4b477")
 px([(27,10),(29,10)],"594833")
 # Dark engraved mortar joints relieve the two broad arch planes.
 ln([(18,10),(20,10),(21,8)],"695344")
 ln([(35,9),(38,10),(39,13)],"515963")
 ln([(16,16),(18,16),(19,14)],"80694c")
 ln([(22,12),(24,13)],"695344")
 ln([(34,14),(36,16)],"343941")
 ln([(40,18),(40,20)],"9ba3ab")
 # Niche carved rim gets a muted copper-red, matching village roof accents
 # and isolating the bronze badge from the water.
 ln([(18,18),(19,16),(22,15),(24,14)],"6e413b")
 ln([(31,14),(34,15),(37,18)],"412b29")
 ln([(19,19),(19,25),(18,28)],"6e413b")
 ln([(36,19),(36,26),(37,28)],"412b29")
 px([(20,17),(22,16),(18,25)],"a65d57")
 # Badge highlights, not larger white dots; the bell remains readable at 1x.
 ln([(24,20),(25,19),(27,18)],"d4b477")
 ln([(30,19),(31,21),(31,23)],"594833")
 px([(27,20),(28,20),(25,24)],"ede0a0")
 px([(30,23),(29,26)],"695344")
 # Three stone block facets on left/right support. Weathered top edges.
 ln([(13,20),(16,20)],"d9c3a1")
 ln([(14,22),(16,22),(16,24)],"a4896d")
 ln([(14,28),(16,28)],"b59b7b")
 ln([(39,22),(41,22)],"75808c")
 ln([(39,27),(41,27)],"75808c")
 # Ivy highlights and two small pale blossom clusters at the old leafy wings.
 pol([(8,14),(9,13),(11,14),(10,16),(8,16)],"6ca35f")
 px([(9,13),(10,14)],"a2cf73")
 pol([(45,18),(47,17),(49,19),(47,21),(45,20)],"6ca35f")
 px([(46,18),(47,18)],"a2cf73")
 pol([(11,11),(12,10),(14,11),(13,13),(11,13)],"d9c3a1")
 px([(12,11),(13,11)],"ede0a0")
 pol([(43,13),(45,12),(46,13),(45,15),(43,15)],"d9c3a1")
 px([(44,13),(45,13)],"ede0a0")
 # Rim bevel accents and shallow water wave clusters; same cascade anchor.
 ln([(6,34),(8,33),(11,33)],"c4af90")
 ln([(47,34),(50,35)],"9ba3ab")
 ln([(11,36),(14,35),(15,35)],"7eb7cc")
 ln([(36,36),(39,36),(41,35)],"7eb7cc")
 px([(18,37),(35,38)],"5b94ab")
 # Staggered base mortar, chipped shoulders and relief engraving.
 ln([(7,45),(11,46),(11,48)],"695344")
 ln([(13,45),(15,46),(15,49)],"8c735a")
 ln([(42,45),(44,46),(44,48)],"343941")
 px([(8,46),(9,46),(13,47),(41,46)],"c4af90")
 ln([(18,45),(20,45),(20,48),(18,49)],"ae925f")
 ln([(35,45),(37,45),(37,48),(35,49)],"695344")
 ln([(22,47),(24,46),(26,46)],"d4b477")
 ln([(30,46),(32,46),(34,47)],"ae925f")
 px([(21,48),(34,48)],"d4b477")
 ln([(10,51),(14,51),(15,52)],"c1c9cd")
 ln([(23,52),(27,52)],"d9c3a1")
 ln([(40,51),(43,51)],"9ba3ab")
 # Preserve precise native hard alpha; transparent RGB unaffected.
 a=np.asarray(old).copy();b=np.asarray(im).copy();mask=a[:,:,3]>0
 a[mask,:3]=b[mask,:3]
 return Image.fromarray(a,"RGBA")
def market():
 old=Image.open(O/'roadMarket0_150x98.png').convert('RGBA')
 a=np.asarray(old).copy();b=a.copy()
 green={R("426d7c"),R("6ca35f")}
 gold={R("d4b477"),R("ede0a0")}
 ink=R("211d1c")
 for y in range(3,23):
  x=0
  while x<a.shape[1]:
   c=tuple(a[y,x,:3])
   mat=0 if c in green else 1 if c in gold else -1
   if not a[y,x,3] or mat<0:
    x+=1;continue
   x0=x
   while x<a.shape[1] and a[y,x,3] and tuple(a[y,x,:3]) in (green if mat==0 else gold):x+=1
   width=x-x0
   for u in range(x0,x):
    q=(u-x0)/max(width-1,1)
    if mat==0:
     # Cloth top plane with an upper-left highlight, lower fold and shaded side seam.
     if y<=6:col="a2cf73" if .16<q<.44 and y==3 else "6ca35f" if q<.68 else "4f7d4c"
     elif y<=11:col="6ca35f" if .10<q<.58 else "4f7d4c"
     elif y<=15:col="4f7d4c" if q<.75 else "385b3e"
     elif y<=18:col="6ca35f" if .18<q<.54 else "4f7d4c"
     elif y<=20:col="4f7d4c" if .14<q<.67 else "385b3e"
     else:col="385b3e" if q<.75 else "263e2d"
    else:
     if y<=6:col="ede0a0" if q<.72 else "d4b477"
     elif y<=11:col="ede0a0" if .12<q<.68 else "d4b477"
     elif y<=15:col="d4b477" if q<.74 else "ae925f"
     elif y<=18:col="ede0a0" if .18<q<.58 else "d4b477"
     elif y<=20:col="d4b477" if q<.74 else "ae925f"
     else:col="ae925f" if q<.80 else "80694c"
    b[y,u,:3]=R(col)
 # Sun-facing upper-left beam and folded edge. Only existing colored canvas pixels touched.
 for y in range(0,3):
  for x in range(a.shape[1]):
   c=tuple(a[y,x,:3]); 
   if not a[y,x,3]:continue
   if c in gold:b[y,x,:3]=R("ede0a0" if x<=38 else "d4b477" if x<=60 else "ae925f")
 # Tiny top-plane stitch accents in material-appropriate light, not random dithering.
 # Native seams read as short clusters after 2x nearest.
 for x,y in [(11,5),(26,5),(42,5),(57,5)]:
  for dx in (0,1):
   u=x+dx
   if tuple(a[y,u,:3]) in green:b[y,u,:3]=R("a2cf73")
 for x,y in [(19,6),(35,6),(50,6),(65,6)]:
  for dx in (0,1):
   u=x+dx
   if tuple(a[y,u,:3]) in gold:b[y,u,:3]=R("ede0a0")
 return Image.fromarray(b,"RGBA")
def metrics(before,after):
 a=np.asarray(before);b=np.asarray(after)
 m=a[:,:,3]>0
 return {"size":list(before.size),"alpha_equal":np.array_equal(a[:,:,3],b[:,:,3]),"bbox_before":list(before.getbbox()),"bbox_after":list(after.getbbox()),"opaque_before":int(m.sum()),"opaque_after":int((b[:,:,3]>0).sum()),"changed_rgb_pixels":int(((a[:,:,:3]!=b[:,:,:3]).any(2)&m).sum()),"changed_rgb_percent":round(float(((a[:,:,:3]!=b[:,:,:3]).any(2)&m).sum()/m.sum()*100),2),"before_palette_count":len(set(tuple(p) for p in a[m,:3])),"after_palette_count":len(set(tuple(p) for p in b[m,:3]))}
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
files=[]
for key,size,fun,world in [('tree5','112x110',fountain,[1100,859]),('roadMarket0','150x98',market,[1390,1010])]:
 normal=key+'_'+size+'.png'; fade=key+'fade_'+size+'.png'
 before=Image.open(O/normal).convert('RGBA');after=fun();assert after.size==before.size
 a=np.asarray(before);b=np.asarray(after)
 assert np.array_equal(a[:,:,3],b[:,:,3]);assert before.getbbox()==after.getbbox()
 if key=='roadMarket0':assert np.array_equal(a[23:,:,:],b[23:,:,:]),"market counter/produce unchanged"
 assert all(bytes(c).hex() in PALETTE for c in b[b[:,:,3]>0,:3])
 after.save(N/normal,optimize=True)
 fade_before=Image.open(O/fade).convert('RGBA'); fa=np.asarray(fade_before).copy()
 m=fa[:,:,3]>0
 # Use candidate normal RGB where the exact retained fade alpha allows it.
 n=b[:,:,3]>0
 fa[m&n,:3]=b[m&n,:3]
 fade_after=Image.fromarray(fa,"RGBA");assert fade_before.size==fade_after.size and np.array_equal(np.asarray(fade_before)[:,:,3],fa[:,:,3])
 fade_after.save(N/fade,optimize=True)
 for outname,old,new in [(normal,before,after),(fade,fade_before,fade_after)]:
  files.append({'key':outname.split('_')[0],'normal_key':key,'render':size,'position':world,'file':outname,'metrics':metrics(old,new),'before_sha256':sha(O/outname),'after_sha256':sha(N/outname)})
 font=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf',18)
 head=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf',22)
 factor=6; w=before.width*factor;h=before.height*factor
 board=Image.new('RGB',(w*2+72,h+110),'#3e4036');d=ImageDraw.Draw(board)
 d.text((18,8),key+"  •  exact native "+str(before.size[0])+"×"+str(before.size[1]),font=head,fill='#ede0a0')
 d.text((18,42),"V25 native",font=font,fill='#d9c3a1')
 d.text((w+50,42),"V26 manual candidate",font=font,fill='#d9c3a1')
 for i,img in enumerate((before,after)):
  x=18+i*(w+32); sprite=img.resize((w,h),Image.Resampling.NEAREST)
  board.paste(sprite,(x,70),sprite)
 d.text((18,h+79),"Same native footprint & alpha; only RGB art changed. Source-only proof.",font=font,fill='#d9c3a1')
 board.save(PROOF/(key+'_A-B.png'))
(P/'props_manifest.json').write_text(json.dumps({'scope':'P1 local only; renderer should gate exact world anchor and keys; no changes outside candidate files', 'palette':'ArtPilot.COLORS 0..40; existing original source, manual pixel paintover only', 'external_assets':'None; no asset replacement/download needed', 'items':files},indent=2))
print(json.dumps(files,indent=2))
