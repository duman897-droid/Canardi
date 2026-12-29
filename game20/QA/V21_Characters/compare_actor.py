from PIL import Image,ImageDraw,ImageFont
from pathlib import Path
import numpy as np
font=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf',24)
sub=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf',17)
def label(d,xy,s,f=font): d.text(xy,s,font=f,fill=(231,228,220))
def img(r,rev,name):
 return Image.open(f'proof/{rev}{r}/{name}.png').convert('RGB')
def full_sheet(r,name):
 w=1152 if r==16 else 1440; h=648
 out=Image.new('RGB',(w,2*h+130),(20,22,28));d=ImageDraw.Draw(out)
 label(d,(12,12),f'ÇANARDI • V21 karakter pilotu • {16 if r==16 else 20}:9')
 for i,(rev,desc) in enumerate([('before','V20-C önce'),('final','V21 kontrast sonrası')]):
  y=46+i*(h+40);label(d,(12,y),desc,sub);out.paste(img(r,rev,name),(0,y+28))
 out.save(f'new_files/QA/V21_Characters/evidence/{name}_{r}.png',optimize=True)
for r in [16,20]:
 full_sheet(r,'village');full_sheet(r,'forest')
names=['class0','class1','class2','forest_night','attack0','attack1','attack2']
for r in [16,20]:
 w=1152 if r==16 else 1440; cx=w//2
 sw=252; sh=150; dw=sw*2; dh=sh*2
 out=Image.new('RGB',(2*dw+16,7*(dh+48)+65),(20,22,28));d=ImageDraw.Draw(out)
 label(d,(8,10),f'{16 if r==16 else 20}:9 • gerçek motor karelerinden 2× detay')
 label(d,(8,40),'V20-C önce',sub);label(d,(dw+16,40),'V21 sonra',sub)
 for j,n in enumerate(names):
  y=65+j*(dh+48)
  for i,rev in enumerate(['before','final']):
   x=i*(dw+16)
   im=img(r,rev,n).crop((cx-sw//2,245,cx+sw//2,395)).resize((dw,dh),Image.Resampling.NEAREST)
   label(d,(x+6,y+6),n,sub);out.paste(im,(x,y+40))
 out.save(f'new_files/QA/V21_Characters/evidence/actor_detail_{r}.png',optimize=True)
with open('new_files/QA/V21_Characters/logs/pixel_scope.txt','w') as f:
 for r in [16,20]:
  for name in ['village','forest','forest_night','class0','class1','class2','attack0','attack1','attack2','vault1','outside']:
   a=np.array(img(r,'before',name));b=np.array(img(r,'final',name));diff=np.any(a!=b,axis=2)
   y,x=np.where(diff)
   print(r,name,'different RGB px',int(diff.sum()),'bbox',(int(x.min()),int(y.min()),int(x.max()),int(y.max())) if len(x) else None,file=f)
   if name=='outside':assert not diff.any()
