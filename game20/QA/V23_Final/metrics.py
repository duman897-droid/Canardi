from pathlib import Path
from PIL import Image
import numpy as np, json, csv, sys
def stats(a):
 x=a.astype(np.float32)/255; mx=x.max(axis=2); mn=x.min(axis=2)
 hue_sat=np.divide(mx-mn,mx,out=np.zeros_like(mx),where=mx>0)
 n=a[:a.shape[0]//2*2,:a.shape[1]//2*2]
 a00=n[0::2,0::2]; a01=n[0::2,1::2]; a10=n[1::2,0::2]; a11=n[1::2,1::2]
 eq=(a00==a01).all(axis=2)&(a00==a10).all(axis=2)&(a00==a11).all(axis=2)
 return dict(colors=int(np.unique(a.reshape(-1,3),axis=0).shape[0]),horiz_pct=round(float((a[:,1:]!=a[:,:-1]).any(axis=2).mean()*100),3),native_horiz_pct=round(float((a00[:,1:]!=a00[:,:-1]).any(axis=2).mean()*100),3),grid2_pct=round(float(eq.mean()*100),3),luma=round(float((a*np.array([.2126,.7152,.0722])).sum(axis=2).mean()),3),hsv_mean=round(float(hue_sat.mean()),4),hsv_p95=round(float(np.quantile(hue_sat,.95)),4))
base=Path(sys.argv[1]);after=Path(sys.argv[2]);target=Path(sys.argv[3]);results=[]
for p in sorted(base.glob('*.png')):
 q=after/p.name
 if not q.exists():continue
 a=np.asarray(Image.open(p).convert('RGB'));b=np.asarray(Image.open(q).convert('RGB'))
 if a.shape!=b.shape:raise ValueError(p)
 for region,aa,bb in [('full',a,b),('center',a[214:434,420:730],b[214:434,420:730])]:
  delta=(aa!=bb).any(axis=2).mean()*100
  results.append(dict(scene=p.stem,roi=region,changed_pct=round(float(delta),4),before=stats(aa),after=stats(bb)))
target.write_text(json.dumps(results,ensure_ascii=False,indent=2))
with target.with_suffix('.csv').open('w',newline='') as f:
 wr=csv.writer(f);ks=list(results[0]['before'])
 wr.writerow(['scene','roi','changed_pct']+[f'{m}_{k}'for m in ['before','after'] for k in ks])
 for r in results:wr.writerow([r['scene'],r['roi'],r['changed_pct']]+[r[m][k]for m in ['before','after']for k in ks])
print('rows',len(results),'outside scopes',[(r['scene'],r['changed_pct']) for r in results if r['scene'].startswith('scope_') and r['roi']=='full'])
