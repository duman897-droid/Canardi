from pathlib import Path
import numpy as np
from PIL import Image
root=Path(__file__).resolve().parents[2]/'art'
guide=np.array(Image.open(root/'guide.png'))
pixels=0
for p in root.glob('landpilot*.png'):
 n=int(p.stem[9:]); ix=n%24;iy=n//24
 a=np.array(Image.open(root/f'land{n}.png').convert('RGB'))
 b=np.array(Image.open(p).convert('RGB'))
 assert a.shape==b.shape==(600,600,3),p
 yy,xx=np.mgrid[0:600,0:600]; X=ix*1200-12000+xx*2;Y=iy*1200-9600+yy*2
 biome=guide[(Y+9600)//16,(X+12000)//16,0]
 inside=((X>=285)&(X<=1690)&(Y>=465)&(Y<=1300)&(biome==0))|((X>=2050)&(X<=4950)&(Y>=400)&(Y<=1900)&(biome==1))
 changed=np.any(a!=b,axis=-1)
 assert not np.any(changed&~inside),p
 pixels+=changed.sum()
 print(p.name,int(changed.sum()),'inside-only')
for orig,new in [('house2','housePilot2'),('house0','housePilot0'),('crown2','crownPilot2'),('crown8','crownPilot8')]:
 a=Image.open(root/(orig+'.png')).convert('RGBA')
 b=Image.open(root/(new+'.png')).convert('RGBA')
 assert a.size==b.size
 assert a.getchannel('A').tobytes()==b.getchannel('A').tobytes(),new
 print(new,'alpha and dimensions exact')
print('ART_CONTRACT',pixels,'native changed terrain pixels; 0 outside scope')
