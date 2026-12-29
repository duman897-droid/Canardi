"""Re-evaluate frozen originally identified adjacent native pixel pairs, without V22-B package.
The sample locations were discovered by exact V22-B vs V22-D check across the 16-world lane mask.
This measures image differences, not direct Godot or mobile FPS."""
from pathlib import Path
from PIL import Image
import numpy as np,json
P=Path(__file__).parent; ART=P.parents[1]/'art'
pairs=json.loads((P/'forest_seam_pairs.json').read_text())
metrics={}
for tag in ('landpilot','landv23'):
 im={n:np.asarray(Image.open(ART/f'{tag}{n}.png'),dtype=np.int16) for n in {q[0] for q in pairs}}
 for dim in ('x','y'):
  values=[]
  for n,axis,r,c in pairs:
   if axis!=dim:continue
   a=im[n][r,c];b=im[n][r+int(dim=='y'),c+int(dim=='x')]
   values.append(int(np.abs(a-b).sum()))
  a=np.asarray(values)
  metrics[f'forest_{tag}_{dim}']={'pairs':len(a),'mean_abs_rgb_sum':float(a.mean()),'identical':int((a==0).sum()),'median':float(np.median(a)),'p95':float(np.percentile(a,95))}
 a=np.asarray(Image.open(ART/f'{tag}203.png'),dtype=np.int16)
 y=np.arange(600)*2;x=1692;col=(x-1200)//2
 rx=1780+98*np.sin((y-900)/339)+26*np.sin((y-900)/92)
 sel=(y>=500)&(y<=700)&(np.abs(x-rx)<65)&(np.abs(x-2-rx)<65)
 delta=a[:,col]-a[:,col-1]
 colors,n=np.unique(delta[sel],axis=0,return_counts=True)
 metrics[f'river_{tag}']={'pairs':int(sel.sum()),'nonzero':int((delta[sel]!=0).any(1).sum()),'mean_abs_rgb_sum':float(np.abs(delta[sel]).sum(1).mean()),'delta_counts':[[c.tolist(),int(k)] for c,k in zip(colors,n)]}
(P/'seam_metrics.json').write_text(json.dumps(metrics,indent=2))
print(json.dumps(metrics,indent=2))
