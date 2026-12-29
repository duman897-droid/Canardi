from pathlib import Path
from PIL import Image
import hashlib,json,numpy as np,sys
from scipy.ndimage import map_coordinates
ROOT=Path(__file__).resolve().parents[2];Q=Path(__file__).parent;ART=ROOT/'art';base=Path(sys.argv[1])/ 'art'
old=np.array(Image.open(base/'guide.png'));new=np.array(Image.open(ART/'guide.png'))
assert (ART/'generationGuide.png').read_bytes()==(base/'guide.png').read_bytes()
assert np.array_equal(old[:,:,[0,2]],new[:,:,[0,2]])
allowed=np.zeros(old.shape[:2],bool)
for p in json.load(open(Q/'routes.json')):
 x0,y0,x1,y1=p['roi'];allowed[y0:y1+1,x0:x1+1]=True
delta=old[:,:,1]!=new[:,:,1];assert not np.any(delta&~allowed)
print("GUIDE G local changes",delta.sum(),"R/B identical; outside plan exact, generation guide byte exact",hashlib.sha256((ART/'generationGuide.png').read_bytes()).hexdigest())
changed=set();unchanged=0;added=set();px=0
for f in ART.glob('*.png'):
 b=base/f.name
 if not b.exists():added.add(f.name);continue
 if b.read_bytes()==f.read_bytes():unchanged+=1;continue
 changed.add(f.name)
 if f.name.startswith('land'):
  n=int(f.stem[9:] if f.stem.startswith('landpilot') else f.stem[4:]);j,i=divmod(n,24)
  a=np.array(Image.open(b));c=np.array(Image.open(f))
  mask=(a!=c).any(axis=2);yy,xx=np.mgrid[j*600:(j+1)*600,i*600:(i+1)*600]
  aa=map_coordinates(old[:,:,1].astype(float),[(yy-4)/8,(xx-4)/8],order=1,mode='nearest')
  bb=map_coordinates(new[:,:,1].astype(float),[(yy-4)/8,(xx-4)/8],order=1,mode='nearest')
  assert not np.any(mask&(np.abs(aa-bb)<=1)),f
  px+=int(mask.sum());print(f.name,"local native pixels",mask.sum())
 if f.name=='atlas.png':
  a=np.array(Image.open(b));c=np.array(Image.open(f));mask=(a!=c).any(axis=2)
  oa=old[:,:,1].reshape(600,2,900,2).max(axis=(1,3))>=80;na=new[:,:,1].reshape(600,2,900,2).max(axis=(1,3))>=80
  assert not np.any(mask&(oa==na));print("atlas local pixels",mask.sum())
expected=set(json.load(open(Q/'changed_tiles.json')))|{'guide.png','atlas.png'}
assert changed==expected,(changed,expected)
assert added=={'generationGuide.png'},added
print("NONROAD PNG EXACT",unchanged,"changed",len(changed),"added",added,"land total pixels",px)
