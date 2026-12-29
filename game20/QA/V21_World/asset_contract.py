"""Compare exact V20-C zip against candidate source. Run with absolute baseline ZIP path."""
from pathlib import Path
from zipfile import ZipFile
from PIL import Image
import numpy as np,io,sys,hashlib
ART=Path(__file__).resolve().parents[2]/'art'
z=ZipFile(sys.argv[1]);files={n for n in z.namelist() if n.startswith('game20/art/') and n.endswith('.png')}
new=set();changed=set();same=0
expected={'crownPilot0.png','crownPilot4.png'}
expected_changed={'landpilot202.png','landpilot203.png','landpilot226.png'}
guide=np.array(Image.open(ART/'guide.png'))
for f in sorted(ART.glob('*.png')):
 n='game20/art/'+f.name
 if n not in files:
  new.add(f.name);print('NEW',f.name,hashlib.sha256(f.read_bytes()).hexdigest())
  original=ART/(f.name.replace('Pilot',''))
  a=np.asarray(Image.open(original).convert('RGBA'));b=np.asarray(Image.open(f).convert('RGBA'))
  assert a.shape==b.shape and np.array_equal(a[:,:,3],b[:,:,3])
  continue
 files.remove(n)
 if f.read_bytes()==z.read(n):same+=1;continue
 changed.add(f.name)
 old=np.array(Image.open(io.BytesIO(z.read(n))));current=np.array(Image.open(f))
 assert f.name in expected_changed,f
 idx=int(f.stem[9:]);iy,ix=divmod(idx,24)
 yy,xx=np.mgrid[:600,:600];X=ix*1200-12000+xx*2;Y=iy*1200-9600+yy*2
 g=guide[np.clip((Y+9600)//16,0,guide.shape[0]-1),np.clip((X+12000)//16,0,guide.shape[1]-1)]
 allowed=(X>=285)&(X<1690)&(Y>=465)&(Y<1300)&(g[:,:,0]==0)
 assert np.array_equal(old[~allowed],current[~allowed])
 print('CHANGED',f.name,'pixels',np.count_nonzero((old!=current).any(axis=2)),hashlib.sha256(f.read_bytes()).hexdigest())
assert not files and new==expected and changed==expected_changed,(files,new,changed)
print('PASS unchanged PNGs',same,'changed 3 scoped tiles, new 2 silhouette variants; none missing')
