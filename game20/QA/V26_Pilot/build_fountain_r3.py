#!/usr/bin/env python3
"""V26 R3 original monumental Çanardı fountain. Native 72x76, 2x nearest.
Visual-only larger upper architecture; ground pedestal never wider than 48 art pixels.
No existing source, game or R1/R2 file changed. Uses exact ArtPilot environment colors.
"""
from pathlib import Path
from PIL import Image,ImageDraw,ImageFont
from collections import Counter
import numpy as np,json,hashlib
P=Path(__file__).resolve().parent;OUT=P/'native_r3';PROOF=P/'proof';OUT.mkdir(exist_ok=True)
W,H=72,76
im=Image.new('RGBA',(W,H));d=ImageDraw.Draw(im)
# V23 environment materials, no other colors.
C={k:tuple(bytes.fromhex(v))+(255,) for k,v in {
'ink':'211d1c','wood0':'3a302a','wood1':'55463a','wood2':'78634e','wood3':'a4896d','wood4':'c4af90',
'earth0':'433a32','earth1':'695344','earth2':'8c735a','earth3':'b59b7b','earth4':'d9c3a1',
'stone0':'343941','stone1':'515963','stone2':'75808c','stone3':'9ba3ab','stone4':'c1c9cd',
'ivy0':'263e2d','ivy1':'385b3e','ivy2':'4f7d4c','ivy3':'6ca35f','ivy4':'a2cf73',
'water0':'2d4652','water1':'426d7c','water2':'5b94ab','water3':'7eb7cc','water4':'b2d8df',
'slate0':'333245','slate1':'4d5071','slate2':'6979a0','slate3':'91a2be','slate4':'bbc8d7',
'red0':'412b29','red1':'6e413b','red2':'a65d57','red3':'ce7870','red4':'e4a795',
'gold0':'594833','gold1':'80694c','gold2':'ae925f','gold3':'d4b477','gold4':'ede0a0'
}.items()}
def pol(points,c):d.polygon(points,fill=C[c])
def rect(box,c):d.rectangle(box,fill=C[c])
def ln(points,c,w=1):d.line(points,fill=C[c],width=w)
def px(points,c):d.point(points,fill=C[c])
def ellipse(box,c):d.ellipse(box,fill=C[c])
# 1) Foot/stone pedestal. Raised round bowl is overhanging but contact
# at y72-75 must fit the existing 95x48 logical collider, x12..59 inclusive.
pol([(17,70),(23,66),(48,66),(54,69),(59,72),(59,74),(56,75),(15,75),(12,74),(12,72)],'ink')
pol([(12,72),(18,70),(54,70),(59,72),(56,73),(15,73)],'stone2')
pol([(12,72),(17,72),(21,71),(32,71),(32,72),(17,73),(14,73)],'earth4')
ln([(15,74),(55,74),(58,73)],'stone0')
ln([(15,73),(23,73),(29,73)],'earth3')
# Pedestal octagonal load-bearing drum (sits wholly above foot).
pol([(13,58),(19,57),(52,57),(59,60),(63,65),(61,69),(56,72),(16,72),(10,69),(8,65),(9,61)],'ink')
pol([(11,61),(18,63),(53,63),(60,61),(62,65),(59,69),(54,71),(18,71),(12,69),(10,65)],'stone0')
pol([(11,62),(17,64),(22,64),(22,70),(17,70),(12,68),(10,65)],'earth1')
pol([(12,63),(16,64),(19,65),(19,68),(16,68),(12,67)],'earth3')
pol([(51,64),(60,62),(61,65),(58,68),(53,70),(50,70)],'stone1')
ln([(13,63),(16,64),(21,65)],'earth4')
ln([(52,65),(57,63),(60,63)],'stone3')
# Relief panels, three main facets plus stepped bevels.
rect((22,63,50,69),'gold0')
rect((23,64,49,68),'earth1')
ln([(22,63),(30,63),(41,63),(50,63)],'gold3')
ln([(23,64),(23,67),(25,68)],'gold2')
ln([(49,64),(49,67),(46,68)],'stone1')
# Central bell / diamond and flanking scrolls (native carved decoration).
pol([(35,64),(37,64),(38,66),(40,67),(32,67),(34,66)],'gold2')
px([(35,65),(36,64),(36,66),(33,67)],'gold4')
ln([(31,65),(28,64),(25,65),(27,66),(31,67)],'gold3')
ln([(41,65),(44,64),(47,65),(45,66),(41,67)],'gold2')
px([(27,65),(45,65),(30,68),(42,68)],'earth4')
ln([(25,69),(34,69),(39,69),(47,69)],'wood0')
# Large masonry joints and chips in the stone body.
ln([(13,65),(15,66),(15,68)],'earth0')
ln([(18,64),(20,65),(20,68)],'earth1')
ln([(53,64),(54,66),(53,69)],'stone0')
ln([(57,64),(57,67)],'stone0')
px([(13,64),(18,65),(55,65),(58,63),(21,70)],'earth4')
# Weathered grounded edge, not floating grass.
pol([(11,68),(14,67),(17,69),(17,71),(14,71),(11,70)],'ivy0')
px([(14,68),(15,69),(13,69)],'ivy3')
pol([(53,70),(56,68),(59,68),(60,70),(57,71),(53,71)],'ivy1')
px([(57,69),(58,70)],'ivy3')
# 2) High vertical masonry shrine rear. A tall overhanging carved wall,
# firmly founded behind basin. Silhouette mostly spans x9..62.
pol([(34,0),(38,0),(40,3),(46,6),(53,12),(58,18),(59,25),(62,31),(62,43),(65,47),(55,51),(17,51),(7,47),(10,42),(10,31),(13,25),(14,18),(19,12),(26,6),(32,3)],'ink')
# Behind arch and supports with a darker right-side stone face.
pol([(15,19),(20,12),(28,7),(35,4),(41,7),(49,12),(54,18),(57,29),(58,43),(61,47),(11,47),(14,42),(14,29)],'stone1')
# Right-side return gives depth and shadow under projecting moldings.
pol([(47,10),(54,14),(58,20),(59,28),(59,44),(62,47),(55,47),(51,41),(51,24),(48,17)],'stone0')
pol([(49,14),(54,17),(56,21),(57,28),(57,42),(53,40),(53,24),(51,20)],'stone2')
ln([(54,21),(57,23)],'stone0');ln([(54,27),(57,29)],'stone0')
ln([(54,34),(57,36)],'stone0');ln([(54,40),(57,42)],'stone0')
# Projecting crown cap and finial: bronze bell blossom.
pol([(34,0),(38,0),(40,3),(38,5),(40,6),(32,6),(34,5),(32,3)],'gold0')
pol([(35,0),(37,0),(38,2),(37,3),(39,5),(33,5),(35,3),(34,2)],'gold2')
px([(35,1),(36,0)],'gold4')
ln([(33,5),(38,5)],'gold3')
# Main masonry pediment stepped arch surround, thick double edge.
pol([(32,5),(40,5),(46,9),(51,13),(55,18),(55,24),(51,26),(20,26),(17,23),(17,18),(21,13),(26,9)],'wood0')
pol([(33,5),(39,5),(45,8),(50,12),(54,18),(52,21),(49,22),(22,22),(18,21),(18,18),(22,12),(27,8)],'earth2')
pol([(33,5),(39,5),(44,8),(47,10),(51,14),(52,17),(49,15),(45,11),(40,8),(34,7),(30,9),(25,12),(22,16),(20,19),(18,19),(20,15),(23,11),(27,8)],'earth3')
ln([(33,6),(38,6),(43,8),(47,11)],'earth4')
ln([(19,18),(21,14),(25,11),(29,8),(33,6)],'gold4')
# Radiating stone voussoirs, stepped material seams, six distinct cuts.
ln([(27,8),(29,11)],'earth1')
ln([(23,12),(26,14),(27,16)],'earth1')
ln([(20,16),(23,18)],'earth1')
ln([(44,8),(42,11)],'wood1')
ln([(49,12),(46,14)],'earth1')
ln([(53,17),(50,18)],'wood1')
px([(25,11),(36,6),(47,11),(21,15)],'earth4')
# Carved red recess and protected bronze ornament inset.
pol([(33,9),(39,9),(45,13),(48,17),(47,20),(25,20),(23,17),(27,13)],'red0')
pol([(33,10),(39,10),(43,13),(46,16),(45,18),(27,18),(25,16),(29,13)],'red1')
ln([(29,13),(33,10),(39,10),(43,13)],'gold2')
ln([(26,16),(29,14),(31,14)],'gold3')
ln([(44,14),(45,16),(44,18)],'gold1')
# Central carved bell crest, tiny winding leaf motifs.
pol([(34,11),(38,11),(39,12),(39,15),(42,16),(42,17),(30,17),(30,16),(33,15),(33,12)],'gold0')
pol([(35,11),(37,11),(38,13),(38,15),(40,16),(32,16),(34,15),(34,13)],'gold2')
px([(35,12),(36,11),(35,14),(34,16)],'gold4')
ln([(32,17),(40,17)],'gold3')
rect((35,18,37,18),'gold1')
ln([(29,13),(27,15),(28,17),(30,16)],'gold3')
ln([(43,13),(45,15),(44,17),(42,16)],'gold2')
px([(28,14),(44,14),(31,18),(41,18)],'earth4')
# Strong projecting cornice, two-step shape, left bright lip/right shadow.
pol([(16,21),(22,20),(50,20),(57,22),(58,24),(55,27),(17,27),(14,24)],'wood0')
pol([(15,22),(21,21),(51,21),(57,22),(56,24),(16,24)],'earth2')
ln([(17,22),(25,22),(42,22)],'earth4')
ln([(43,22),(52,22),(56,23)],'earth3')
ln([(17,25),(55,25)],'gold0')
for x in [19,27,35,43,51]:ln([(x,23),(x,24)],'earth1')
# 3) Tall flanking pilasters and upper relief arch in warm sandstone.
pol([(15,26),(20,24),(23,26),(23,43),(26,47),(14,47),(10,44),(11,40),(11,27)],'ink')
pol([(12,28),(17,26),(21,27),(21,43),(23,46),(14,46),(12,43)],'earth2')
pol([(12,28),(15,27),(15,43),(17,45),(13,45),(12,42)],'earth3')
ln([(13,28),(13,42)],'earth4')
pol([(16,28),(20,28),(20,43),(18,44),(16,43)],'earth1')
# Pilaster shafts have carved block seams and inset narrow bronze trim.
for y in [31,36,41]:
 ln([(13,y),(16,y),(20,y+1)],'wood1')
 px([(13,y+1),(14,y+1)],'earth4')
ln([(16,29),(16,30)],'gold2');ln([(16,33),(16,35)],'gold2')
ln([(16,38),(16,40)],'gold2')
pol([(11,27),(14,25),(20,25),(23,27),(22,29),(11,29)],'gold0')
ln([(12,27),(15,26),(19,26),(22,27)],'gold3')
ln([(11,29),(22,29)],'earth1')
pol([(11,43),(15,42),(22,43),(25,46),(23,48),(11,48),(9,46)],'stone0')
pol([(10,45),(14,44),(22,44),(24,46),(23,47),(11,47)],'earth2')
ln([(11,45),(16,44),(20,44)],'earth4')
# Right pilaster, visible side return and cool shadow.
pol([(48,26),(53,24),(58,26),(60,28),(60,42),(63,46),(60,49),(47,48),(46,45),(48,42)],'ink')
pol([(49,27),(54,26),(58,28),(58,43),(60,46),(48,46),(50,42)],'earth1')
pol([(49,28),(52,27),(52,43),(50,45),(48,45),(49,42)],'earth3')
pol([(54,28),(58,29),(58,43),(56,44),(54,43)],'stone1')
ln([(49,28),(49,41)],'earth4')
for y in [31,36,41]:
 ln([(49,y),(53,y),(58,y+1)],'wood1')
 px([(50,y+1),(55,y+1)],'earth3')
ln([(53,29),(53,30)],'gold1');ln([(53,33),(53,35)],'gold1');ln([(53,38),(53,40)],'gold1')
pol([(47,27),(51,25),(56,25),(59,27),(58,29),(47,29)],'gold0')
ln([(48,27),(51,26),(55,26),(58,27)],'gold2')
pol([(47,43),(52,42),(59,43),(63,46),(59,48),(47,48),(45,46)],'stone0')
pol([(47,45),(52,44),(58,45),(61,46),(59,47),(47,47)],'earth1')
ln([(47,45),(53,44),(57,45)],'earth3')
# Niche under arch, deep cool interior enclosing carved bronze water mask.
pol([(24,27),(28,24),(33,23),(39,23),(44,25),(48,29),(48,43),(45,46),(24,46),(23,43),(23,30)],'ink')
pol([(25,28),(29,25),(34,24),(39,24),(44,26),(47,30),(47,43),(44,45),(26,45),(24,42)],'stone0')
pol([(28,28),(33,26),(39,26),(43,28),(45,31),(45,42),(42,44),(28,44),(26,41),(26,31)],'water0')
# Red warm voussoirs surrounding the niche, lobed arch.
pol([(22,29),(26,25),(31,23),(34,23),(34,25),(29,27),(26,31),(23,32)],'earth3')
ln([(23,28),(26,25),(29,24),(32,24)],'earth4')
pol([(34,23),(39,23),(44,25),(42,27),(38,25),(34,25)],'earth2')
px([(35,23),(38,24)],'earth4')
pol([(44,25),(48,29),(49,32),(46,33),(44,29),(41,27)],'earth1')
ln([(44,25),(46,27),(48,30)],'earth3')
ln([(26,27),(28,28)],'wood1');ln([(40,24),(39,26)],'wood1')
ln([(45,28),(43,30)],'wood1')
ln([(25,31),(26,29),(29,27),(34,26),(39,26),(43,28),(45,31)],'red1')
px([(27,29),(29,27),(34,26)],'red3')
ln([(25,32),(25,37),(24,42)],'red0')
ln([(45,32),(45,37),(46,42)],'red0')
# Medallion plate, carved raised lion-like water face with long blue cascade.
pol([(33,26),(39,26),(43,28),(45,31),(45,35),(43,38),(40,40),(32,40),(28,38),(26,34),(27,30),(29,28)],'ink')
pol([(33,27),(39,27),(42,29),(44,32),(43,35),(41,38),(38,39),(32,39),(29,37),(27,34),(28,31),(30,29)],'gold1')
ln([(32,28),(34,27),(39,27),(41,28)],'gold3')
ln([(29,30),(28,32),(28,34)],'gold4')
ln([(43,34),(41,37),(38,39),(33,39)],'gold0')
pol([(33,28),(39,28),(41,30),(42,33),(41,36),(39,38),(33,38),(30,36),(29,33),(30,30)],'gold0')
# high relief mane, brow, cheek and recessed eyes.
pol([(31,30),(34,29),(37,29),(40,30),(41,33),(40,36),(37,38),(34,37),(31,36),(30,33)],'gold2')
pol([(31,30),(34,29),(37,29),(39,30),(37,31),(33,31),(31,32)],'gold3')
px([(33,30),(35,29),(36,30),(32,31)],'gold4')
rect((31,32,33,32),'gold0');rect((38,32,40,32),'gold0')
px([(30,33),(40,34)],'gold1')
pol([(35,31),(37,31),(38,34),(37,35),(34,35),(34,34)],'gold3')
px([(35,32),(35,33)],'gold4')
ln([(32,35),(34,36),(38,36),(40,35)],'gold0')
# Mouth/spout is clearly dark then metal nozzle, x36 center, y37 lip.
rect((33,37,39,38),'ink')
rect((34,37,38,37),'gold1')
rect((35,38,37,39),'stone3')
px([(35,38),(36,38)],'stone4')
# 4) Ivy clusters on shoulders/outer edges; purposeful leaf pairs with pale blossoms.
for pts in (
[(8,27),(11,23),(15,23),(17,26),(15,30),(10,32),(7,30)],
[(7,34),(10,31),(15,32),(17,35),(15,39),(10,40),(7,38)],
[(10,42),(13,39),(16,41),(17,44),(14,47),(9,46),(8,44)],
[(56,24),(60,23),(64,27),(64,31),(60,33),(56,30)],
[(58,32),(63,31),(66,35),(64,39),(60,41),(56,36)],
[(57,41),(62,39),(65,43),(63,47),(58,48),(55,45)]
):pol(pts,'ivy0')
for pts in (
[(9,27),(12,24),(15,26),(14,28),(11,30),(8,29)],
[(8,34),(10,33),(14,33),(16,35),(13,38),(9,38)],
[(10,42),(12,40),(15,42),(14,45),(11,45),(9,44)],
[(57,26),(60,24),(63,27),(62,29),(58,30)],
[(59,34),(62,32),(65,34),(63,38),(60,39),(57,36)],
[(57,42),(61,40),(64,43),(62,46),(58,46)]
):pol(pts,'ivy2')
for pts in (
[(10,26),(12,24),(14,26),(12,28),(10,28)],
[(8,35),(10,34),(12,34),(13,36),(10,37)],
[(11,42),(13,41),(15,43),(13,44),(11,44)],
[(58,26),(60,25),(62,27),(60,29),(58,28)],
[(60,34),(62,33),(64,35),(62,37),(59,36)],
[(58,42),(60,41),(62,43),(60,45),(58,44)]
):pol(pts,'ivy3')
px([(11,25),(12,25),(9,35),(11,34),(12,42),(59,25),(61,26),(62,34),(59,42)],'ivy4')
# Small blossom clusters on the old village botanical palette.
pol([(14,28),(15,27),(17,29),(16,31),(14,31),(13,29)],'earth4')
px([(15,28),(16,29)],'gold4')
pol([(59,29),(61,28),(63,30),(62,32),(60,32),(58,31)],'earth4')
px([(60,29),(61,30)],'gold4')
# 5) Large oval spill basin. Dark contrast silhouette and overhanging ring
# distinguish it from the plaza cobbles. Upper ring widest at y54, not feet.
pol([(13,45),(19,44),(52,44),(59,46),(64,48),(69,51),(71,55),(70,59),(66,62),(57,64),(15,64),(6,62),(2,59),(0,55),(2,51),(7,48)],'ink')
pol([(14,46),(20,45),(52,45),(59,47),(64,49),(68,52),(69,55),(65,59),(57,61),(15,61),(7,59),(3,55),(4,52),(8,49)],'stone0')
# Back rim: curve in shade with a warm left bevel, cooler right bevel.
pol([(13,46),(20,45),(52,45),(58,46),(64,49),(66,51),(61,53),(53,51),(19,51),(10,53),(5,51),(8,48)],'earth2')
pol([(13,46),(20,45),(33,45),(33,47),(21,47),(15,48),(9,50),(6,51),(7,49),(11,47)],'earth4')
ln([(13,46),(18,45),(24,45),(29,45)],'gold4')
pol([(42,45),(52,45),(58,46),(63,49),(66,51),(62,51),(58,49),(52,47),(43,47)],'stone2')
ln([(45,45),(51,45),(58,47),(63,49)],'stone3')
for pts in [[(16,46),(18,48)],[(25,45),(26,47)],[(35,45),(35,47)],[(44,45),(43,47)],[(54,46),(52,48)],[(61,48),(59,50)]]:
 ln(pts,'earth1')
# Deep broad water plane, strong dark border and distinctly blue/aqua center.
pol([(14,49),(22,47),(49,47),(57,49),(64,52),(65,55),(60,58),(52,60),(20,60),(11,58),(7,55),(8,52)],'water0')
pol([(15,50),(22,48),(49,48),(56,50),(61,52),(62,55),(57,57),(50,58),(22,58),(14,57),(9,55),(11,52)],'water1')
pol([(19,51),(24,49),(45,49),(53,51),(57,54),(52,56),(44,57),(25,57),(17,56),(14,54)],'water2')
pol([(26,52),(32,50),(41,50),(47,52),(50,54),(43,55),(30,55),(24,54)],'water3')
# Long clear blue/aqua falling water, origin x36 y39, splash x36 y55.
rect((34,39,38,50),'water2')
rect((35,39,37,52),'water3')
rect((36,39,36,52),'water3')
ln([(34,42),(34,48),(33,51),(34,54)],'water2')
ln([(37,44),(38,48),(38,51),(39,54)],'water3')
px([(36,41),(35,45),(37,47),(36,51)],'water4')
# Distinct native foam splash and elliptical broken reflection rings.
pol([(33,52),(36,51),(39,52),(40,54),(37,55),(34,55),(32,54)],'water3')
ln([(34,53),(36,52),(38,53)],'water4')
px([(32,52),(40,52),(31,54),(41,54),(36,55)],'water4')
ln([(26,55),(30,56),(35,56)],'water3')
ln([(38,56),(44,55),(47,54)],'water4')
ln([(12,54),(17,53),(20,53)],'water3')
ln([(53,53),(57,54),(60,54)],'water3')
px([(21,55),(24,54),(50,54),(54,55),(28,51),(42,51)],'water3')
# Front bowl rolled rim: upper bevel separated from darker lower carved band.
pol([(0,55),(5,57),(11,59),(20,60),(52,60),(61,59),(68,57),(71,55),(70,59),(66,62),(58,64),(14,64),(6,62),(2,59)],'stone0')
pol([(1,55),(5,57),(11,59),(19,60),(52,60),(61,59),(67,57),(70,55),(68,58),(64,60),(56,62),(15,62),(7,60),(3,58)],'earth3')
ln([(2,56),(6,58),(12,60),(19,61),(28,61),(35,61)],'earth4')
ln([(3,56),(7,58),(10,59),(15,60)],'gold4')
ln([(36,61),(45,61),(53,61),(61,59),(67,57)],'earth3')
ln([(5,60),(10,62),(16,63),(27,63),(37,63),(49,63),(57,63),(65,61)],'earth1')
# Front rim carved stone seams: diagonal cuts track oval, never uniform flat line.
for x,y,dx in [(6,58,1),(12,60,1),(20,61,0),(28,61,0),(36,61,0),(44,61,0),(52,61,0),(60,59,-1),(66,57,-1)]:
 ln([(x,y),(x+dx,y+2)],'earth1')
 px([(x-1,y)],'earth4')
# Decorative inset gold/blue rivets and a central raised stone keystone.
pol([(33,61),(39,61),(39,63),(36,64),(33,63)],'gold1')
ln([(34,61),(38,61)],'gold3')
px([(36,62)],'gold4')
# Two faint chips and a few moss clusters at bowl's lower stone shoulders.
px([(8,61),(17,62),(48,62),(59,61),(65,59)],'stone3')
pol([(9,62),(12,62),(14,63),(13,64),(10,64)],'ivy1')
px([(11,62),(12,63)],'ivy3')
pol([(57,62),(60,61),(62,62),(61,64),(58,64)],'ivy1')
px([(59,62),(60,62)],'ivy3')
# Sculpt the load-bearing drum under the wide projected basin: x12..59
# from its lower edge onward. The upper hanging bowl (rows45..63) can overhang.
# This keeps the old 95px collision footprint instead of broadening solid feet.
d.rectangle((0,64,11,75),fill=(0,0,0,0))
d.rectangle((60,64,71,75),fill=(0,0,0,0))
for y in range(64,71):
 if im.getpixel((12,y))[3]:px([(12,y)],'ink')
 if im.getpixel((59,y))[3]:px([(59,y)],'ink')
# Final hard alpha authored natively. Check physically contacting footprint.
a=np.asarray(im);m=a[:,:,3]>0
assert im.size==(72,76) and im.getbbox()==(0,0,72,76)
for y in range(64,76):
 xs=np.flatnonzero(m[y])
 assert len(xs) and 12<=xs.min() and xs.max()<=59,(y,xs.min(),xs.max())
assert set(tuple(t) for t in a[m,:])<=set(C.values())
name='tree5_144x152.png';fade='tree5fade_144x152.png';im.save(OUT/name,optimize=True)
f=a.copy();f[:,:,3]=np.floor(f[:,:,3].astype(float)*0.32).astype(np.uint8);fimg=Image.fromarray(f,'RGBA');fimg.save(OUT/fade,optimize=True)
assert np.array_equal(f[:,:,3]>0,a[:,:,3]>0) and set(np.unique(f[:,:,3]))=={0,81}
# Screen-local coordinates measured relative to exact p=(1100,859), bottom-center.
# Native x36 is local x0, pixel center adds one logical unit; waterfall y39..55.
meta={'key':'tree5','position':[1100,859],'normal':name,'fade':fade,'native_size':[72,76],'render_size':[144,152],
 'anchor':'bottom center (0.5,1.0), existing world p unchanged','alpha_bbox':list(im.getbbox()),
 'foot_native_occupied_rows_64_75':[ [int(np.flatnonzero(m[y]).min()),int(np.flatnonzero(m[y]).max())] for y in range(64,76)],
 'collider':'existing 95x48 gameplay footprint, not changed; bottom visual pedestal <=96 logical px, bowl overhang above ground',
 'spout_exit_native':[36,39],'water_landing_native':[36,54],'spout_screen_local':[1,-73],'landing_screen_local':[1,-43],
 'basin_ellipse_screen_local':{'center':[1,-42],'radii':[46,9],'approx_pool_bounds':[-58,-58,58,-32]},
 'water_band_screen_local':{'min_x':-11,'max_x':11,'top_y':-73,'bottom_y':-39},
 'particle_guidance':'existing loop phase local y=-73+30*f^2, x=sin(j*19)*f*7; physical gameplay unchanged. Keep visible blue/aqua flow and foam anchors.',
 'fade_alpha_values':[0,81],'fade_mask_equal':True,'opaque_pixels':int(m.sum()),'palette_colors':int(len(set(tuple(t) for t in a[m,:]))),
 'source':'original native pixel geometry/material paint authored by code; no external asset; no enlargement of R2.',
 'files':{p.name:hashlib.sha256(p.read_bytes()).hexdigest() for p in [OUT/name,OUT/fade]}}
(OUT/'manifest_r3.json').write_text(json.dumps(meta,indent=2))
# True final logical render size A/B, feet aligned. Extra 3x detail plate, source only.
left=Image.open(P/'native_r2/tree5_112x110.png').convert('RGBA');right=im
font=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf',16);head=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf',20)
for factor,label in [(2,'native_game_size'),(6,'detail')]:
 # factor2 means literal logical screen size in the existing GRID2 game.
 cw=72*factor+48;ch=76*factor+76
 board=Image.new('RGB',(cw*2,ch),'#645849');draw=ImageDraw.Draw(board)
 draw.text((12,7),'Çeşme R2 / R3' if factor==2 else 'Çanardı çeşme R2 / R3 • aynı ayak noktası',font=head,fill='#ede0a0')
 for i,(n,x) in enumerate([('R2: 112×110',left),('R3: 144×152',right)]):
  draw.text((cw*i+12,37),n,font=font,fill='#d9c3a1')
  xx=x.resize((x.width*factor,x.height*factor),Image.Resampling.NEAREST)
  board.paste(xx,(cw*i+(cw-xx.width)//2,50+(76-x.height)*factor),xx)
 board.save(PROOF/('tree5_R3_A-B_'+label+'.png'))
print(json.dumps(meta,indent=2))
