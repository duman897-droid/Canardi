"""Original native-pixel fence material refinement using exact V25 engine-exported alpha."""
from pathlib import Path
import hashlib,json
import numpy as np
from PIL import Image,ImageDraw
P=Path(__file__).resolve().parent
f=P/'tree6_66x32_v25_native.png';im=np.array(Image.open(f).convert('RGBA'));out=im.copy()
assert im.shape==(16,33,4)
def c(s):return tuple(bytes.fromhex(s))
INK=c('211d1c');W0=c('3a302a');W1=c('55463a');W2=c('78634e');W3=c('a4896d');W4=c('c4af90');E1=c('695344'); E2=c('8c735a');G1=c('80694c');G2=c('ae925f');G3=c('d4b477');E3=c('b59b7b')
opaque=im[:,:,3]>0
for y in range(16):
 for x in range(33):
  if not opaque[y,x]:continue
  # Ground contact leaf moss at lower tips remains exact source pigment.
  r,g,b=im[y,x,:3]
  if g>r*1.08 and y>=12:continue
  post=min([3,16,30],key=lambda n:abs(x-n));d=x-post
  # Three square-section posts, caps top-lit left and undercut dark.
  if abs(d)<=2 or (abs(d)<=3 and y in [1,2,12,13,14]):
   if y==0:color=W3 if -1<=d<=1 else W1
   elif y==1:color=G3 if d<0 else G2 if d==0 else G1
   elif y==2:color=W2 if d<=0 else W1
   elif y>=13:color=W1 if d>=0 else W2
   elif y in [6,7,11]:color=W1 if d>=0 else W2
   else:color=E3 if d==-1 and y in [3,4,5,8,9,10] else W3 if d<=0 else W2 if d==1 else W0
   if y in [4,5,9,10] and d==1:color=W1
   out[y,x,:3]=color;continue
  # Horizontal rails: long-lived grain on face, square edges not flat red.
  if y in [3,4,5,6,7,8,9,10,11]:
   if y in [3,8]:color=E3 if x%8<6 else W3
   elif y in [4,9]:color=W3 if x%6 in [1,2,3] else E2
   elif y in [5,10]:color=W2 if x%7 in [0,1,2] else E2
   elif y in [6,11]:color=W1
   else:color=W0
   # dark join/nail at the ends of each rail, no new alpha.
   if x in [7,13,20,27] and y in [4,9]:color=W1
   out[y,x,:3]=color
  else:
   # Existing edge and contact shadow kept, warm timber ramp only.
   lum=.2126*r+.7152*g+.0722*b
   out[y,x,:3]=INK if lum<33 else W0 if lum<60 else W1 if lum<90 else W2
assert np.array_equal(out[:,:,3],im[:,:,3])
Image.fromarray(out,'RGBA').save(P/'tree6_66x32_v26_native.png')
for sc in [2,12]:
 w,h=33*sc,16*sc;a=Image.new('RGBA',(2*w,28+h),'#344950')
 for i,m in enumerate([im,out]):a.alpha_composite(Image.fromarray(m,'RGBA').resize((w,h),Image.Resampling.NEAREST),(i*w,28))
 d=ImageDraw.Draw(a)
 if sc==2:d.text((4,8),'V25',fill='white');d.text((w+4,8),'V26',fill='white')
 else:d.text((4,8),'V25 exact engine baked fence',fill='white');d.text((w+4,8),'V26 native warm timber',fill='white')
 a.save(P/f'fence_NATIVE_AB_{sc}x.png')
d={'size':[33,16],'alpha_exact':True,'opaque_count':int(opaque.sum()),'changed_pixels':int((opaque&np.any(out[:,:,:3]!=im[:,:,:3],axis=2)).sum()),'base_rgba_sha256':hashlib.sha256(im.tobytes()).hexdigest(),'candidate_rgba_sha256':hashlib.sha256(out.tobytes()).hexdigest(),'base_file_sha256':hashlib.sha256(f.read_bytes()).hexdigest(),'candidate_file_sha256':hashlib.sha256((P/'tree6_66x32_v26_native.png').read_bytes()).hexdigest()}
(P/'fence_metrics.json').write_text(json.dumps(d,indent=2));print(d)
