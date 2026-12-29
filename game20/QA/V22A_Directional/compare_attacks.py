from PIL import Image,ImageDraw,ImageFont
from pathlib import Path
q=Path('new_files/QA/V22_Directional')
font=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf',17)
small=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf',13)
def roi(path):
 im=Image.open(path).convert('RGB');w,h=im.size
 return im.crop((w//2-50,h//2-68,w//2+50,h//2+63)).resize((200,262),Image.Resampling.NEAREST)
def sheet(before,after,name):
 o=Image.new('RGB',(6*212+25,3*296+55),'#242c33');d=ImageDraw.Draw(o)
 d.text((14,9),'GERÇEK GODOT 4.8 KARELERİ  |  '+name+'  |  2× en yakın piksel detayı',font=font,fill='white')
 for col,title in enumerate(['Kuzey • önce','Kuzey • hazırlık','Kuzey • temas','Güney • önce','Güney • hazırlık','Güney • temas']):
  d.text((13+col*212,39),title,font=small,fill='#f1d492')
 for role,title in enumerate(['Savaşçı','Okçu','Büyücü']):
  for c,(heading,phase,source) in enumerate([('north','contact',before),('north','windup',after),('north','contact',after),('south','contact',before),('south','windup',after),('south','contact',after)]):
   x=13+c*212;y=66+role*296
   actual=source
   if role==2 and source==after:
    mage=after.replace('final','mage')
    if Path(mage,f'{role}_{heading}_{phase}.png').exists():actual=mage
   o.paste(roi(Path(actual)/f'{role}_{heading}_{phase}.png'),(x,y));d.text((x,y+265),title,font=small,fill='white')
 o.save(q/f'Canardi_V22_Directional_{name.replace(":","x")}.png')
def skills(after,name):
 o=Image.new('RGB',(4*212+25,3*295+55),'#242c33');d=ImageDraw.Draw(o)
 d.text((14,9),'GERÇEK GODOT 4.8 • dokunmatik beceri  '+name,font=font,fill='white')
 for c,title in enumerate(['Kuzey • hazırlık','Kuzey • uygulama','Güney • hazırlık','Güney • uygulama']):
  d.text((13+c*212,39),title,font=small,fill='#f1d492')
 for role,title in enumerate(['Savaşçı','Okçu','Büyücü']):
  for c,(heading,phase) in enumerate([('north','skill_aim'),('north','skill_delivery'),('south','skill_aim'),('south','skill_delivery')]):
   x=13+c*212;y=66+role*295
   actual=after
   if role==2:
    mage=after.replace('final','mage')
    if Path(mage,f'{role}_{heading}_{phase}.png').exists():actual=mage
   o.paste(roi(Path(actual)/f'{role}_{heading}_{phase}.png'),(x,y));d.text((x,y+265),title,font=small,fill='white')
 o.save(q/f'Canardi_V22_Directional_SKILL_{name.replace(":","x")}.png')
sheet('../../canardi_v212/audit_skills_actor/proof','proof16final','16:9')
skills('proof16final','16:9')
if Path('baseline20/2_south_contact.png').exists() and Path('proof20final/2_south_skill_delivery.png').exists():
 sheet('baseline20','proof20final','20:9');skills('proof20final','20:9')
