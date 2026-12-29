from PIL import Image
from pathlib import Path
import numpy as np,json,re,hashlib,os
ROOT=Path(__file__).resolve().parents[2]
WORK=ROOT.parent
BASE=Path(os.environ.get('BASELINE_GAME',str(WORK.parents[1]/'canardi_v22_b/integrated/game20')))
guide=np.asarray(Image.open(ROOT/'art/guide.png'))
def p_from(value):return tuple(map(float,re.findall(r'-?\d+(?:\.\d+)?',value)))
def inside(p):return 3160<=p[0]<4720 and 620<=p[1]<1540
def sha(path):return hashlib.sha256(path.read_bytes()).hexdigest()
a=BASE/'art';b=ROOT/'art'
changed=[];new=[]
for f in a.glob('*.png'):
 if sha(f)!=sha(b/f.name):changed.append(f.name)
for f in b.glob('*.png'):
 if not (a/f.name).exists():new.append(f.name)
assert sorted(changed)==['landpilot204.png','landpilot205.png','landpilot228.png','landpilot229.png'],changed
assert len(new)==25 and all(x.startswith('forest') for x in new)
for name in changed:
 old=np.asarray(Image.open(a/name));after=np.asarray(Image.open(b/name));n=int(name[9:-4]);tile_x=n%24*1200-12000;tile_y=n//24*1200-9600
 yi,xi=np.where(np.any(old!=after,axis=2));wx=tile_x+xi*2+1;wy=tile_y+yi*2+1
 g=guide[(wy+9600)//16,(wx+12000)//16]
 assert np.all((wx>=3160)&(wx<4720)&(wy>=620)&(wy<1540)&(g[:,0]==1)&(80-g[:,1].astype(int)>8))
 o=old[yi,xi].astype(int);assert np.all((o[:,1]>o[:,0]+14)&(o[:,1]>o[:,2]+7))
 print(name,'local native green pixels',len(xi))
for k in ['forestSedge','forestFern','forestFlower','forestRush','forestFungi']:
 frames=[np.asarray(Image.open(b/f'{k}{n}.png')) for n in range(5)]
 assert len({x.shape for x in frames})==1
 assert all(np.array_equal(frames[1][-3:],x[-3:]) for x in frames)
 if k!='forestFungi':assert not np.array_equal(frames[0],frames[2]) and not np.array_equal(frames[1],frames[4])
 print(k,'anchored last 3 rows',frames[0].shape)
for ratio in ['16','20']:
 old=json.loads((WORK/f'final/before{ratio}/sectors.json').read_text())
 after=json.loads((WORK/f'final/after{ratio}/sectors.json').read_text())
 count=0;dc=0;outside_changes=0;foreground=ground=0
 for cell in old:
  x=old[cell];y=after[cell]
  assert x['walls']==y['walls'] and x['drops']==y['drops'],cell
  count+=len(json.loads(x['walls']));dc+=len(json.loads(x['drops']))
  ox=json.loads(x['items']);oy=json.loads(y['items'])
  assert [q for q in ox if not inside(p_from(q['p']))]==[q for q in oy if not inside(p_from(q['p']))]
  assert [q for q in ox if q['k'].startswith('crown')]==[q for q in oy if q['k'].startswith('crown')]
  fx=json.loads(x['floor']);fy=json.loads(y['floor'])
  assert [q for q in fx if not inside(p_from(q[0]))]==[q for q in fy if not inside(p_from(q[0]))]
  foreground+=sum(q['k'].startswith('forest') for q in oy)
  ground+=sum(q[1].startswith('forest') for q in fy)
 print('SCOPE',ratio,len(old),'sectors',count,'walls',dc,'drops/den records exact',foreground,'Y-sorted art',ground,'floor records')
print('NONPILOT ART EXACT',len(list(a.glob('*.png')))-len(changed),'original PNGs')
print('guide, generationGuide, World.gd exact',sha(a/'guide.png')==sha(b/'guide.png'),sha(a/'generationGuide.png')==sha(b/'generationGuide.png'),sha(BASE/'World.gd')==sha(ROOT/'World.gd'))
