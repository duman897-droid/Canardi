from PIL import Image,ImageDraw,ImageFont
from pathlib import Path
import numpy as np
font=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf',17)
bold=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf',20)
role_names=['Kılıç','Yay','Büyü']
def frame(r,rev,role,p,view='s',mode='Run',zoom=2):
 im=Image.open(f'proof/{rev}{r}/{mode}{role}_{view}{p}.png').convert('RGB')
 cx=im.width//2
 im=im.crop((cx-40,266,cx+40,354))
 return im.resize((80*zoom,88*zoom),Image.Resampling.NEAREST)
def save_sheet(r):
 cellw=160;cellh=176
 out=Image.new('RGB',(122+8*(cellw+3),70+6*(cellh+26)),(19,21,27));d=ImageDraw.Draw(out)
 d.text((10,8),f'ÇANARDI V21.1 • {r}:9 • Koşu / aynı oyun hareketi',font=bold,fill='white')
 d.text((10,36),'Godot gerçek yazılımsal motor kareleri, 2× detay; aynı konum ve eşit mesafe. Telefon değil.',font=font,fill=(190,199,205))
 for j,role in enumerate(range(3)):
  for a,rev in enumerate(['before','after']):
   row=j*2+a;y=70+row*(cellh+26)
   d.text((8,y+55),role_names[role],font=bold,fill=(235,226,206))
   d.text((8,y+83),'ÖNCE' if rev=='before' else 'SONRA',font=font,fill=(218,168,108) if rev=='before' else (111,218,157))
   for p in range(8):
    x=122+p*(cellw+3)
    im=frame(r,rev,role,p)
    d.text((x+4,y+2),f'{p+1}/8',font=font,fill='white')
    out.paste(im,(x,y+23))
 out.save(f'new_files/QA/V211_Gaits/Evidence/Canardi_V211_Run_8_Faz_{r}.png',optimize=True)
def save_gif(r):
 frames=[]
 for p in range(8):
  out=Image.new('RGB',(3*330+40,244),(19,21,27));d=ImageDraw.Draw(out)
  d.text((10,6),'Gerçek hareket kareleri — yavaşlatılmış',font=bold,fill='white')
  for role in range(3):
   x=10+330*role
   d.text((x,34),role_names[role]+'  önce / sonra',font=font,fill='white')
   for i,rev in enumerate(['before','after']):
    out.paste(frame(r,rev,role,p),(x+i*163,58))
  frames.append(out)
 frames[0].save(f'new_files/QA/V211_Gaits/Evidence/Canardi_V211_Kosu_Detay.gif',save_all=True,append_images=frames[1:],duration=125,loop=0,optimize=True,disposal=2)
def save_full(r):
 w=1152 if r==16 else 1440;h=648
 out=Image.new('RGB',(w,2*h+112),(19,21,27));d=ImageDraw.Draw(out)
 d.text((10,6),f'ÇANARDI • {r}:9 • Koşu gerçek kamera',font=bold,fill='white')
 for i,rev in enumerate(['before','after']):
  y=35+i*(h+38)
  d.text((10,y+2),'V21 önce' if i==0 else 'V21.1 sonra',font=font,fill='white')
  out.paste(Image.open(f'proof/{rev}{r}/Run0_s0.png').convert('RGB'),(0,y+25))
 out.save(f'new_files/QA/V211_Gaits/Evidence/Canardi_V211_Actual_{r}.png',optimize=True)
if __name__=='__main__':
 for r in [20,16]:
  if all(Path(f'proof/{rev}{r}/Run{role}_s7.png').exists() for rev in ['before','after'] for role in range(3)):
   save_sheet(r);save_full(r)
 save_gif(20)
