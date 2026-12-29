#!/usr/bin/env python3
"""V27 local visual candidate. Original V26 native RGB only, preserve exact source alpha.
No project edits; use direct source identity and exact anchors in manifest.
"""
from pathlib import Path
from PIL import Image,ImageDraw,ImageFont
import numpy as np,json,hashlib
P=Path(__file__).resolve().parent;BASE=P.parents[1]/'canardi_v26_pilot/integrated/game20/art';OUT=P/'art/v27_manual';OUT.mkdir(parents=True,exist_ok=True)
PROOF=P/'proof';SRC=P/'source';SRC.mkdir(exist_ok=True)
C=lambda s:tuple(bytes.fromhex(s))
RGB=lambda s:np.array(C(s),dtype=np.uint8)
# All environment art colors remain ArtPilot exact; water only may use existing
# project blue accent 4194c2 deliberately (not a global filter).
pal_hex=["3a302a","55463a","78634e","a4896d","c4af90","433a32","695344","8c735a","b59b7b","d9c3a1","343941","515963","75808c","9ba3ab","c1c9cd","263e2d","385b3e","4f7d4c","6ca35f","a2cf73","2d4652","426d7c","5b94ab","7eb7cc","b2d8df","333245","4d5071","6979a0","91a2be","bbc8d7","412b29","6e413b","a65d57","ce7870","e4a795","594833","80694c","ae925f","d4b477","ede0a0","211d1c","d34945","4194c2","ffce60"]
PALETTE=set(C(h) for h in pal_hex)
def choose(a,colors):
 return np.logical_or.reduce([np.all(a[:,:,:3]==RGB(c),axis=2) for c in colors])
def boxmask(shape,boxes):
 m=np.zeros(shape[:2],bool)
 for x0,y0,x1,y1 in boxes:m[y0:y1+1,x0:x1+1]=True
 return m
def stats(old,new):
 a=np.asarray(old);b=np.asarray(new);m=a[:,:,3]>0;chg=((a[:,:,:3]!=b[:,:,:3]).any(2)&m)
 ys,xs=np.where(chg)
 return {'size':list(old.size),'alpha_equal':np.array_equal(a[:,:,3],b[:,:,3]),'bbox_equal':old.getbbox()==new.getbbox(),'opaque':int(m.sum()),'changed':int(chg.sum()),'changed_bbox':[int(xs.min()),int(ys.min()),int(xs.max()+1),int(ys.max()+1)] if len(xs) else [],'changed_percent':round(float(chg.sum()/m.sum()*100),2)}
def sha(file):return hashlib.sha256(file.read_bytes()).hexdigest()
def out_image(name,src,b):
 a=np.asarray(src)
 assert np.array_equal(a[:,:,3],b[:,:,3]) and b.shape==a.shape
 changed=((a[:,:,:3]!=b[:,:,:3]).any(2))&(a[:,:,3]>0)
 assert set(tuple(c) for c in b[changed,:3])<=PALETTE
 out=Image.fromarray(b,'RGBA');out.save(OUT/name,optimize=True)
 src.save(SRC/name,optimize=True)
 return out
def masked_paint(b,a,mask,points,col,kind='line',w=1):
 im=Image.new('1',(a.shape[1],a.shape[0]));d=ImageDraw.Draw(im)
 if kind=='line':d.line(points,fill=1,width=w)
 elif kind=='polygon':d.polygon(points,fill=1)
 elif kind=='rect':d.rectangle(points,fill=1)
 elif kind=='point':d.point(points,fill=1)
 paint=np.array(im,dtype=bool)&mask&(a[:,:,3]>0)
 b[paint,:3]=RGB(col)
def mapped(a,b,mask,table):
 for old,new in table.items():
  m=mask&np.all(a[:,:,:3]==RGB(old),axis=2)&(a[:,:,3]>0)
  b[m,:3]=RGB(new)
records=[];proofs=[]
# Fountain, current exact R3 dimensions and silhouette.
name='tree5_144x152.png';basefile=BASE/'v26_manual'/name
old=Image.open(basefile).convert('RGBA');a=np.asarray(old);b=a.copy()
water_palette=["2d4652","426d7c","5b94ab","7eb7cc","b2d8df"]
water_region=boxmask(a.shape,[(33,39,39,52),(7,47,65,60)])
water=choose(a,water_palette)&water_region
# More saturated middle blue, still the project's existing blue accent.
mapped(a,b,water,{"5b94ab":"4194c2","7eb7cc":"5b94ab"})
# Broken, layered reflection strips anchored inside the water, no full-screen color pass.
# Preserve darker back and rim; draw blue midtones and upper-left daylight reflection.
for pts,col in [
 ([(18,50),(26,50),(31,51)],"5b94ab"),
 ([(13,53),(18,52),(22,52),(26,53)],"4194c2"),
 ([(11,55),(16,56),(22,56),(27,55)],"5b94ab"),
 ([(26,54),(29,53),(32,53)],"7eb7cc"),
 ([(40,51),(45,51),(49,52),(52,52)],"5b94ab"),
 ([(44,54),(48,53),(53,53),(57,54)],"5b94ab"),
 ([(41,57),(47,57),(52,56)],"7eb7cc"),
 ([(30,57),(35,58),(39,58)],"5b94ab"),
 ([(15,54),(20,54)],"7eb7cc"),
 ([(48,51),(52,52)],"7eb7cc")
]:masked_paint(b,a,water,pts,col)
# Static 2+1 tone impact foam broken oval. Current moving ring/streak overlay adds temporal variation.
masked_paint(b,a,water,[(30,54),(33,53),(39,53),(42,54)],"7eb7cc")
masked_paint(b,a,water,[(31,55),(34,56),(39,56),(42,55)],"5b94ab")
masked_paint(b,a,water,[(34,53),(36,52),(38,53)],"b2d8df")
masked_paint(b,a,water,[(33,55),(35,55)],"b2d8df")
masked_paint(b,a,water,[(39,54),(41,55)],"7eb7cc")
masked_paint(b,a,water,[(32,52),(40,52),(37,56)],"b2d8df",'point')
# Long coherent medium blue fall. Leave selected pale highlights so the new moving streaks read.
fall=boxmask(a.shape,[(34,39,39,53)])&water
masked_paint(b,a,fall,[(34,40),(34,46),(34,51),(33,53)],"4194c2")
masked_paint(b,a,fall,[(35,39),(35,49),(35,52)],"5b94ab")
masked_paint(b,a,fall,[(36,39),(36,45),(36,53)],"7eb7cc")
masked_paint(b,a,fall,[(37,42),(37,49),(38,52)],"7eb7cc")
masked_paint(b,a,fall,[(36,40),(36,42),(37,46),(36,50)],"b2d8df",'point')
# Replace round monotonous leafy blocks with hand-shaped leaf fans within each
# original ivy alpha silhouette (RGB only). Leave carved stone intact.
ivy=choose(a,["263e2d","385b3e","4f7d4c","6ca35f","a2cf73"])&boxmask(a.shape,[(6,23,17,47),(55,23,66,48)])
# Dark connected base around individual fan shapes.
b[ivy,:3]=RGB("385b3e")
fans=[
 ((8,27),(10,24),(12,25),(11,28),(9,30)),((12,27),(15,24),(16,27),(14,29),(12,29)),
 ((7,34),(9,31),(11,32),(10,35),(8,37)),((11,35),(15,33),(16,35),(14,38),(11,39)),
 ((9,42),(11,39),(14,40),(13,43),(10,46)),((13,43),(16,41),(16,44),(14,46)),
 ((57,26),(59,24),(62,26),(61,28),(58,30)),((60,28),(63,26),(64,29),(62,31)),
 ((57,34),(59,32),(61,33),(60,36),(58,38)),((61,36),(64,33),(65,35),(63,38),(61,39)),
 ((56,43),(59,40),(61,42),(59,45),(56,46)),((60,44),(63,41),(64,44),(61,47))
]
for i,pts in enumerate(fans):
 masked_paint(b,a,ivy,list(pts),"4f7d4c" if i%3 else "6ca35f",'polygon')
for pts in [[(9,28),(11,26)],[(13,27),(15,26)],[(8,35),(10,33)],[(12,37),(14,35)],[(10,43),(12,41)],[(14,44),(15,42)],[(58,28),(60,26)],[(61,29),(63,28)],[(58,35),(60,33)],[(62,37),(64,35)],[(57,44),(59,42)],[(61,45),(63,43)]]:
 masked_paint(b,a,ivy,pts,"6ca35f")
masked_paint(b,a,ivy,[(10,25),(14,26),(9,33),(13,35),(11,41),(15,43),(59,25),(63,28),(59,33),(63,35),(58,42),(62,43)],"a2cf73",'point')
# Preserve the original shaded silhouette but avoid a mechanically uniform black
# toe strip: warmer left foot relief, cool shadowed right, irregular mortar breaks.
foot=boxmask(a.shape,[(12,69,59,75)])
mapped(a,b,foot&boxmask(a.shape,[(13,71,34,74)]),{"343941":"515963","211d1c":"433a32","75808c":"8c735a"})
mapped(a,b,foot&boxmask(a.shape,[(35,72,58,74)]),{"211d1c":"343941"})
for pts,col in [([(15,71),(19,71),(22,72)],"b59b7b"), ([(25,72),(28,72),(30,73)],"8c735a"), ([(33,71),(36,71)],"9ba3ab"), ([(40,73),(45,73)],"515963"), ([(49,72),(53,72),(55,71)],"75808c"), ([(21,73),(22,74)],"695344"), ([(37,72),(37,74)],"343941")]:
 masked_paint(b,a,foot,pts,col)
new=out_image(name,old,b)
records.append({'key':'tree5','file':name,'world_anchor':[1100,859],'render':[144,152],'native':list(old.size),'candidate_flag':'art_manual_v27','baseline':str(basefile.relative_to(BASE)),'metrics':stats(old,new),'sha256':sha(OUT/name),'baseline_sha256':sha(basefile)})
proofs.append(('Fountain 144×152',old,new))
# Keep fade identical alpha from current V26 exact mask; new RGB only where occupied.
fade='tree5fade_144x152.png';src=Image.open(BASE/'v26_manual'/fade).convert('RGBA');fa=np.asarray(src).copy();m=(fa[:,:,3]>0)&(a[:,:,3]>0);fa[m,:3]=b[m,:3]
nf=out_image(fade,src,fa)
assert np.array_equal(np.asarray(src)[:,:,3],np.asarray(nf)[:,:,3])
assert np.array_equal(np.asarray(nf)[:,:,3]>0,np.asarray(new)[:,:,3]>0)
records.append({'key':'tree5fade','file':fade,'world_anchor':[1100,859],'render':[144,152],'metrics':stats(src,nf),'sha256':sha(OUT/fade),'baseline_sha256':sha(BASE/'v26_manual'/fade)})
# Facades: pane-local warm color ramps and selected roof tile ridge highlights.
# Coordinates from actual native V26 sprites. No polygon redraw of architecture or frames.
HOUSES=[
 {'key':'house0','source':'v26_manual/house0_204x202.png','anchor':[804,768],
  'windows':[(19,40,31,50),(21,62,30,70),(26,69,32,75),(47,63,51,67),(54,65,60,76),(84,61,92,67)],
  'roof':[(30,15,43,22),(43,12,57,20),(58,7,72,15),(31,27,47,33),(53,22,67,28),(48,31,61,36)],'roof_type':'green',
  'awning':[(67,46,84,51),(68,51,88,55),(80,44,93,50)]},
 {'key':'house1','source':'v26_manual/house1_212x206.png','anchor':[1392,762],
  'windows':[(29,38,38,46),(13,65,19,70),(31,64,36,69),(64,67,76,77)], # forge window is existing flame pool; do not repaint stone.
  'roof':[(49,16,66,23),(36,23,48,29),(42,33,55,39),(51,43,68,49),(13,51,28,58),(81,28,91,35),(88,46,97,50)],'roof_type':'blue','awning':[]},
 {'key':'house2','source':'v24_manual/house2_220x220.png','anchor':[850,1186],
  'windows':[(20,32,34,41),(24,49,32,57),(52,51,64,59),(80,43,92,51),(97,41,101,51),(77,27,82,35),(34,84,39,90),(56,82,59,87),(66,79,73,85),(87,73,95,79)],
  'roof':[(35,17,52,23),(54,12,70,19),(73,9,89,17),(47,25,63,32),(63,21,78,27),(74,36,92,42),(41,35,58,42)],'roof_type':'red','awning':[]},
 {'key':'housePilot0','source':'v26_manual/housePilot0_180x178.png','anchor':[1352,1210],
  'windows':[(18,36,29,44),(20,55,27,64),(42,55,48,64),(74,54,80,60),(59,31,66,37)],
  'roof':[(33,13,49,19),(48,9,65,15),(65,7,77,13),(21,23,35,30),(32,22,48,30),(42,38,53,43),(71,25,81,32)],'roof_type':'blue',
  'awning':[(58,41,83,53)]},
 {'key':'housePilot2','source':'v26_manual/housePilot2_190x190.png','anchor':[541,766],
  'windows':[(17,28,29,38),(19,42,29,49),(45,47,52,55),(66,42,77,49),(81,38,89,46),(64,23,70,30),(49,68,52,74),(59,66,64,72),(75,61,80,67)],
  'roof':[(39,14,54,21),(54,8,70,15),(70,5,80,12),(26,20,39,27),(35,28,49,32),(51,29,64,35),(74,25,88,31)],'roof_type':'blue','awning':[]}
]
# gold/earth warm glass accents: gold base transitions in selected pane boxes,
# preserve wood and black frame. Upper-left lit pane clusters only.
for rec in HOUSES:
 srcfile=BASE/rec['source'];old=Image.open(srcfile).convert('RGBA');a=np.asarray(old);b=a.copy()
 mask=boxmask(a.shape,rec['windows'])
 mapped(a,b,mask,{"80694c":"ae925f","ae925f":"d4b477","b59b7b":"d4b477","d4b477":"ede0a0","d9c3a1":"ede0a0"})
 # Warm amber brightest core within already-lit bright pixels, never architectural beam.
 # Existing project gold4 is deliberately limited to actual source pane interiors.
 # Roof ridge highlight is very local, drawn only on matching slate/green/red source ramps.
 roof=boxmask(a.shape,rec['roof'])
 table={"blue":{"6979a0":"91a2be","91a2be":"bbc8d7"},"green":{"4f7d4c":"6ca35f","6ca35f":"a2cf73"},"red":{"a65d57":"ce7870","ce7870":"e4a795"}}[rec['roof_type']]
 # Restrict to connected source highlights (has adjacent darker tile or boundary); no uniform color wash.
 for src,newc in table.items():
  col=np.all(a[:,:,:3]==RGB(src),axis=2)
  # Keep existing motif cluster tips, never multiply every tile. 2px segments from deterministic grain-free mask.
  y,x=np.indices(col.shape)
  highlight=roof&col&((y%5==0)|(y%5==1))&((x//4+y//5)%3!=0)&(a[:,:,3]>0)
  b[highlight,:3]=RGB(newc)
 mask=boxmask(a.shape,rec['awning'])
 # A few individual sunlit folds, not a flattened full canopy. Every original
 # dark crease and lower fabric plane remains intact.
 if rec['key']=="house0":
  accents=mask&boxmask(a.shape,[(67,46,71,48),(73,48,77,50),(79,47,83,50),(84,46,88,48)])
  mapped(a,b,accents,{"ae925f":"d4b477","d4b477":"ede0a0","b59b7b":"d4b477","4f7d4c":"6ca35f"})
 if rec['key']=="housePilot0":
  accents=mask&boxmask(a.shape,[(59,42,63,45),(64,42,67,45),(70,43,73,45),(77,43,80,45)])
  mapped(a,b,accents,{"ae925f":"d4b477","d4b477":"ede0a0","b59b7b":"d4b477","a65d57":"ce7870"})
 name=srcfile.name;new=out_image(name,old,b)
 item={'key':rec['key'],'file':name,'world_anchor':rec['anchor'],'render':[2*old.width,2*old.height],'candidate_flag':'art_manual_v27','baseline':rec['source'],'metrics':stats(old,new),'SHA256':sha(OUT/name),'baseline_sha256':sha(srcfile),'windows':rec['windows'],'roof':rec['roof'],'awning':rec['awning']}
 records.append(item);proofs.append((rec['key'],old,new))
# Market canopy: R1 native already approved, only selective warm fold edges. Existing produce/counter unchanged.
name='roadMarket0_150x98.png';srcfile=BASE/'v26_manual'/name
old=Image.open(srcfile).convert('RGBA');a=np.asarray(old);b=a.copy()
msk=boxmask(a.shape,[(4,3,70,18)])
# A handful of sun-facing yellow ridge segments, retaining green folds; localized tone difference.
for pts in [[(14,5),(16,5)],[(23,6),(24,6)],[(31,5),(34,5)],[(48,6),(50,6)],[(58,5),(60,5)]]:
 masked_paint(b,a,msk&choose(a,['ae925f','d4b477','ede0a0']),pts,'ede0a0')
for pts in [[(10,6),(12,6)],[(27,7),(28,7)],[(41,6),(43,6)],[(55,7),(56,7)],[(67,6),(68,6)]]:
 masked_paint(b,a,msk&choose(a,['4f7d4c','6ca35f']),pts,'a2cf73')
# Lower folded valance receives tiny coherent seam highlights.
for pts in [[(11,17),(12,17)],[(29,18),(30,18)],[(46,17),(47,17)],[(62,18),(63,18)]]:
 masked_paint(b,a,msk&choose(a,['4f7d4c','6ca35f']),pts,'6ca35f')
assert np.array_equal(a[23:],b[23:])
new=out_image(name,old,b)
records.append({'key':'roadMarket0','file':name,'world_anchor':[1390,1010],'render':[150,98],'metrics':stats(old,new),'SHA256':sha(OUT/name),'baseline_sha256':sha(srcfile)})
if stats(old,new)['changed']>0:proofs.append(('Road Market',old,new))
fade='roadMarket0fade_150x98.png';src=Image.open(BASE/'v26_manual'/fade).convert('RGBA');fa=np.asarray(src).copy();m=(fa[:,:,3]>0)&(a[:,:,3]>0);fa[m,:3]=b[m,:3];nf=out_image(fade,src,fa)
records.append({'key':'roadMarket0fade','file':fade,'world_anchor':[1390,1010],'render':[150,98],'metrics':stats(src,nf),'SHA256':sha(OUT/fade)})
# Existing actual 20x33 native lantern. Correct green glass to directional amber.
name='tree4_40x66.png';old=Image.open(SRC/name).convert('RGBA');a=np.asarray(old);b=a.copy()
glass=boxmask(a.shape,[(12,11,18,17)])&choose(a,['263e2d','385b3e','4f7d4c','6ca35f','a2cf73','80694c','ae925f','d4b477','ede0a0','a65d57','ce7870'])
mapped(a,b,glass,{"263e2d":"594833","385b3e":"80694c","4f7d4c":"ae925f","6ca35f":"d4b477","a2cf73":"ede0a0","80694c":"ae925f","ae925f":"d4b477"})
masked_paint(b,a,glass,[(15,12),(15,16)],"ede0a0")
masked_paint(b,a,glass,[(14,13),(16,13)],"d4b477")
masked_paint(b,a,glass,[(13,16),(17,16)],"ae925f")
new=out_image(name,old,b)
records.append({'key':'tree4','file':name,'world_anchors':[[721,840],[963,840],[1226,979],[1470,979],[1607,840]],'render':[40,66],'metrics':stats(old,new),'SHA256':sha(OUT/name),'baseline':'actual V26 Painter.baked(tree4,40,66,pilot=true,legacy=true)'})
proofs.append(('Local lamp',old,new))
# Native before/after evidence at matched nearest size; not engine screenshots.
font=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf',17)
head=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf',20)
for i,(k,old,new) in enumerate(proofs):
 s=5 if old.width<=75 else 4;W,H=old.width*s,old.height*s
 board=Image.new('RGB',(2*W+76,H+99),'#53614f');d=ImageDraw.Draw(board)
 d.text((12,8),k+' • localized native source accents',font=head,fill='#ede0a0')
 for j,(lab,img) in enumerate([('V26 exact source',old),('V27 candidate',new)]):
  x=18+j*(W+34);d.text((x,37),lab,font=font,fill='#d9c3a1')
  z=img.resize((W,H),Image.Resampling.NEAREST);board.paste(z,(x,64),z)
 d.text((12,H+72),'Identical alpha/footprint. Source-only, not engine screenshot.',font=font,fill='#d9c3a1')
 board.save(PROOF/(str(i)+'_A-B.png'))
manifest={'candidate_flag':'art_manual_v27','scope':'only exact listed world slots; preserve V26 elsewhere; user-facing animation/timing unchanged except fountain visual flow','fountain':{'spout':[1,-73],'impact':[1,-43],'ellipse_center':[1,-42],'radii':[46,9],'source_native':[72,76],'render':[144,152],'collider_unchanged':[95,48],'fade_alpha':81,'water_accent':'4194c2 from existing project palette (only fountain blue)'},
 'facades_fade_rule':'copy revised RGB only into exact existing V26 fade occupied normal overlap; preserve fade alpha and geometry; do not globally replace source; exact placement gate needed',
 'source_provenance':'all original approved Çanardı V26 native sprites retouched; no external asset, shader overlay or global grading',
 'files':records}
(P/'focal_manifest.json').write_text(json.dumps(manifest,indent=2))
for r in records:print(r['key'],r['metrics'])
