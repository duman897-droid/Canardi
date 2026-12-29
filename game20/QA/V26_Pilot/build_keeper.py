"""Original native-pixel art pass over owned 20 canonical Diken Nöbetçisi poses.
Exact alpha, 56x41 dimensions, pose coverage and attack glyph mask preserved.
No resizing, procedural random detail, gameplay changes or external assets.
python3 build_keeper.py [game20] [output_dir]
"""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont
import numpy as np, sys, json, hashlib
HERE=Path(__file__).resolve().parent
GAME=Path(sys.argv[1]) if len(sys.argv)>1 else HERE.parent.parent/'integrated/game20'
OUT=Path(sys.argv[2]) if len(sys.argv)>2 else HERE
OUT.mkdir(parents=True,exist_ok=True)
PHASES=('idle','walk1','walk2','slam','fan')
# Existing keeper material palette; explicit original actor ramps, art direction
# matched to local stone/wood/moss family. Bright activation glints are reserved.
SOURCE={'ink':'111517','shadow':'342a22','deep':'67482d','bark':'93683e','light':'bc8c53','rim':'e2b26d','moss':'3d5a2c','leaf':'aab753','core':'b87436','glow':'faa340','flare':'ffe06e'}
TARGET={'ink':'211d1c','shadow':'3a302a','deep':'594833','bark':'8c735a','light':'ba9066','rim':'d9bd91','moss':'385b3e','leaf':'a2cf73','core':'b78143','glow':'ffb753','flare':'ffe891'}
# Wood shadow/rim and moss values are source-owned derivation; bright amber
# is actor-only. No transparent or outline pixel gains/loses alpha.
ART={'cut':'49372d','cut_light':'70513b','grain':'a4896d','edge':'d9bd91','deep_leaf':'263e2d','fern':'6ca35f','leaf_rim':'c0d88b','core_low':'80694c','core_high':'d4b477','core_glint':'ede0a0'}
def rgb(s):return tuple(bytes.fromhex(s))
def srcmask(a,keys):
 return np.logical_or.reduce([np.all(a[:,:,:3]==rgb(SOURCE[k]),axis=-1) for k in keys])
def material_stroke(im,old,pts,col,keys,width=1):
 layer=Image.new('L',im.size,0);d=ImageDraw.Draw(layer);d.line(pts,fill=255,width=width)
 mask=np.array(layer)>0;mask &= srcmask(old,keys);mask &= old[:,:,3]>0
 arr=np.array(im);arr[mask,:3]=rgb(col);return Image.fromarray(arr)
def stroke(im,a,pts,k,keys=('deep','bark','light','rim'),width=1):
 return material_stroke(im,a,pts,ART.get(k,TARGET.get(k,k)),keys,width)
def contour_strokes(im,a,heading,phase):
 # Head coordinates are stable across gait. Slam elevates arms but lowers
 # central crown by one pixel; side-view head 2px offset from center.
 dy=(1 if phase=='slam' else 0)+(1 if heading in (1,3) else 0)
 dx=2 if heading==1 else (-2 if heading==3 else 0)
 def go(pts,k,keys=('deep','bark','light','rim'),width=1):
  nonlocal im
  im=stroke(im,a,[(x+dx,y+dy) for x,y in pts],k,keys,width)
 # Segmented horn grain marks visible at tip/branch base, never expand silhouette.
 go([(12,4),(13,5),(16,5)],'edge')
 go([(41,4),(42,5),(44,4)],'grain')
 go([(17,3),(17,4),(18,6)],'cut_light')
 go([(38,3),(38,5),(39,6)],'cut_light')
 # Brow/crown: layered green crest with dark under-leaf folds and short highlights.
 go([(23,6),(25,6),(26,7)],'deep_leaf',('moss','leaf'))
 go([(30,6),(32,6),(34,8)],'deep_leaf',('moss','leaf'))
 go([(23,5),(26,5),(27,6)],'leaf_rim',('leaf',))
 go([(29,5),(31,5),(33,7)],'fern',('moss','leaf'))
 go([(25,7),(27,7),(28,8)],'fern',('moss',))
 go([(32,8),(34,8),(35,7)],'fern',('moss',))
 # Chestnut helmet grain deliberately differs by view; glow pixels never overwritten.
 if heading==0:
  go([(25,10),(25,11),(24,12)],'edge')
  go([(27,9),(27,10),(28,11)],'cut_light')
  go([(23,16),(24,17),(24,18),(25,19)],'grain')
  go([(33,16),(32,17),(32,18)],'cut_light')
 elif heading==1:
  go([(24,10),(24,12),(23,14),(24,16),(25,18),(25,20)],'cut_light')
  go([(23,11),(23,12),(22,14)],'edge')
  go([(27,11),(28,13),(27,16),(28,18)],'grain')
  go([(30,17),(31,19),(31,20)],'cut_light')
 elif heading==3:
  # Mirror geometry of the same mask, but key-light remains upper left of screen.
  go([(32,10),(32,12),(33,14),(32,16),(31,18),(31,20)],'cut_light')
  go([(29,11),(28,13),(29,16),(28,18)],'edge')
  go([(26,17),(25,19),(25,20)],'cut_light')
  go([(32,11),(32,13),(33,15)],'grain')
 else:
  # Rear cranial bark plates, no eyes or glowing front mask.
  go([(24,10),(24,13),(25,15),(25,18)],'cut_light')
  go([(23,10),(23,12),(24,13)],'edge')
  go([(26,12),(27,13),(27,16),(28,18)],'grain')
  go([(33,11),(32,12),(32,15),(33,17)],'cut')
  go([(31,10),(31,11),(32,12)],'cut_light')
 # Torso: raised wood folds (not metal plates); these accents follow body across
 # gait, except legs which already move and retain original root grain/albedo.
 go([(20,23),(21,25),(21,27),(22,29)],'cut_light')
 go([(19,23),(20,25),(20,26)],'edge')
 go([(34,24),(35,26),(34,29)],'grain')
 go([(22,30),(23,31),(24,33),(25,34)],'cut')
 go([(21,30),(22,31),(23,33)],'grain')
 # Rear backplate and root base preserve orientation, distinct from amber heart.
 if heading==2:
  go([(27,24),(26,26),(27,28),(27,30)],'cut_light')
  go([(25,24),(25,26),(26,27)],'edge')
  go([(30,25),(30,27),(31,29)],'grain')
 # Natural gold seed-shaped inner heart, never added to back-facing frame.
 if heading!=2 and phase!='fan':
  go([(28,23),(29,25),(30,27),(29,29)],'core_low',('core',))
  go([(26,23),(26,25),(27,27)],'core_high',('core',))
  go([(26,24),(27,25)],'core_glint',('rim',))
 # Layered moss patches sit at shoulder and waist; preserve each mask.
 go([(18,18),(19,18),(20,19)],'deep_leaf',('moss','leaf'))
 go([(17,16),(19,16)],'leaf_rim',('leaf',))
 go([(37,19),(38,18),(40,19)],'fern',('moss','leaf'))
 go([(34,32),(35,33),(36,34)],'fern',('moss','leaf'))
 # Organic shoulder-collar wood plates: carve sharp creases into underlying
 # bark, bevel each one with a short pale edge rather than dense scattered dots.
 go([(16,20),(18,21),(20,22)],'cut',('bark','light','deep'))
 go([(16,19),(18,20),(19,21)],'grain',('bark','light','deep'))
 go([(39,20),(38,21),(37,22)],'cut',('bark','light','deep'))
 go([(39,19),(38,20),(37,21)],'grain',('bark','light','deep'))
 return im
def arm_strokes(im,a,h,phase):
 # Original arm angles by phase; all are clipped to source wood family. Deliberate
 # transverse nodules and longitudinal grain on each forearm. Keep articulated
 # wood segments with irregular rounded ends, no detached noise.
 dx=1 if h==1 else (-1 if h==3 else 0)
 dy=1 if h in (1,3) else 0
 mirror=h==3
 def go(pts,c,keys=('deep','bark','light','rim')):
  nonlocal im
  if mirror:pts=[(55-x,y) for x,y in pts] # near arm switches in west heading
  im=stroke(im,a,[(x+dx,y+dy) for x,y in pts],c,keys)
 if phase=='slam':
  go([(7,10),(9,11),(10,13),(13,15)],'cut_light')
  go([(8,10),(10,11),(11,12)],'edge')
  go([(13,14),(14,13),(15,14)],'cut')
  go([(9,14),(10,13),(12,13)],'cut')
  go([(8,13),(9,12),(11,12)],'grain')
  go([(47,11),(45,13),(43,14),(42,16)],'cut_light')
  go([(46,12),(44,13),(43,15)],'grain')
  go([(49,9),(50,8)],'edge')
  go([(46,16),(45,15),(44,14)],'cut')
  go([(47,15),(46,14),(45,13)],'grain')
 elif phase=='fan':
  go([(7,18),(10,18),(11,19),(14,19)],'grain')
  go([(10,19),(10,21),(11,22)],'cut_light')
  go([(46,19),(45,20),(45,21)],'cut')
  go([(43,18),(44,18),(46,19),(48,19)],'edge')
  go([(13,20),(14,21),(16,21)],'cut')
  go([(13,19),(14,20),(15,20)],'grain')
  go([(42,20),(43,21),(45,21)],'grain')
 else:
  go([(9,23),(10,23),(11,24),(12,24)],'cut_light')
  go([(7,23),(8,22),(9,21),(11,20)],'grain')
  go([(8,26),(7,27),(6,29)],'cut_light')
  go([(7,24),(7,26),(6,27)],'edge')
  go([(44,23),(46,23),(47,24),(48,26)],'cut_light')
  go([(45,22),(47,23),(48,24)],'grain')
  go([(48,25),(50,26),(51,28)],'cut')
  go([(48,28),(49,29),(49,30)],'grain')
  go([(6,29),(8,30),(9,30)],'cut')
  go([(6,28),(8,29)],'grain')
  go([(48,29),(50,30),(52,30)],'cut')
  go([(48,28),(50,29)],'grain')
 return im
def candidate(p,heading,phase):
 original=Image.open(p).convert('RGBA');a=np.array(original)
 assert original.size==(56,41)
 b=a.copy()
 for k,col in SOURCE.items():
  mask=srcmask(a,[k])&(a[:,:,3]>0)
  b[mask,:3]=rgb(TARGET[k])
 im=Image.fromarray(b)
 im=contour_strokes(im,a,heading,phase)
 im=arm_strokes(im,a,heading,phase)
 # Preserve original glowing mask footprint and alpha exactly. Re-map every active
 # glint explicitly even if any later material strokes overlapped.
 b=np.array(im)
 for k in ('glow','flare'):
  mask=srcmask(a,[k])&(a[:,:,3]>0)
  b[mask,:3]=rgb(TARGET[k])
 assert np.array_equal(a[:,:,3],b[:,:,3])
 assert np.array_equal(a[a[:,:,3]==0],b[a[:,:,3]==0])
 return original,Image.fromarray(b)
def main():
 data=[];imgs={}
 for h in range(4):
  for phase in PHASES:
   src=GAME/'art'/f'rootKeeper{h}_{phase}.png'
   old,new=candidate(src,h,phase)
   dst=OUT/f'v26Keeper{h}_{phase}.png'
   new.save(dst,optimize=True)
   a,b=np.array(old),np.array(new);m=a[:,:,3]>0
   # Compare silhouette and dark contour mask; every source ink pixel preserved
   # as intended mapped contour, all transparent original source bytes retained.
   ink_src=srcmask(a,['ink']) & m
   ink_dst=np.all(b[:,:,:3]==rgb(TARGET['ink']),axis=-1)&m
   assert np.array_equal(ink_src,ink_dst)
   glow_src=srcmask(a,['glow','flare'])&m
   glow_dst=(np.all(b[:,:,:3]==rgb(TARGET['glow']),axis=-1)|np.all(b[:,:,:3]==rgb(TARGET['flare']),axis=-1))&m
   assert np.array_equal(glow_src,glow_dst)
   data.append(dict(source=src.name,output=dst.name,width=56,height=41,alpha_exact=True,ink_mask_exact=True,activation_mask_exact=True,old_sha=hashlib.sha256(src.read_bytes()).hexdigest(),new_sha=hashlib.sha256(dst.read_bytes()).hexdigest(),opaque=int(m.sum()),changed=int(np.any(a!=b,axis=-1).sum()),old_rgb=len(np.unique(a[m,:3],axis=0)),new_rgb=len(np.unique(b[m,:3],axis=0))))
   imgs[h,phase]=(old,new)
   from existing_palette_reference import map_actor
   base=a.copy()
   for k,c in SOURCE.items():
    mat=srcmask(a,[k])&m
    base[mat,:3]=rgb(map_actor(c))
   imgs[h,'existing_'+phase]=(Image.fromarray(base),new)
   data[-1]['existing_palette_offline_changed']=int(np.any(base!=b,axis=-1).sum())
   data[-1]['existing_palette_offline_rgb']=len(np.unique(base[m,:3],axis=0))
 (OUT/'keeper_metrics.json').write_text(json.dumps(data,indent=2)+'\n')
 for scale in [2,4]:
  # Source A/B sheets at actual 112x82 and 4x native. No engine capture.
  w,h=56*scale,41*scale
  pad=8
  board=Image.new('RGB',(5*(2*w+pad)+pad,4*(h+pad+14)+pad),(52,57,65));d=ImageDraw.Draw(board)
  f=ImageFont.load_default()
  for hd in range(4):
   for j,phase in enumerate(PHASES):
    x=pad+j*(2*w+pad);y=pad+hd*(h+pad+14)
    d.text((x,y),f'{hd} {phase}: old | new',fill=(200,203,206),font=f)
    for k,im in enumerate(imgs[hd,phase]):
     pic=im.resize((w,h),Image.Resampling.NEAREST);board.paste(pic,(x+k*w,y+14),pic)
  board.save(OUT/f'keeper_ab_{scale}x.png',optimize=True)
  baseboard=Image.new('RGB',board.size,(52,57,65));d2=ImageDraw.Draw(baseboard)
  for hd in range(4):
   for j,phase in enumerate(PHASES):
    x=pad+j*(2*w+pad);y=pad+hd*(h+pad+14)
    d2.text((x,y),f'{hd} {phase}: V25 est | V26',fill=(200,203,206),font=f)
    for k,im in enumerate(imgs[hd,'existing_'+phase]):
     pic=im.resize((w,h),Image.Resampling.NEAREST);baseboard.paste(pic,(x+k*w,y+14),pic)
  baseboard.save(OUT/f'keeper_v25_offline_ab_{scale}x.png',optimize=True)
 print(f'{len(data)} poses with exact alpha/ink/activation masks; {sum(x["opaque"] for x in data)} opaque, {sum(x["changed"] for x in data)} recolored native pixels')
if __name__=='__main__':main()
