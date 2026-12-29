"""Discrete V25-R2 retouch on actual source RGB; not palette replacement.
Manually positioned high and low canopy planes plus timber ridge refinement.
Preserves the source dimensions/alpha and exact original canopy-mask predicate."""
from pathlib import Path
from PIL import Image, ImageDraw
import numpy as np, hashlib, json
from retouch_oak import HERE,SRC,LIGHT,BARK,masks
# Each silhouette is an authored stepped tuft with 1-2 pixel bevels.
# Raw source shape approx 2-4 delivered native pixels, dependent on world size.
TOP_SHAPES=[
 [(-1,.1),(-.9,-.45),(-.55,-.45),(-.5,-.9),(.05,-1),(.1,-.7),(.6,-.7),(1,-.22),(.7,.35),(.18,.45),(-.15,.2),(-.6,.5)],
 [(-1,.1),(-.8,-.5),(-.4,-.65),(-.3,-.95),(.1,-1),(.4,-.6),(.8,-.55),(1,.02),(.6,.25),(.3,.25),(.05,.5),(-.55,.4)],
 [(-1,0),(-.8,-.35),(-.4,-.45),(-.35,-1),(.1,-.85),(.36,-.6),(.72,-.55),(1,-.08),(.55,.25),(.2,.5),(-.3,.35),(-.7,.5)]
]
# Deliberate deep crease points between crown lobes, not an all-over stipple.
CREASES=[(113,37,12,5),(133,44,9,5),(94,69,11,6),(63,65,9,5),(28,107,9,5),
 (52,109,10,4),(87,106,11,7),(102,124,8,5),(139,130,12,5),(165,126,12,5),
 (188,130,10,4),(209,136,12,6),(183,160,10,5),(48,169,8,5),(99,174,8,5)]
# Dark sides of sculpted bark ridges; existing branch line drawn underneath.
BARK_GROOVES=[[(107,163),(110,179),(105,197)],[(126,181),(131,199),(135,213)],
 [(113,212),(107,222),(99,232)],[(135,215),(144,231),(157,239)],[(93,212),(82,217),(67,225)]]
def patch(x,y,shape,rx,ry,sz):
 m=Image.new('1',sz); d=ImageDraw.Draw(m)
 d.polygon([(round(x+dx*rx),round(y+dy*ry)) for dx,dy in shape],fill=1)
 return np.asarray(m,dtype=bool)
def build(name):
 source=Image.open(SRC/(name+'.png')).convert('RGBA'); a=np.asarray(source).copy()
 r,g,b,al=a.astype('int16').transpose(2,0,1); y,x=np.indices(al.shape)
 lum=.25*r+.58*g+.17*b
 leaf=(g>r+5)&(g>b*.73)&(al>=192)
 # Do not lighten shadow faces. Distinct authored tips sit on existing light
 # planes; edit strong connected pixel groups, no major silhouette infill.
 top=np.zeros_like(leaf)
 for i,(cx,cy,rx,ry) in enumerate(LIGHT):
  top|=patch(cx,cy,TOP_SHAPES[i%3],rx,ry,source.size)
 top&=leaf&(lum>=102)&(r>=.48*g)&(b<=.75*g)
 # Secondary tops deliberately do NOT replace the source's dominant value mass.
 rgb=a[:,:,:3].astype('int16')
 rgb[top,0]+=24;rgb[top,1]+=12;rgb[top,2]+=4
 # Existing deep plane stays deep; add thin creases only to dark leaf matter.
 crease=np.zeros_like(leaf)
 for i,(cx,cy,rx,ry) in enumerate(CREASES):
  crease|=patch(cx,cy,TOP_SHAPES[(i+1)%3],rx,ry,source.size)
 crease&=leaf&(lum<98)&(lum>=26)&~top
 rgb[crease,0]-=8;rgb[crease,1]-=15;rgb[crease,2]-=6
 timber=(r>g+14)&(r>b+15)&(al>=192)&(y>115)
 relief=np.zeros_like(leaf)
 for i,(cx,cy,rx,ry) in enumerate(BARK):
  relief|=patch(cx,cy,TOP_SHAPES[(i+2)%3],rx,ry,source.size)
 relief&=timber&(lum>=70)&(lum<=186)
 # Shift harsh per-branch red toward weathered timber, improve sunlit relief.
 rgb[relief,0]-=7;rgb[relief,1]+=26;rgb[relief,2]+=6
 groove=Image.new('1',source.size);d=ImageDraw.Draw(groove)
 for line in BARK_GROOVES:d.line(line,fill=1,width=3)
 groove=np.asarray(groove,dtype=bool)&timber&(lum<110)&~relief
 rgb[groove,0]-=10;rgb[groove,1]-=16;rgb[groove,2]-=4
 q=np.clip(rgb,0,255).astype('uint8')
 old=masks(a[:,:,:3],y);new=masks(q,y);q[old!=new]=a[old!=new,:3]
 out=a.copy();out[:,:,:3]=q
 assert np.array_equal(a[:,:,3],out[:,:,3]);assert np.array_equal(old,masks(out[:,:,:3],y))
 im=Image.fromarray(out,'RGBA');file=HERE/(name+'_v25r2.png');im.save(file)
 cover=out.copy();m=old&(y<=250*.83)&(al>0);cover[m,3]=np.floor(al[m]*.34+.5).astype('uint8')
 Image.fromarray(cover,'RGBA').save(HERE/(name+'_v25r2_cover.png'))
 h=154; w=round((source.width+24)/source.height*h/2)*2; canvas=Image.new('RGBA',(2*w,h),'#314035')
 for j,q in enumerate((source,im)):
  wind=Image.new('RGBA',(source.width+24,source.height));wind.paste(q,(12,0))
  canvas.alpha_composite(wind.resize((w//2,h//2),Image.Resampling.LANCZOS).resize((w,h),Image.Resampling.NEAREST),(j*w,0))
 canvas.convert('RGB').resize((canvas.width*3,canvas.height*3),Image.Resampling.NEAREST).save(HERE/(name+'_r2_h154_source_preview.png'))
 c=(np.any(a[:,:,:3]!=out[:,:,:3],axis=2)&(al>0)).sum()
 return dict(key=name,changed=int(c),visible=int((al>0).sum()),changed_pct=float(c/(al>0).sum()*100),dimensions=list(source.size),alpha_exact=True,cover_class_exact=True,sha256=hashlib.sha256(file.read_bytes()).hexdigest())
if __name__=='__main__':
 report=[build(k) for k in ('crown0','crownPilot0')]
 (HERE/'metrics_r2.json').write_text(json.dumps(report,indent=2));print(json.dumps(report,indent=2))
