"""Offline normal-scale approximation of the V26 baked palette + V27 local hue.
Not an engine frame: Pillow LANCZOS differs subtly from Godot. Original source
art preserved; compare both with identical downsampling and alpha gate."""
from pathlib import Path
from PIL import Image,ImageDraw
import numpy as np,colorsys,re,json,functools
P=Path(__file__).resolve().parent
ROOT=P.parent.parent/'canardi_v26_pilot/integrated/game20'
A=ROOT/'art'
COLS=re.findall(r'"([0-9a-f]{6})"',(ROOT/'ArtPilot.gd').read_text().split('const INK')[0])
COLS=[tuple(bytes.fromhex(s)) for s in COLS]
def lab(rgb):
 s=np.asarray(rgb)/255.;s=np.where(s<=.04045,s/12.92,((s+.055)/1.055)**2.4)
 L=np.cbrt(np.array([[.4122214708,.5363325363,.0514459929],[.2119034982,.6806995451,.1073969566],[.0883024619,.2817188376,.6299787005]])@s)
 return np.array([[.2104542553,.7936177850,-.0040720468],[1.9779984951,-2.4285922050,.4505937099],[.0259040371,.7827717662,-.8086757660]])@L
LABS=np.array([lab(d) for d in COLS])
@functools.lru_cache(None)
def index(rgb,profile):
 c=tuple(min(255,(r&248)+4) for r in rgb);h,s,v=colorsys.rgb_to_hsv(*(r/255 for r in c))
 leaf=profile==2;wooden=profile==3;ink=[40];fol=list(range(15,20));roof=list(range(30,35));gold=list(range(35,40));water=list(range(20,25));slate=list(range(25,30));wood=list(range(0,5));earth=list(range(5,10));stone=list(range(10,15));all_=list(range(41))
 if v<.15 or s<.18:allowed=all_
 elif .16<=h<.49 or (leaf and .135<=h<.54):allowed=fol+ink
 elif h<.065 or h>=.91:allowed=(wood+earth+gold+ink) if wooden else roof+ink
 elif .49<=h<.78:allowed=water+slate+ink
 elif h>=.78:allowed=slate+roof+ink
 elif h>=.10:allowed=gold+earth+wood+ink
 else:allowed=(gold+wood+earth+ink) if wooden else roof+gold+wood+earth+ink
 D=LABS[allowed]-lab(c);d=np.sum(D*D*np.array([1.05,1.40,1.40]),axis=1);return allowed[np.argmin(d)]
def native(key,h):
 q=Image.open(A/(key+'.png')).convert('RGBA')
 if key=='crown1':
  s=Image.new('RGBA',(q.width+24,q.height));s.paste(q,(12,0));q=s
 W=round(h*q.width/q.height/2)*2;H=round(h/2)*2;size=(W//2,H//2)
 im=np.array(q.resize(size,Image.Resampling.LANCZOS));point=np.array(q.resize(size,Image.Resampling.NEAREST))
 im[im[:,:,3]<102,3]=0
 im[im[:,:,3]>=102,3]=255
 f=.33 if h>70 else .17
 selector=point[:,:,3]>150
 orig=im[:,:,:3].astype('float32');mix=orig*(1-f)+point[:,:,:3]*f
 im[selector,:3]=np.clip(np.floor(mix[selector]+.5),0,255).astype('uint8')
 return im
def baseline(src):
 h,w=src.shape[:2];result=src.copy();labels=np.full((h,w),255)
 for y in range(h):
  for x in range(w):
   r,g,b,a=src[y,x]
   if a==0:continue
   i=index((int(r),int(g),int(b)),3 if y/h>=.70 else 2)
   if max(r,g,b)<72 and (x==0 or x==w-1 or y==0 or y==h-1 or any(src[yy,xx,3]==0 for yy,xx in [(y-1,x),(y+1,x),(y,x-1),(y,x+1)])):i=40
   labels[y,x]=i
 resolved=labels.copy()
 if h>=5 and w>=5 and h>35:
  for y in range(1,h-1):
   for x in range(1,w-1):
    c=labels[y,x];neighbors=[labels[y-1,x],labels[y+1,x],labels[y,x-1],labels[y,x+1]]
    if c>=40 or any(j>=40 for j in neighbors):continue
    vals=sorted(set(neighbors),key=lambda i:neighbors.count(i),reverse=True);n=vals[0]
    if n==c or neighbors.count(n)<3:continue
    if n//5!=c//5 and neighbors.count(n)!=4:continue
    delta=LABS[n]-LABS[c]
    if abs(delta[0])>.15 or (delta*delta).sum()>.031:continue
    resolved[y,x]=n
 for i,col in enumerate(COLS):result[resolved==i,:3]=col
 return result
def restore(key,src,result):
 c=lambda s:[tuple(bytes.fromhex(q)) for q in s.split()]
 red=c("512929 853328 ad4429 d85d32 ed8550"); gold=c("604127 92572a c3782e e39d3c f0c365")
 az=c("244c68 246f9b 2b9fc7 60cce0 b8eee9");moss=c("263e2d 385b3e 4f7d4c 6ca35f a2cf73")
 H,W=src.shape[:2];rr=src[:,:,:3].astype('int16');r,g,b=rr.transpose(2,0,1);y,x=np.indices((H,W));fx=(x+.5)/W;fy=(y+.5)/H;v=src[:,:,3]>0
 changed=result.copy()
 if key=='crown1':
  m=((fy<.51)|((fy<.74)&(abs(fx-.5)>.16)))&(r>80)&(r>b+35)&(r>b*1.30)&(r-g>-14)&(np.maximum(r,g)-np.minimum(r,np.minimum(g,b))>62)&v
  goldmask=(g*100>=r*58)&(g>b+22)
  band=np.digitize(.28*r+.55*g+.17*b,[53,88,129,177])
  for z in range(5):
   changed[m&goldmask&(band==z),:3]=gold[z];changed[m&~goldmask&(band==z),:3]=red[z]
 else:
  m=(fx>.20)&(fx<.78)&(fy>.27)&(fy<.88)&(g>r+28)&(b>r+34)&(g>80)&(b>100)&v
  band=np.digitize(.45*g+.55*b,[111,150,198,234]);band[(band==4)&(r<100)]=3
  for z in range(5):changed[m&(band==z),:3]=az[z]
  m2=(g>=r*.89)&(g>b+49)&(g>84)&(np.maximum(r,g)-b>70)&v&~m
  band2=np.digitize(.22*r+.60*g+.18*b,[103,148,191])+1
  for z in range(1,5):changed[m2&(band2==z),:3]=moss[z]
 return changed
def one(k,h):
 src=native(k,h); b=baseline(src);c=restore(k,src,b);assert np.array_equal(b[:,:,3],c[:,:,3])
 W,H=src.shape[1]*2,src.shape[0]*2;out=Image.new('RGBA',(W*3,H),'#354438')
 for j,item in enumerate((src,b,c)):
  out.alpha_composite(Image.fromarray(item,'RGBA').resize((W,H),Image.Resampling.NEAREST),(j*W,0))
 out.convert('RGB').resize((out.width*2,out.height*2),Image.Resampling.NEAREST).save(P/(k+'_'+str(h)+'_proxy.png'))
 return dict(key=k,height=h,native_size=[W//2,H//2],alpha_exact=True,changed=int(np.count_nonzero(np.any(b[:,:,:3]!=c[:,:,:3],axis=2)&(src[:,:,3]>0))),visible=int(np.count_nonzero(src[:,:,3]>0)))
report=[one(k,h) for k,heights in [('crown1',[118,145,165,180]),('tree8',[16,24,32,38,42])] for h in heights]
(P/'proxy_metrics.json').write_text(json.dumps(report,indent=2));print(json.dumps(report,indent=2))
