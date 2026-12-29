#!/usr/bin/env python3
"""V26 fountain R2: relief and carved architectural depth, exact R1 blue water and V25 alpha."""
from pathlib import Path
from PIL import Image,ImageDraw,ImageFont
from collections import Counter
import numpy as np, json, hashlib
P=Path(__file__).resolve().parent
O=P/'original';R1=P/'native';OUT=P/'native_r2';PROOF=P/'proof'
OUT.mkdir(exist_ok=True)
KEY='tree5_112x110.png';FADE='tree5fade_112x110.png'
old=Image.open(O/KEY).convert('RGBA'); base=Image.open(R1/KEY).convert('RGBA')
im=base.copy();d=ImageDraw.Draw(im)
R=lambda c:tuple(bytes.fromhex(c))+(255,)
def pol(pts,c):d.polygon(pts,fill=R(c))
def rect(box,c):d.rectangle(box,fill=R(c))
def ln(pts,c,w=1):d.line(pts,fill=R(c),width=w)
def px(pts,c):d.point(pts,fill=R(c))
# More dimensional pediment: curve stepped into the previous geometric stone arch.
# Double carved border wraps a red sandstone recess; left face receives warm sun.
pol([(22,4),(26,1),(30,1),(35,4),(40,8),(43,13),(41,16),(15,16),(13,13),(17,8)],"695344")
pol([(23,3),(26,1),(30,1),(34,3),(38,6),(40,9),(40,13),(16,13),(16,10),(19,6)],"b59b7b")
ln([(25,1),(29,1),(33,3),(37,6),(40,9)],"d9c3a1")
ln([(16,12),(17,9),(20,6),(24,3)],"ede0a0")
pol([(25,4),(31,4),(35,7),(37,11),(36,13),(20,13),(19,11),(21,7)],"412b29")
pol([(25,5),(30,5),(34,7),(36,10),(35,12),(21,12),(20,10),(22,7)],"6e413b")
ln([(22,7),(24,5),(28,4),(31,5),(34,7)],"ae925f")
ln([(20,11),(21,9),(22,8)],"d4b477")
ln([(35,9),(36,11),(35,12)],"80694c")
# Pediment carved leaf-scrolls and small central bell cap.
pol([(26,5),(29,5),(30,6),(30,8),(32,9),(32,10),(24,10),(24,9),(26,8)],"80694c")
pol([(27,5),(29,5),(29,7),(30,9),(25,9),(27,7)],"d4b477")
px([(27,6),(28,6),(27,9)],"ede0a0")
ln([(24,10),(31,10)],"ae925f");px([(27,11),(28,11)],"594833")
ln([(22,8),(21,10),(23,11),(24,10)],"d4b477")
ln([(34,8),(35,10),(33,11),(32,10)],"ae925f")
px([(21,8),(34,8),(24,12),(31,12)],"d9c3a1")
# Radial masonry joints along the curved pediment, not uniform geometric noise.
ln([(21,5),(23,7)],"8c735a");ln([(34,4),(33,6)],"695344")
ln([(17,9),(19,11)],"80694c");ln([(38,8),(36,10)],"695344")
px([(21,6),(36,7)],"c4af90")
# Projecting narrow carved ledge below the cap with readable depth plane.
pol([(13,13),(17,12),(23,13),(34,13),(39,12),(43,14),(42,16),(14,16)],"594833")
ln([(14,13),(19,13),(22,14),(34,14),(38,13),(42,14)],"d4b477")
ln([(16,15),(26,15),(31,15),(41,15)],"80694c")
# Vaulted arch side wall: staggered large red-brown sandstone voussoirs
# with both a projecting bronze shoulder and shadowed inner rim.
pol([(14,16),(18,13),(23,14),(25,16),(21,19),(17,21),(14,22)],"8c735a")
pol([(15,16),(18,14),(21,14),(23,15),(21,17),(18,19),(15,20)],"b59b7b")
ln([(15,16),(18,14),(20,14)],"d9c3a1")
ln([(17,16),(19,17),(20,19)],"695344")
pol([(33,14),(38,13),(42,17),(43,22),(39,22),(36,18),(32,16)],"695344")
pol([(35,14),(38,14),(41,17),(42,20),(39,20),(37,17)],"8c735a")
ln([(36,14),(38,14),(40,16)],"a4896d")
ln([(38,16),(37,18)],"594833")
ln([(41,18),(39,19)],"594833")
# Inner relief arch in red sandstone with restrained trim.
ln([(18,19),(19,17),(22,16),(25,15),(31,15),(35,16),(37,18),(38,20)],"412b29",2)
ln([(19,19),(20,17),(23,16),(25,16),(31,16),(34,17),(36,19)],"a65d57")
px([(20,17),(23,16),(27,15)],"ce7870")
ln([(18,19),(18,25),(19,29)],"6e413b")
ln([(37,20),(37,26),(36,29)],"412b29")
# Squared pilasters, projecting capitals, staggered joints and alternating cuts.
pol([(11,18),(16,17),(18,18),(18,20),(11,21),(10,20)],"594833")
ln([(11,18),(15,18),(17,19)],"d4b477");ln([(11,20),(17,20)],"80694c")
pol([(12,21),(16,21),(16,29),(12,29)],"8c735a")
ln([(12,21),(12,29)],"b59b7b")
ln([(13,23),(16,23)],"695344");ln([(13,27),(16,27)],"695344")
px([(13,22),(14,22),(14,25),(13,28)],"d9c3a1")
pol([(37,18),(40,17),(44,18),(46,20),(44,21),(37,20)],"594833")
ln([(38,18),(42,18),(44,19)],"a4896d");ln([(38,20),(44,20)],"695344")
pol([(39,21),(43,21),(43,29),(39,29)],"695344")
ln([(39,21),(39,29)],"a4896d")
ln([(40,23),(43,23)],"594833");ln([(40,27),(43,27)],"594833")
px([(40,22),(41,25)],"b59b7b")
ln([(11,29),(17,29)],"d9c3a1")
ln([(38,29),(44,29)],"a4896d")
# Bronze medallion now a sculptural lion/bell-like relief framed in a carved
# circular plate. The bell mark and spout remain centered, face not flat oval.
pol([(25,16),(30,16),(33,17),(35,20),(35,24),(33,27),(30,28),(25,28),(22,26),(20,23),(21,19)],"343941")
pol([(25,17),(30,17),(33,19),(34,21),(33,25),(30,27),(25,27),(22,25),(21,22),(23,19)],"80694c")
ln([(24,18),(26,17),(30,17),(32,18)],"d4b477")
ln([(22,21),(23,19),(24,19)],"ede0a0")
ln([(32,24),(31,26),(27,27),(24,26)],"594833")
pol([(25,18),(30,18),(32,21),(32,24),(29,26),(25,25),(23,23),(23,20)],"594833")
# raised animal-like mask: broad brow, shaded cheeks, dark eye recesses.
pol([(24,19),(27,18),(30,19),(31,21),(31,23),(29,25),(26,25),(24,23),(23,21)],"ae925f")
pol([(25,19),(27,19),(28,20),(30,20),(30,21),(26,21),(24,20)],"d4b477")
px([(25,20),(27,19),(29,20)],"ede0a0")
rect((24,21,25,21),"594833");rect((29,21,30,21),"594833")
px([(24,22),(30,22)],"80694c")
pol([(27,21),(28,21),(29,23),(28,24),(27,24),(26,23)],"d4b477")
px([(27,22)],"ede0a0")
ln([(25,24),(27,25),(29,24)],"695344")
rect((26,26,30,27),"343941");rect((27,27,29,28),"9ba3ab")
# The blue fall and central water patch are protected below y28. Only ring
# surrounding the water receives layered bevel and purposeful moss weathering.
ln([(4,34),(7,32),(11,31),(17,31)],"ede0a0")
ln([(6,34),(10,33),(15,32)],"c4af90")
ln([(40,31),(46,32),(50,34)],"a4896d")
ln([(43,33),(47,34),(49,35)],"695344")
# Bowl's visible roll: luminous upper-left edge, separate lower shadow band.
ln([(1,37),(4,39),(9,40),(15,41)],"ede0a0")
ln([(16,41),(23,41),(27,41)],"d9c3a1")
ln([(28,41),(38,41),(44,40),(50,39),(54,37)],"b59b7b")
ln([(5,42),(10,43),(16,43),(22,43),(30,43),(40,43),(48,42),(52,41)],"695344")
for x,y in [(7,40),(13,41),(20,42),(28,42),(36,42),(44,41),(50,39)]:
 ln([(x,y),(x+1,y+2)],"8c735a")
 px([(x-1,y)],"d9c3a1")
# Sculptural octagonal basin foot: arched side panels and inset gold scroll.
pol([(5,43),(11,44),(15,45),(15,49),(10,50),(6,48),(4,46)],"695344")
pol([(7,44),(11,45),(13,46),(12,49),(9,49),(6,47)],"a4896d")
ln([(7,44),(9,45),(11,45)],"c4af90")
ln([(12,46),(12,48)],"80694c")
pol([(41,44),(49,43),(51,44),(52,46),(48,49),(42,50),(40,47)],"594833")
pol([(43,45),(49,44),(50,46),(47,48),(43,49),(42,47)],"8c735a")
ln([(43,45),(47,44)],"b59b7b")
# ornamental band and diamond/trailing scroll cuts.
rect((15,44,40,49),"594833")
ln([(16,44),(25,44),(31,44),(39,44)],"d4b477")
ln([(16,45),(16,48),(18,49)],"ae925f")
ln([(39,45),(39,48),(37,49)],"80694c")
rect((18,45,37,48),"80694c")
pol([(28,45),(30,46),(28,48),(26,46)],"d4b477")
px([(28,46),(27,46)],"ede0a0")
ln([(25,46),(22,45),(20,46),(23,47),(25,48)],"d4b477")
ln([(31,46),(34,45),(36,46),(33,47),(31,48)],"ae925f")
px([(19,46),(36,46),(25,48),(31,48)],"c4af90")
ln([(18,49),(25,49),(30,49),(37,49)],"695344")
# Diagonal foot step and moss, preserving root footprint, with casts.
ln([(5,49),(9,51),(15,52),(22,52)],"b59b7b")
ln([(23,52),(30,52),(42,52),(48,50)],"9ba3ab")
ln([(8,51),(13,50),(16,50)],"695344")
ln([(41,50),(46,50),(49,49)],"343941")
px([(8,50),(10,51),(15,52),(44,51),(46,50)],"d9c3a1")
for pts in ([(4,46),(6,45),(8,47),(7,49),(5,49)],[(45,49),(49,48),(50,50),(47,52),(44,52)],[(10,53),(14,53),(16,54),(10,54)]):
 pol(pts,"385b3e")
px([(5,46),(6,47),(47,49),(49,49),(12,53),(13,53)],"6ca35f")
# Additional coherent ivy leaf clusters and pale blooms; exact alpha prevents geometry drift.
for pts,col in [([(5,14),(8,12),(10,13),(9,16),(6,17)],"4f7d4c"), ([(4,20),(7,18),(10,19),(8,22),(5,23)],"4f7d4c"), ([(10,24),(13,23),(14,25),(12,27),(9,27)],"6ca35f"), ([(44,9),(47,11),(49,13),(46,14),(43,12)],"4f7d4c"), ([(47,18),(50,19),(49,22),(46,22),(45,20)],"4f7d4c"), ([(43,23),(46,22),(48,24),(46,27),(42,26)],"6ca35f")]:
 pol(pts,col)
px([(7,13),(6,19),(10,25),(46,11),(48,19),(44,24)],"a2cf73")
pol([(9,12),(11,11),(13,12),(12,14),(10,14)],"d9c3a1")
px([(10,12),(11,12)],"ede0a0")
pol([(43,14),(45,13),(47,14),(46,16),(44,16)],"d9c3a1")
px([(44,14),(45,14)],"ede0a0")
# Preserve exact native alpha everywhere; transparent RGB from accepted baseline.
a=np.asarray(base).copy();b=np.asarray(im);m=a[:,:,3]>0
a[m,:3]=b[m,:3]
a[29:39,18:38]=np.asarray(base)[29:39,18:38]
res=Image.fromarray(a,"RGBA")
assert res.size==old.size and res.getbbox()==old.getbbox() and np.array_equal(np.array(res)[:,:,3],np.array(old)[:,:,3])
# The core moving blue fall and shallow pool were not repainted: check R1 bytes directly.
r1=np.asarray(base);r2=np.asarray(res)
assert np.array_equal(r1[29:39,18:38,:],r2[29:39,18:38,:])
# ArtPilot environmental palette exact (no generated gradients or off-palette noise).
pal=set(tuple(bytes.fromhex(x)) for x in ("3a302a","55463a","78634e","a4896d","c4af90","433a32","695344","8c735a","b59b7b","d9c3a1","343941","515963","75808c","9ba3ab","c1c9cd","263e2d","385b3e","4f7d4c","6ca35f","a2cf73","2d4652","426d7c","5b94ab","7eb7cc","b2d8df","333245","4d5071","6979a0","91a2be","bbc8d7","412b29","6e413b","a65d57","ce7870","e4a795","594833","80694c","ae925f","d4b477","ede0a0","211d1c"))
assert set(tuple(x) for x in r2[m,:3])<=pal
res.save(OUT/KEY,optimize=True)
fade0=Image.open(O/FADE).convert('RGBA'); fa=np.asarray(fade0).copy()
fmask=(fa[:,:,3]>0)&m;fa[fmask,:3]=r2[fmask,:3]
f=Image.fromarray(fa,"RGBA");assert np.array_equal(fa[:,:,3],np.asarray(fade0)[:,:,3]);f.save(OUT/FADE,optimize=True)
def stats(src,dst):
 x,y=np.asarray(src),np.asarray(dst);mask=x[:,:,3]>0
 return {'changed_rgb':int(((x[:,:,:3]!=y[:,:,:3]).any(2)&mask).sum()),'alpha_equal':bool(np.array_equal(x[:,:,3],y[:,:,3])),'bbox_equal':src.getbbox()==dst.getbbox(),'opaque':int(mask.sum()),'colors_before':len(set(tuple(t) for t in x[mask,:3])),'colors_after':len(set(tuple(t) for t in y[mask,:3]))}
sha=lambda f:hashlib.sha256(f.read_bytes()).hexdigest()
report={'key':'tree5','position':[1100,859],'native':[56,55],'render':[112,110],'source':'manual original V26 R2 carved relief on R1; no outside asset','water_core_unchanged_r1':True,'against_v25':stats(old,res),'against_r1':stats(base,res),'fade':stats(fade0,f),'sha256':{KEY:sha(OUT/KEY),FADE:sha(OUT/FADE)}}
(OUT/'manifest_r2.json').write_text(json.dumps(report,indent=2))
# 1:1 and enlarged visual source proof, no in-engine capture.
s=6; W,H=old.width*s,old.height*s;board=Image.new('RGB',(3*W+92,H+111),'#3e4036');d=ImageDraw.Draw(board)
head=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf',22);font=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf',17)
d.text((16,8),"Çanardı • native fountain carved relief R2",font=head,fill='#ede0a0')
for i,(name,img) in enumerate([('V25 ornate',old),('V26 R1',base),('V26 R2 carved',res)]):
 x=18+i*(W+26);d.text((x,42),name,font=font,fill='#d9c3a1');xx=img.resize((W,H),Image.Resampling.NEAREST);board.paste(xx,(x,70),xx)
d.text((16,H+80),"Same footprint, alpha & blue water core. Source-only proof, not actual game frame.",font=font,fill='#d9c3a1')
board.save(PROOF/'tree5_R2_A-B-C.png')
print(json.dumps(report,indent=2))
