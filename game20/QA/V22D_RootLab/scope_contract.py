from pathlib import Path
from PIL import Image
import numpy as np,hashlib,os
root=Path(__file__).resolve().parents[2];work=root.parent
base=Path(os.environ.get('BASELINE_GAME',str(work.parents[1]/'canardi_v22_c/integrated/game20')))
sha=lambda f:hashlib.sha256(f.read_bytes()).hexdigest()
changed=[f.name for f in (base/'art').glob('*.png') if sha(f)!=sha(root/'art'/f.name)]
new=set(f.name for f in (root/'art').glob('*.png'))-set(f.name for f in (base/'art').glob('*.png'))
assert sorted(changed)==['vaultHall1_0.png','vaultHall1_1.png','vaultHall1_2.png','vaultPillar1.png'] and not new
print('CHANGED',sorted(changed),'new',new,'other originals exact',len(list((base/'art').glob('*.png')))-4)
for i in range(3):
 name=f'vaultHall1_{i}.png';a=np.asarray(Image.open(base/'art'/name));b=np.asarray(Image.open(root/'art'/name));y,x=np.where(np.any(a!=b,axis=2))
 assert np.all((x<76)|(x>563));print(name,len(y),'border native pixels')
p='vaultPillar1.png';a=np.asarray(Image.open(base/'art'/p).convert('RGBA'));b=np.asarray(Image.open(root/'art'/p).convert('RGBA'));assert np.array_equal(a[:,:,3],b[:,:,3]);print('PILLAR_ALPHA exact',a.shape)
for n in ['Frontier.gd','WorldCombat.gd','SaveStore.gd','Land.gd']:
 assert sha(base/n)==sha(root/n);print('SOURCE EXACT',n)
count=0
for ratio in ['16x9','20x9']:
 suffix='16x9' if ratio=='16x9' else 'wide'
 for v in [0,2,3,4,5,6]:
  f=f'r{v}_s2_{suffix}.png';a=np.asarray(Image.open(work/'before'/ratio/f));b=np.asarray(Image.open(work/'after'/ratio/f));assert np.array_equal(a,b),f;count+=1
print('OTHER_VAULT_RGBA_IDENTICAL',count)
def behavior(log):
 return [s for s in log.read_text().splitlines() if s.startswith(('ROOM_REAL_COMBAT','VAULT_REWARD_ONCE','NORMAL_COMBAT'))]
before=behavior(work/'logs/before-traverse.log');after=behavior(work/'logs/after-traverse.log')
assert before==after and len(before)==29;print('TRAVERSE_ALL_29_LINES_IDENTICAL')
