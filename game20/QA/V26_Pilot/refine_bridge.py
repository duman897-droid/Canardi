"""Original native wood retouch. Existing V25 bridge RGBA alpha and rails mask are invariant."""
from pathlib import Path
from PIL import Image, ImageDraw
import numpy as np, hashlib, json, math
ROOT=Path(__file__).resolve().parent; BASE=ROOT.parent/'integrated/game20/art'
src=BASE/'v23_palette_r2b/house3_268x120.png'
im=np.array(Image.open(src).convert('RGBA')); out=im.copy(); opaque=im[:,:,3]>0
rail=np.array(Image.open(BASE/'house3Rail.png').convert('RGBA').resize((134,60),Image.Resampling.NEAREST))[:,:,3]>=102
def col(s):return tuple(bytes.fromhex(s))
INK=col('211d1c'); W0=col('3a302a'); W1=col('55463a'); W2=col('78634e'); W3=col('a4896d'); W4=col('c4af90')
E1=col('695344'); E2=col('8c735a'); E3=col('b59b7b')
G1=col('80694c'); G2=col('ae925f'); G3=col('d4b477')
# deck planks each separate board, 5–8 native px widths. Subtle warm face variation.
starts=[12,18,25,31,38,45,51,58,65,71,78,85,91,98,105,111,119,126]
faces=[W3,E2,W3,W3,E2,W3,E2,W3,W3,E2,W3,E2,W3,W3,E2,W3,E2,W3]
for y in range(60):
 for x in range(134):
  if not opaque[y,x]:continue
  # Hanging lanterns and rope silhouette remain authored, including caps.
  if y<20:continue
  post_x=min([4,36,67,97,130],key=lambda a:abs(x-a))
  dist=x-post_x
  back_x=min([7,39,66,94,125],key=lambda a:abs(x-a))
  # Surface from rear timber curb to front rail, leave existing foreground rails.
  if 21<=y<=39 and 11<=x<=124 and not rail[y,x] and not (y<=25 and abs(x-back_x)<=2):
   if y==21:out[y,x,:3]=W1;continue
   if y==22:out[y,x,:3]=G1;continue
   n=max([i for i,s in enumerate(starts) if s<=x],default=0)
   q=x-starts[n]
   next_start=starts[n+1] if n+1<len(starts) else 132
   # Top-lit worn boards: low-contrast seam with intermittent darker splits.
   # Avoid uniform slat panels; stagger grain and nail marks between each board.
   c=faces[n]
   if q==0:c=W2 if y not in [26+n%3,27+n%3,35] else W1
   elif q==1:c=W3 if n%3==1 else E3 if 23<=y<=32 else W3
   elif y>=38:c=W2 if n%4<2 else E2
   elif y==23:c=E3 if n%3==0 else W3
   elif q>=next_start-starts[n]-1:c=E2
   elif q==2 and (n*13+y)%19 in [8,9,10,11,12]:c=E2 if faces[n]==W3 else W2
   elif q==3 and y in range(26+(n%3),31+(n%3)):c=E2 if n%2 else W2
   elif q==4 and y in range(30-(n%3),34-(n%3)):c=E3 if faces[n]==W3 and n%3==0 else W3
   if n%4==1 and q==2 and y in [24,36]:c=W1
   # Surface wear along walking center, not every board edge.
   if y in [29,30] and q in [3,4] and n in [1,4,7,11,14]:c=E3 if y==29 else W3
   out[y,x,:3]=c;continue
  # Keep hand-painted rail posts, rope caps, lower arches and lantern shapes.
  # Selective warmer broad beam lip, preserve structural shadows and carving.
  if y==40 and not rail[y,x] and im[y,x,0]>=130 and x%17 in [5,6,7,8,9]:
   out[y,x,:3]=G2
  if y==42 and not rail[y,x] and im[y,x,0]>=105 and x%19 in [4,5,6,7]:
   out[y,x,:3]=E1
  # Broad existing upright color clusters: nudge highlights toward material wood
  # only at existing lit pixels; never create flat new posts over original details.
  if rail[y,x] and abs(dist)<=4 and 34<=y<=55 and tuple(im[y,x,:3])==G2 and (x+y)%5==0:
   out[y,x,:3]=W3
# Preserve authored transparent RGB and exact 8-bit alpha.
assert np.array_equal(im[:,:,3],out[:,:,3])
out[~opaque]=im[~opaque]
Image.fromarray(out,'RGBA').save(ROOT/'house3_268x120_v26_native.png')
# Full front rail witness derived from same alpha mask unchanged; engine must use original Godot resize.
t=out.copy();t[~rail,3]=0
old=im.copy();old[~rail,3]=0
assert np.array_equal(old[:,:,3],t[:,:,3])
Image.fromarray(t,'RGBA').save(ROOT/'house3_268x120_v26_rail_witness.png')
# Native game pitch (2x exact), then enlarged inspection.
for scale in [2,6]:
 w,h=134*scale,60*scale
 board=Image.new('RGBA',(2*w,h+28),'#344950')
 for j,v in enumerate([im,out]):
  a=Image.fromarray(v,'RGBA').resize((w,h),Image.Resampling.NEAREST)
  board.alpha_composite(a,(j*w,28))
 d=ImageDraw.Draw(board);d.text((8,7),'V25 exact native source',fill='white');d.text((w+8,7),'V26 authored native bridge',fill='white')
 board.save(ROOT/f'bridge_NATIVE_AB_{scale}x.png')
metric={
 'base':str(src.relative_to(BASE)),'candidate':'house3_268x120_v26_native.png','size':[134,60],
 'source_alpha_exact':True,'front_rail_witness_mask_exact':True,
 'opaque_count':int(opaque.sum()),'changed_opaque_pixels':int((np.any(out[:,:,:3]!=im[:,:,:3],axis=2)&opaque).sum()),
 'base_rgba_sha256':hashlib.sha256(im.tobytes()).hexdigest(),'candidate_rgba_sha256':hashlib.sha256(out.tobytes()).hexdigest(),
 'prebaked_file_sha256':hashlib.sha256(src.read_bytes()).hexdigest(),'candidate_file_sha256':hashlib.sha256((ROOT/'house3_268x120_v26_native.png').read_bytes()).hexdigest(),
 'front_mask_source_sha256':hashlib.sha256((BASE/'house3Rail.png').read_bytes()).hexdigest(),
 'scope':'native pixel color only; raw 544x250 and front rail mask untouched; no geometry, new runtime texture size 134x60 unchanged'
}
(ROOT/'bridge_metrics.json').write_text(json.dumps(metric,indent=2))
print(metric)
