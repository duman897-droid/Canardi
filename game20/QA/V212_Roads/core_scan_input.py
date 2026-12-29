from PIL import Image
import numpy as np,json,collections
from pathlib import Path
ROOT=Path(__file__).resolve().parents[2];Q=Path(__file__).parent
mask=np.array(Image.open(ROOT/'art/guide.png'))[:,:,1]>=80
im=np.pad(mask,1)
def thin(img,stage):
 x=img[1:-1,1:-1]
 p=[img[:-2,1:-1],img[:-2,2:],img[1:-1,2:],img[2:,2:],img[2:,1:-1],img[2:,:-2],img[1:-1,:-2],img[:-2,:-2]]
 nb=sum(q.astype(np.uint8) for q in p);tr=sum(((~p[i])&p[(i+1)%8]).astype(np.uint8) for i in range(8))
 a,b=(~(p[0]&p[2]&p[4]),~(p[2]&p[4]&p[6])) if stage==0 else (~(p[0]&p[2]&p[6]),~(p[0]&p[4]&p[6]))
 remove=x&(nb>=2)&(nb<=6)&(tr==1)&a&b
 n=int(remove.sum());x[remove]=False;return n
for i in range(80):
 if not thin(im,0)+thin(im,1):break
sk=im[1:-1,1:-1]
groups=collections.defaultdict(list)
for y,x in np.argwhere(mask):
 wx=x*16-12000+8;wy=y*16-9600+8
 groups[(int(wx//600),int(wy//600))].append([int(x),int(y),int(sk[y,x])])
(Q/'core_points.json').write_text(json.dumps([[x,y,xs] for (x,y),xs in sorted(groups.items())],separators=(',',':')))
print('ROAD CORE',mask.sum(), 'SKELETON',sk.sum(),'groups',len(groups))
