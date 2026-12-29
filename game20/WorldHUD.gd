extends RefCounted

# Behavior moved from World; one explicit authoritative owner.
var world

func _init(owner):
 world=owner

func hero_health_bar():
 if not world.hero_health_visible or world.menu=="intro":return
 if world.art_v23_at(world.hero_health_anchor) and world.hp>=world.cap() and world.at_rest():return
 # Screen-facing indicator, snapped to the existing two-pixel world grid.
 var pos=(world.hero_health_anchor-Vector2(22,69 if world.c_character_pilot(world.hero_health_anchor) else 53)).snapped(Vector2(world.GRID,world.GRID))
 var ratio=clampf(float(world.hp)/maxi(1,world.cap()),0.0,1.0)
 var fill=clampi(roundi(20*ratio)*2,0,40)
 world.bar(pos,44,8,"101522")
 world.bar(pos+Vector2(2,2),40,4,"3a2630")
 if fill>0:
  var main="45bd86" if ratio>0.5 else ("e7b754" if ratio>0.25 else "df5055")
  var highlight="a2edac" if ratio>0.5 else ("ffdf8a" if ratio>0.25 else "ff9191")
  world.bar(pos+Vector2(2,2),fill,4,main)
  world.bar(pos+Vector2(2,2),fill,2,highlight)

func lifecycle_panel():
 world.veil()
 world.box(576,324,820,(466 if world.save_unavailable else 390) if world.menu=="pause" else (420 if world.save_unavailable else 300))
 if world.menu=="save_warning" and world.save_unavailable:
  if world.save_reset_confirm:
   world.ink("Yeni kayıtla başla?",576,168,3,780)
   world.ink("Okunamayan dosyalar arşivlenecek.",576,224,1,746)
   world.ink("Eski sürümler ve arşiv korunacak.",576,262,0,746)
   world.ink(world.save_reset_error if world.save_reset_error!="" else "Bu işlem yeni ilerlemeyi kaydedilebilir kılar.",576,307,2 if world.save_reset_error=="" else 3,746)
   world.box(402,413,306,64,1)
   world.ink("Arşivle ve başla",402,413,1,280)
   world.box(750,413,306,64,3)
   world.ink("İptal",750,413,0,280)
   return
  world.ink("Kayıt uyarısı",576,168,3,780)
  world.ink("Okunabilir kayıt veya yedek bulunamadı.",576,224,1,746)
  world.ink("Eski dosyalar korunuyor; kayıt kapalı.",576,262,0,746)
  world.box(576,337,460,64,2)
  world.ink("Yeni kayıtla başla",576,337,1,426)
 elif world.menu=="save_warning":
  world.ink("Kayıt uyarısı",576,216,3,780)
  world.ink("Bir kayıt güvenli biçimde okunamadı.",576,268,1,746)
  world.ink("Okunabilir son kayıt veya yedek yüklendi.",576,305,0,746)
  world.ink("Eski sürümlerin dosyaları korunuyor.",576,340,2,746)
 else:
  world.ink("Duraklatıldı",576,216,1,780)
  world.ink("Oyun durdu.",576,268,0,746)
  if world.save_unavailable:world.ink("Kayıt kapalı. Eski kayıtlar korunuyor.",576,305,3,746)
  elif world.pause_error!="":world.ink(world.pause_error,576,305,3,746)
  else:world.ink("Çıkışta ilerlemen kaydedilir.",576,305,2,746)
 world.box(402,413,306,64,1)
 world.ink("Kayıtsız devam" if world.menu=="save_warning" and world.save_unavailable else "Devam et",402,413,1,280)
 world.box(750,413,306,64,3)
 world.ink("Oyundan çık",750,413,0,280)
 if world.menu=="pause":
  world.box(576,476,330,48)
  world.ink("Ayarlar",576,476,1,300)
  if world.save_unavailable:
   world.box(576,532,460,48,2)
   world.ink("Yeni kayıtla başla",576,532,1,426)

func controls_panel():
 world.veil()
 world.box(576,324,860,480)
 world.ink("Dokunmatik kontroller",576,120,1,700)
 world.ink("Düğme boyutu",350,203,0,250)
 var size=int(world.control_preference("control_size",0))
 world.box(765,203,320,64,1)
 world.ink("Otomatik" if size==0 else "%d%%"%size,765,203,1,290)
 world.ink("Kontrol saydamlığı",350,282,0,280)
 var opacity=int(world.control_preference("control_opacity",0))
 world.box(765,282,320,64,1)
 world.ink("Otomatik" if opacity==0 else "%d%%"%opacity,765,282,1,290)
 world.ink("Solak düzeni",350,361,0,280)
 world.box(765,361,320,64,1 if world.left_handed() else 3)
 world.ink("Açık" if world.left_handed() else "Kapalı",765,361,1,280)
 world.ink("Performans göstergesi",350,425,0,280)
 var metrics=bool(world.control_preference("performance_overlay",false))
 world.box(765,425,320,54,1 if metrics else 3)
 world.ink("Açık" if metrics else "Kapalı",765,425,1,280)
 world.ink(world.settings_note if world.settings_note!="" else "Otomatik: pilotta kompakt; ayarlar cihazda saklanır.",576,475,2,790)
 world.box(576,516,340,60,3)
 world.ink("Geri",576,516,1,300)

func settings_panel():
 world.veil()
 world.box(576,324,956,590)
 world.ink("Ayarlar",576,68,1,260)
 world.ink("Ses  •  Görsellik  •  Oyun",576,94,0,650)
 world.box(910,94,210,46,3)
 world.ink("Kontroller",910,94,1,190)
 for i in world.AUDIO_ROWS.size():
  var y=140+51*i
  var value=int(world.game_audio.prefs[world.AUDIO_ROWS[i]])
  world.ink(world.AUDIO_LABELS[i],330,y,0,280)
  world.box(535,y,69,44,3)
  world.ink("-",535,y,1,60)
  world.bar(world.origin+Vector2(590,y-9),202,18,"12263a")
  if value>0:world.bar(world.origin+Vector2(592,y-7),roundi(198*value/100.0),14,"51c5b0")
  world.box(882,y,69,44,1)
  world.ink("+",882,y,1,60)
  world.ink(str(value)+"%",817,y,1,80)
 world.ink("Titreşim",330,344,0,280)
 world.box(720,344,272,44,1 if world.game_audio.prefs.vibration else 3)
 world.ink("Açık" if world.game_audio.prefs.vibration else "Kapalı",720,344,1,249)
 world.ink("Ek görsel efektler",330,395,0,300)
 world.box(720,395,272,44,3 if world.reduced_fx else 1)
 world.ink("Azaltılmış" if world.reduced_fx else "Tam",720,395,1,248)
 world.ink("Zorluk",330,447,0,280)
 var difficulty=clampi(int(world.s.get("difficulty",0)),0,2)
 world.box(720,447,272,44,1 if world.at_rest() else 3)
 world.ink(["Keşif","Macera","Zorlu"][difficulty],720,447,1,248)
 var label=["Ölüm: altın kaybı yok","Ölüm: %5 altın (en çok 30)","Ölüm: %10 altın (en çok 60) • Alınan hasar +%15"][difficulty]
 if not world.at_rest():label="Zorluk yalnız savaş dışında değişir."
 world.ink(label,576,480,0,780)
 world.box(382,545,344,63,3)
 world.ink("Geri",382,545,1,320)
 world.box(765,545,378,63,1)
 world.ink("Manuel yedek oluştur",765,545,1,354)
 world.ink(world.settings_note if world.settings_note!="" else "Ayarlar bu cihazda saklanır.",576,591,0,860)

func radar():
 if not world.map_image:world.map_image=world.tex("atlas").get_image()
 if world.radar_base.distance_to(world.player)>28:
  world.radar_base=world.player
  var patch=Image.create_empty(64,42,false,world.map_image.get_format())
  patch.fill(Color("182538"))
  patch.blit_rect(world.map_image,Rect2i(Vector2i((world.player+Vector2(12000,9600))/32)-Vector2i(32,21),Vector2i(64,42)),Vector2i.ZERO)
  if not world.mini:world.mini=ImageTexture.create_from_image(patch)
  else:
   world.mini.update(patch)
   world.cpu.erase(str(world.mini.get_instance_id())+"_160_105false")
 world.box(1050,83,184,152)
 world.put(world.mini,world.origin+world.RADAR+Vector2(0,39),105,false,160)
 var center=world.origin+world.RADAR-Vector2(0,13)
 for a in world.wild+world.foes+world.town+world.travellers+[{"p":world.player,"k":"self"}]:
  var delta=(a.p-world.radar_base)/12.8
  if abs(delta.x)>76 or abs(delta.y)>46:continue
  var pos=center+delta
  world.bar(pos-Vector2(4,4),9,9,"141625")
  world.bar(pos-Vector2(3,3),7,7,"ff5553" if a.k=="enemy" else ("56fffb" if a.k=="self" else "ffe475"))
 world.ink(world.region_name(),1050,136,1,161)

func hud():
 if world.menu=="controls":
  world.controls_panel()
  return
 if world.menu=="settings":
  world.settings_panel()
  return
 if world.menu in ["pause","save_warning"]:
  world.lifecycle_panel()
  return
 if world.menu=="specialization":
  world.veil()
  draw_specialization()
  return
 if world.menu=="oath":
  world.veil()
  world.draw_oath()
  return
 if world.menu=="ledger":
  world.veil()
  world.ledger_draw()
  return
 if world.menu in ["forge","vendor"]:
  world.veil()
  world.economy_draw()
  return
 if world.menu in ["bag","book","journal","class","map"]:world.veil()
 if world.menu=="root_debt":
  world._root_debt.render()
  return
 if world.menu in ["mina","smith","ada","riza","camp","loot"]:
  world.conversation()
  return
 if world.menu=="intro":
  world.intro_hud()
  return
 if world.menu=="journal":
  world.journal_draw()
  return
 if world.menu=="bag":
  world.pack_draw()
  return
 if world.menu=="book":
  world.book_draw()
  return
 if world.menu=="class":
  world.class_panel()
  return
 if world.menu=="map":
  world.atlas()
  return
 world.set_ui_anchor("left")
 world.status_panel()
 world.set_ui_anchor()
 if world.save_unavailable:world.ink("Kayıt kapalı",576,92,3,220)
 if world.vault>=0:
  world.box(605,42,360,52,3)
  var caption="Muhafız düştü • Çıkış ↑" if world.room_wave==3 else ("Geçit açıldı • Yürü ↑" if world.room_wave>world.room_stage else "%d / 3  •  %s  •  %d"%[world.room_stage+1,world.ROOM_NAMES[world.room_stage],world.wild.size()])
  # Keep input targets and header geometry exact. This temporary cue remains
  # legible even when a distant thorn lane runs under the touch controls.
  if world.art_manual_v27 and world.vault==1 and world.room_stage==2:
   for e in world.wild:
    if world.root_keeper(e) and e.warn>0.0:
     caption="3 / 3 • Diken yayı: yana kaç" if e.fire else "3 / 3 • Kök çemberi: uzaklaş"
     break
  world.ink(caption,605,42,1,345)
 else:
  world.set_ui_anchor("right")
  world.radar()
  world.raid_hud()
  world.clock_draw()
 world.set_ui_anchor("right")
 world.book_icon()
 world.set_ui_anchor()
 if world.s.q==3 and world.foes and world.foes[0].p.distance_to(world.player)<600:
  world.box(607,37,368,59)
  world.ink(("Koru Nöbeti Muhafızı" if world.has_method("repeat_hunt") and world.repeat_hunt() else "Diken Taçlı Alageyik")+"   "+("II" if world.foes[0].hp<world.foes[0].max*0.5 else "I"),607,26,0,340)
  world.bar(world.origin+Vector2(442,45),330,9,"241521")
  world.bar(world.origin+Vector2(442,45),int(330*world.foes[0].hp/world.foes[0].max),9,"d5354f")
 # One notice at a time: story/loot/combat feedback owns the rail before hints.
 # The status/quest tracker and NPC markers keep their own stable positions.
 if world.note_left<=0 and world.rank_notice_left<=0 and not world.save_unavailable:
  if world.life>0:
   notice(world.msg,1)
  elif world.vault<0 and world.s.tips and (world.s.q<5 or world.s.get("onboarding",4)<4) and world.gear_flash<=0 and world.aim_id<0 and world.combat_time<=0:
   story_guide()
 world.set_ui_anchor(world.joy_anchor())
 var joystick=world.joy_design()
 var scale=world.control_scale()
 world.control_alpha=world.control_fade()
 world.put("joy",world.origin+joystick+Vector2(0,95*scale),roundi(190*scale))
 world.put("thumb",world.origin+joystick+world.stick_pos*53*scale+Vector2(0,37*scale),roundi(74*scale))
 world.control_alpha=1.0
 var next=world.near()
 var warning_plates=world.v26_warning_plates()
 for i in world.BUTTONS.size():
  world.set_ui_anchor(world.button_anchor(i))
  var p=world.button_design(i)
  var size=world.button_size(i)
  var hot=(i==0 and (world.held>=0 or world.swing>0)) or (i==6 and world.sprint) or (i==4 and next!=null)
  var base=world.origin+p+Vector2(0,size/2)
  var icon_alpha=1.0 if i==5 or hot else world.control_fade()
  world.control_alpha=0.34 if warning_plates and i!=5 and not hot else icon_alpha
  world.put("ready" if hot else "skill",base,size)
  world.control_alpha=icon_alpha
  var icon=roundi(size*(0.48 if i==6 else 0.58))
  var rune=[0,2,7].find(i)
  world.put("skillpix"+str(world.family(rune)*3+rune) if rune>=0 else {1:"hud_dash",3:"hud_heal",4:"hud_interact",5:"hud_pack",6:"hud_run"}[i],world.origin+p+Vector2(0,icon/2-(6 if i==6 else 0)),icon)
  world.control_alpha=1.0
  if rune>0 and not world.skill_ready(rune):
   world.put("node_dim",base,size)
   world.put("node_lock",base+Vector2(size*0.26,-size*0.22),20)
   if not world.art_v23_at(world.player):world.ink("Kilitli",p.x,p.y,0)
  var cd=[0,world.evade,world.vortex,0,0,0,0,world.ultimate][i]
  if cd>0 and (rune<=0 or world.skill_ready(rune)):
   var full=world.evade_time() if i==1 else (world.ult_time() if i==7 else world.special_time())
   world.timer_ring(p,size,cd/full)
   world.ink("%.1f"%cd if cd<2 else str(ceili(cd)),p.x,p.y,0)
  if i==3:
   world.box(p.x+22,p.y+25,42,30,3)
   world.ink(str(world.s.pot),p.x+22,p.y+25,1,34)
  if i==5:
   if world.control_pilot():world.ink("Heybe",p.x-7,p.y+33,1,72)
   else:world.ink("Heybe",p.x,p.y+31,1)
  if i==6:world.text("Yürü" if world.sprint else "Koş",p.x,p.y+19)
  if i==4:world.text({"mentor":"Usta","inn":"Han","enter":"Gir","advance":"İlerle","leave":"Çık","look":"Gözet","rite":"Yak","herb":"Topla","fish":"Balık tut","rock":"Kaz","npc":"Konuş","person":"Konuş","camp":"Kamp","chest":"Aç","trade":"Kervan","mill":"Öğüt","wheat":"Biç"}.get(next.k,"Eylem") if next else "Eylem",p.x,p.y+29)
 world.set_ui_anchor()
 world.aim_hud()
 world.set_ui_anchor()
 if world.vault<0 and world.aim_id<0:world.ambient_talk()
 world.performance_overlay()

func conversation():
 var title=""
 var line1=""
 var line2=""
 var yes="Devam"
 var no="Kapat"
 if world.menu=="ada":
  title="Ada   •   Ulak"
  line1="Rıza’ya bir mektup götürür müsün?"
  line2="Güney yolunda gezer. 15 altın ve 25 TP."
  yes="Mektubu al"
  if world.s.letter or world.rest_day==world.s.delivered:
   line1="Mektup çantanda." if world.s.letter else "Bugünkü mektubu ulaştırdın."
   line2="Rıza güney yolunda." if world.s.letter else "Yeni mektup yarın gelecek."
   yes="Tamam"
 elif world.menu=="riza":
  title="Rıza   •   Gezgin tüccar"
  line1="Ada’dan haber mi var?" if world.s.letter else "Yola çıkmadan önce iksir alır mısın?"
  line2="Teslim ücreti 15 altın ve 25 TP." if world.s.letter else "Cebinde "+str(world.s.coin)+" altın var."
  yes="Teslim et" if world.s.letter else "İksir / 6 altın"
 elif world.menu=="camp":
  title="Yolcu kampı"
  line1="Dinlenirken 2 ot ile bir iksir hazırlarsın."
  line2="3 cevher karşılığında 18 altın alabilirsin."
  yes="Dinlen"
  no="Cevher sat"
 elif world.menu=="mina":
  title="Mina   •   Şifacı"
  line1="Efe ile Lale köprüyü geçti. Dört yaratığı durdur."
  line2=["Köprüde yakın dövüşe hazır ol.","Yayını ger, kurtları uzaktan vur.","Kurtları ayazla uzakta tut."][world.role] if world.specialized() else "Önce yolunu seç."
  yes="Görevi al"
  no="İksir üret  /  2 ot"
  if world.s.q==4:
   if world.repeat_hunt():
    line1="Koru muhafızı düştü; köprü yolu açıldı."
    line2="Çanı çal, güvenli geçişi köye duyur."
    yes="Nöbeti bildir"
   else:
    line1="Geyiğin boynuzundaki tunç parça, çanın diliymiş."
    line2="Çocukları eve çağırma vakti."
    yes="Çanı çal"
  elif world.s.q==5:
   line1="Köprü yolu şimdilik güvenli." if world.repeat_hunt() else "Efe ile Lale artık güvende."
   line2="Koru yine tehlikeli. Yeni bir köy nöbeti al."
   yes="Yeni nöbet"
  elif world.s.q>0:
   line1="Dört yaratık köprü yoluna yaklaşıyor." if world.repeat_hunt() and world.s.q==1 else world.goal()
   line2="İki şifa otundan bir iksir hazırlayabilirim."
   yes="Devam"
 elif world.menu=="smith":
  title="Boran   •   Demirci"
  line1="Kurtların sırtındaki göktaşları silahına güç verir."
  line2="İksir almak ister misin?"
  yes="İksir  /  8 altın"
  if world.s.q==2:
   line1="İki göktaşıyla nöbet silahını hazırlayayım." if world.repeat_hunt() else "Göktaşından bir öz işleyeceğim; nihai sanat bununla açılır."
   line2="Pınar +4 can/vuruş. Kor +10 hasar."
   yes="Pınar"
   no="Kor"
 elif world.menu=="loot":
  title=("Yol temizlendi" if world.s.q==2 else "Muhafız düştü") if world.repeat_hunt() else ("Koru temizlendi" if world.s.q==2 else "Tunç dil bulundu")
  line1="İki göktaşını Boran'a götür." if world.s.q==2 else "Mina seni bekliyor."
  if world.repeat_hunt():
   line2="Boran bu nöbet için silahını hazırlasın." if world.s.q==2 else "Köprü güvenli; köye nöbeti bildir."
  else:line2="Geyiğin izleri çocukların izlerine karışmış." if world.s.q==2 else "Tunç dile dokundun. Efe seslendi: Aras!"
  yes="Köye dön"
 else:
  title="Heybe   •   Sefer "+str(world.s.round)+"   •   "+str(world.s.marks.size())+"/6 mühür"
  line1="%d altın    %d taş    %d ot    %d iksir"%[world.s.coin,world.s.ore,world.s.leaf,world.s.pot]
  line2=["Yalın","Pınar","Kor"][world.s.blade]+"  •  Ot %d   Maden %d   Balık %d"%world.s.skill
 world.speech(title,line1,line2,yes,no)
 if world._root_debt.button(world.menu):
  world.box(576,386,360,52,2)
  world.ink("Köklerin Borcu",576,386,0,330)
 if world.shop_available(world.menu):
  world.box(576,450,360,52,2)
  world.ink("Demirci atölyesi" if world.menu=="smith" else "Ekipman tezgâhı",576,450,0,330)

func atlas():
 world.box(576,323,846,637)
 world.put("atlas",world.origin+Vector2(576,587),534,false,800)
 world.put("borders",world.origin+Vector2(576,587))
 world.box(273,30,182,44,1)
 world.ink("Kervanlar" if world.explorer_map else "Keşif yerleri",273,30,0)
 if world.explorer_map:
  world.atlas_discovery()
  return
 var cit=world.to_map(world.RING[6])
 world.put("fort8",world.origin+cit,40)
 world.text("Şafak Hisarı",cit.x-15,cit.y+13)
 world.ink("Yedi diyar    •    %d / 21 kamp"%world.s.cleared.size(),612,29,1)
 world.text("×",968,30)
 for a in world.bridges:
  var q=world.origin+world.to_map(a)
  world.bar(q-Vector2(5,2),10,4,"ffda8a")
 for a in world.sites:
  if a.station==-1:
   var pos=world.origin+world.to_map(a.p)
   world.bar(pos-Vector2(3,3),7,7,"4c2725")
   world.bar(pos-Vector2(2,2),5,5,"f5ce76")
 for p in world.hydro:world.put("wave",world.origin+world.to_map(p)+Vector2(0,6),12,false,18)
 for i in world.PLACES.size():
  var q=world.to_map(world.PLACES[i])
  world.put("fort"+str(world.ICONS[i]),world.origin+q,37)
  # The Ayaz raid lies directly below the Buz Tacı icon; leave its level visible.
  world.text(world.NAMES[i],q.x+(46 if world.NAMES[i]=="Buz Tacı" else 0),q.y+12)
  if i in world.s.marks:world.put("i8",world.origin+q+Vector2(21,-5),22)
 world.raid_map()
 var home_pos=world.to_map(Vector2(1100,900))
 world.put("house2",world.origin+home_pos,31)
 world.text("Çanardı",home_pos.x,home_pos.y+12)
 if world.map_mark!=Vector2.ZERO:world.put("target",world.origin+world.to_map(world.map_mark)+Vector2(0,11),22)
 var me=world.origin+world.to_map(world.player)
 world.put("blue",me+Vector2(0,21+world.menu_bob(2)),42+world.menu_bob(4))
 world.bar(me-Vector2(5,5),11,11,"102039")
 world.bar(me-Vector2(3,3),7,7,"2ffff4")
 world.text("Kırmızı • Düşman kampı ve seviyesi     Sarı • Dinlenme     Alt • Sil",576,613)

func portrait(i):
 return ["w0","hero0","hero8"][i]

func class_panel():
 world.draw_paths()

func book_draw():
 world.box(576,324,1084,598)
 world.put(world.dressed(world.portrait(world.role)),world.origin+Vector2(103,115),76)
 world.text("Aras   •   Ustalık",263,76)
 world.box(516,76,186,52,2)
 world.ink("Yollar  ›",516,76)
 world.text("Sv. "+str(world.level())+"     •     "+str(world.s.xp)+" TP",780,76)
 world.put("skill",world.origin+Vector2(1050,109),65)
 world.text("×",1050,77)
 for row in 3:
  var y=187+141*row
  var k=world.family(row)*3+row
  var locked=row>(world.level()-1) or not world.skill_ready(row)
  var col=["ffad58","5aeab1","81d6ff"][world.role]
  world.bar(world.origin+Vector2(74,y-68),1000,2,"71513b")
  world.put("skill",world.origin+Vector2(196,y+22),84)
  world.put("skillpix"+str(k),world.origin+Vector2(196,y+12),63)
  world.text(world.NAMES5[k],196,y+42)
  for j in 2:
   var x=506+354*j
   var on=world.learned(row)==j+1
   world.box(x,y,328,104,1 if on else (3 if locked else 0))
   world.ink(world.OPTIONS[k][j*2],x,y-27,2 if on else (3 if locked else 1))
   world.text(world.OPTIONS[k][j*2+1],x,y)
   world.text(("Beceriyi öğren" if not world.skill_ready(row) else "Kilitli • Sv. "+str(row+1)) if locked else ("✦ Etkin" if on else "Seç"),x,y+28)
 world.text(world.note if world.note!="" else "Her satırdan bir seçim yap. Savaş dışında ücretsiz değiştir.",576,577)

func book_icon():
 var available=false
 for row in 3:
  if row<=(world.level()-1) and world.skill_ready(row) and world.learned(row)==0:available=true
 world.put("ready" if available else "skill",world.origin+world.BOOK+Vector2(0,39),78)
 world.put("hud_book",world.origin+world.BOOK+Vector2(0,12),42)
 world.ink("Ustalık",839,89,1)
 if available:world.text("+",866,36)
 # The center HUD strip below encounter bars keeps world NPC nameplates visible.
 if world.note_left>0:
  world.box(607,87,340,34)
  world.ink("Seviye arttı • Yeni yol puanı",607,87,2,310)
 elif world.rank_notice_left>0:
  world.box(607,87,340,34)
  world.ink(world.rank_notice,607,87,2,310)

func aim_hud():
 if world.aim_id<0 or world.menu!="":return
 var skill=world.NAMES5[world.family(2 if world.aim_button==7 else 1)*3+(2 if world.aim_button==7 else 1)]
 world.box(563,572,402,88)
 world.text("Bırak • İptal et" if world.aim_cancel else skill+"   +%"+str(int(world.charge*30)),563,550)
 world.bar(world.origin+Vector2(393,566),340,8,"483545")
 world.bar(world.origin+Vector2(393,566),int(world.charge*340),8,"ffd463" if world.charge>=1 else "62e6db")
 world.text("Geri sürükle • Nişana dön" if world.aim_cancel else ("Bırak • Ateşle" if world.charge>=1 else "Sürükle • Nişan al"),563,593)
 world.set_ui_anchor(world.combat_anchor())
 var cancel=world.mirrored_control(world.CANCEL_SPOT)
 world.put("ready" if world.aim_cancel else "skill",world.origin+cancel+Vector2(0,50),100)
 world.text("×",cancel.x,cancel.y-10)
 world.text("İptal",cancel.x,cancel.y+13)
 if world.aim_id!=world.MOUSE_AIM:
  var center=world.origin+world.button_design(world.aim_button)
  world.put("joy",center+Vector2(0,64),128)
  world.put("thumb",center+world.aim_drag.limit_length(112)*0.55+Vector2(0,18),36)

func economy_draw():
 world.box(576,324,1012,560)
 world.ink("BORAN / DEMİRCİ" if world.menu=="forge" else "RIZA / EKİPMAN",576,70,1,640)
 world.ink("%s altın"%world.s.coin,920,112,2,218)
 world.ink("Dövme en çok +3 • Kilitli ve yemin eşyaları korunur" if world.menu=="forge" else "Seviyene ve sınıfına uygun ekipman",445,112,0,685)
 world.box(1050,69,56,52,3)
 world.ink("×",1050,69)
 for j in 3:
  var x=242+j*334
  world.box(x,180,310,88,1 if world.economy_slot==j else 3)
  var a=world.vendor_item(j) if world.menu=="vendor" else world.s.equipped[j]
  if a!=null:
   world.loot_icon(a,world.origin+Vector2(x-102,180),58)
   world.ink(world.gear_name(a),x+30,162,1,196)
   world.ink("+%d %s"%[a.power,world.BONUS[j]],x+30,188,0,196)
   world.ink((("Kilitli  •  " if a.get("locked",false) else "")+"Dövme +%d"%world.forge_rank(a)) if world.menu=="forge" else "%d altın"%world.vendor_price(a),x+30,206,2,196)
  else:
   world.ink(world.SLOT[j],x,168,1,284)
   world.ink("Boş yuva",x,198,3,284)
 var a=world.vendor_item(world.economy_slot) if world.menu=="vendor" else world.s.equipped[world.economy_slot]
 if world.menu=="vendor":
  world.ink(world.item_name(a)+"  •  Eşya sv."+str(a.lv),576,255,1,888)
  world.ink("Heybene eklenir, mevcut ekipmanın korunur.",576,299,0,888)
  world.box(576,378,510,72,1 if world.economy_blocked(a,"buy")=="" else 3)
  world.ink("Satın al  /  %d altın"%world.vendor_price(a),576,378,0,476)
 elif a!=null:
  var limits=world.reroll_limits(a)
  world.ink(world.item_name(a)+"  •  Eşya sv."+str(a.lv)+"  •  +%d %s"%[a.power,world.BONUS[a.slot]],576,255,1,888)
  world.ink("Yenilemede yeni değer %d–%d; artabilir veya azalabilir."%[limits.x,limits.y],576,292,0,888)
  if world.trait_text(a)!="":world.ink(world.trait_text(a)+"  •  Korunur",576,323,1,888)
  world.box(339,378,448,72,1 if world.economy_blocked(a,"upgrade")=="" else 3)
  world.ink("Döv: +%d %s / %d altın"%[world.forge_gain(a.slot),world.BONUS[a.slot],world.forge_price(a)],339,378,0,418)
  world.box(813,378,448,72,1 if world.economy_blocked(a,"reroll")=="" else 3)
  world.ink("Özellik yenile / %d altın"%world.reroll_price(a),813,378,0,418)
 else:world.ink("Bir eşya kuşanmadan dövme veya yenileme yapamazsın.",576,299,0,888)
 world.ink(world.economy_note,576,460,2,886)
 world.box(576,532,390,64,1 if world.economy_pending!="" else 3)
 world.ink("İşlemi onayla" if world.economy_pending!="" else "Bir işlem seç",576,532,0,356)

func loot_icon(item, p, size):
 world.bar(p-Vector2.ONE*(size/2.0),size,size,world.INK[item.grade])
 world.bar(p-Vector2.ONE*(size/2.0-3),size-6,size-6,"172436")
 world.put(world.gear_key(item),p+Vector2(0,size*0.37),int(size*0.74))

func pack_rarity_edge(item, p, w, h):
 if item==null:return
 world.bar(world.origin+p-Vector2(w/2-4,h/2-4),w-8,3,world.INK[item.grade])

func trait_badge(a,p):
 var trait_kind=int(a.get("talisman_trait",0)) if a!=null else 0
 if trait_kind==0:return
 world.bar(world.origin+p-Vector2(10,11),20,22,"142438")
 world.bar(world.origin+p-Vector2(9,10),18,20,"3e766d" if trait_kind==1 else "746290")
 world.ink("Y" if trait_kind==1 else "N",p.x,p.y,0,18)

func pack_small_lock(p):
 world.bar(world.origin+p+Vector2(-5,-8),10,10,"e6bd72")
 world.bar(world.origin+p+Vector2(-2,-5),4,7,"152237")
 world.bar(world.origin+p+Vector2(-8,-1),16,11,"e6bd72")
 world.bar(world.origin+p+Vector2(-1,2),3,5,"152237")

func pack_equip_row(slot, y):
 var item=world.s.equipped[slot]
 world.box(316,y,208,83,3)
 world.pack_rarity_edge(item,Vector2(316,y),208,83)
 var p=world.origin+Vector2(250,y)
 if item==null:
  world.put("war"+str(6+slot),p+Vector2(0,25),47)
 else:
  world.loot_icon(item,p-Vector2(0,7),49)
  world.ink(world.GRADE[item.grade],250,y+26,0,65)
  if item.get("locked",false):world.pack_small_lock(Vector2(267,y-21))
  trait_badge(item,Vector2(232,y-21))
 world.ink(world.SLOT[slot] if item==null else world.gear_name(item),346,y-21,1,122)
 world.ink("Boş" if item==null else "Eşya sv."+str(item.lv)+(" +%d"%item.forge if item.get("forge",0)>0 else ""),346,y,3 if item==null else 0,118)
 world.ink("+"+str(world.bonus(slot))+" "+world.BONUS[slot],346,y+21,2,118)

func pack_draw():
 world.box(576,324,1100,610)
 world.ink("HEYBE",160,58,1)
 world.ink("ARAS • Sv. "+str(world.level()),322,58,0,188)
 world.bar(world.origin+Vector2(72,93),1002,2,"ad8655")
 world.ink(str(world.s.coin)+" altın    "+str(world.s.ore)+" taş    "+str(world.s.leaf)+" ot    "+str(world.s.pot)+" iksir",760,58,1,530)
 world.box(1051,75,58,48,3)
 world.ink("×",1051,75,1)
 
 # Character equipment column: only the three real slots, no fictitious equipment.
 world.ink("KUŞANILAN",244,122,1,250)
 if world.specialized():
  var pieces=world.rare_count()
  world.ink(["Kor","Koru","Ayaz"][world.role]+" seti   "+str(pieces)+"/3   •   Nadir ve üstü",245,468,1,333)
  world.ink(["+10 / 20 can","%4 / 8 daha hızlı atış","+5 / 10 beceri hasarı"][world.role]+"   •   "+str(world.set_rank())+"/2",245,496,2 if pieces>=2 else 3,331)
 world.box(141,302,140,293,3)
 world.bar(world.origin+Vector2(86,173),110,2,"866640")
 world.jewel(141,172,"e8be7c")
 world.put(world.dressed(world.portrait(world.role)),world.origin+Vector2(141,375+world.menu_bob(4,2.4)),166)
 world.ink(world.CLASSES[world.role],141,418,1,112)
 for slot in 3:world.pack_equip_row(slot,201+slot*94)
 world.bar(world.origin+Vector2(430,111),2,414,"846146")
 
 # The original sort/lock touch targets are preserved. Twelve real item cells per page.
 world.ink("GANİMET",745,116,1,172)
 if world.chosen>=0 and world.chosen<world.s.pack.size():
  world.box(532,145,150,44,3)
  world.ink("Güce göre",532,145,0,132)
  world.box(954,145,178,44,2 if world.s.pack[world.chosen].get("locked",false) else 3)
  world.ink("Kilidi aç" if world.s.pack[world.chosen].get("locked",false) else "Kilitle",954,145,0,160)
 else:
  world.box(532,145,150,44,3)
  world.ink("Güce göre",532,145,3,132)
  world.box(954,145,178,44,3)
  world.ink("Kilitle",954,145,3,160)
 world.ink(str(world.s.pack.size())+" eşya",745,145,2,153)
 var page=world.pack_page()
 for j in world.PACK_PAGE_SIZE:
  var index=page*world.PACK_PAGE_SIZE+j
  var p=world.pack_grid_center(j)
  var a=world.s.pack[index] if index<world.s.pack.size() else null
  var active=world.chosen==index
  world.box(p.x,p.y,96,80,1 if active else 3)
  if a==null:
   world.jewel(p.x,p.y,"485d6e")
   continue
  world.pack_rarity_edge(a,p,96,80)
  world.put(world.gear_key(a),world.origin+p+Vector2(0,19),55)
  world.ink("Eşya sv."+str(a.lv),p.x,p.y+28,1 if active else 0,88)
  if a.get("locked",false):world.pack_small_lock(p+Vector2(32,-26))
  trait_badge(a,p+Vector2(-32,-26))
  if active:
   world.bar(world.origin+p+Vector2(-44,35),88,3,"fff4ad")
   if world.ui_motion:
    var offset=roundi(68*fposmod(world.ui_age*0.7,1.0))
    world.bar(world.origin+p+Vector2(-44+offset,35),20,3,"ffffff")
 
 # Navigation never overlaps a cell. Disabled arrows are visibly inert.
 world.box(478,365,64,39,3)
 world.ink("←",478,365,1 if page>0 else 3,44)
 world.box(1031,365,64,39,3)
 world.ink("→",1031,365,1 if page+1<world.pack_pages() else 3,44)
 world.ink("SAYFA   "+str(page+1)+" / "+str(world.pack_pages()),756,365,1,242)
 
 # Real affix and current comparison, selected and equipped side-by-side.
 if world.chosen>=0 and world.chosen<world.s.pack.size():
  var a=world.s.pack[world.chosen]
  var current=world.s.equipped[a.slot]
  var diff=a.power-world.bonus(a.slot)
  world.box(608,422,303,66,3)
  world.pack_rarity_edge(a,Vector2(608,422),303,66)
  var show_trait=world.trait_text(a)!="" or world.trait_text(current)!=""
  world.ink(world.item_name(a),608,402 if show_trait else 408,1,282)
  world.ink("Eşya sv."+str(a.lv)+" • +"+str(a.power)+" "+world.BONUS[a.slot],608,422 if show_trait else 435,2,280)
  if show_trait:world.ink(world.trait_text(a) if world.trait_text(a)!="" else "Ek nitelik yok",608,443,1,280)
  world.box(916,422,300,66,3)
  world.pack_rarity_edge(current,Vector2(916,422),300,66)
  world.ink("Kuşanılan: "+("Boş" if current==null else world.item_name(current)),916,402 if show_trait else 408,0,282)
  world.ink("+"+str(world.bonus(a.slot))+" → "+str(a.power)+"  •  "+("+" if diff>=0 else "")+str(diff)+" "+world.BONUS[a.slot],916,422 if show_trait else 435,2 if diff>0 else (3 if diff<0 else 0),276)
  if show_trait:world.ink(world.trait_text(current) if world.trait_text(current)!="" else "Ek nitelik yok",916,443,1,276)
  world.box(609,481,217,44,1)
  world.ink("KUŞAN" if a.get("school",world.role)==world.role else "Sınıf uyumsuz",609,481,0,193)
  world.box(892,481,270,44,3 if a.get("locked",false) else 2)
  world.ink("Kilitli" if a.get("locked",false) else ("Satışı onayla" if world.selling else "Sat • "+str(world.item_value(a))+" altın"),892,481,0,248)
 else:
  world.box(758,423,610,68,3)
  world.ink("Heyben boş. Düşmanları yenerek ekipman bul.",758,423,1,574)
 
 world.bar(world.origin+Vector2(72,518),1000,2,"866640")
 var info="En yüksek seviye" if world.level()==20 else str(world.s.xp-world.threshold(world.level()))+" / "+str(world.requirement(world.level()))+" TP"
 world.ink("GELİŞİM",138,542,1,122)
 world.bar(world.origin+Vector2(208,538),200,9,"324860")
 world.bar(world.origin+Vector2(208,538),int(world.progress()*200),9,"46d7c4")
 world.ink(info,308,566,2,202)
 world.ink(["Yalın","Pınar","Kor"][world.s.blade]+" • Ot %d  Maden %d  Balık %d"%world.s.skill,661,542,0,414)
 world.ink("Kamp "+str(world.s.cleared.size())+" / "+str(world.RAIDS.size())+"   •   Mühür "+str(world.s.marks.size())+" / 6",886,572,1,342)

func raid_hud():
 var lv=world.zone(world.player)
 var status="Bölge Sv. "+str(lv)+"   •   "+world.danger(world.player)
 if world.player.distance_to(Vector2(1100,900))<535 or world.player.distance_to(world.RING[6])<360 or world._combat.post_clear_city_safe():status="Güvenli bölge"
 world.set_ui_anchor("left")
 world.ink(status,157,165,2 if status=="Güvenli bölge" else 1,253)
 world.set_ui_anchor()
 if world.exam_hud():
  world.box(604,42,334,46,3)
  world.put("oathLoot"+str(world.role),world.origin+Vector2(465,58),33)
  world.ink(world.EXAMS[world.role]+"   •   "+world.exam_count(),621,42,1,271)
 if world.focus_raid>=0:
  var i=world.focus_raid
  var left=3
  for j in 3:
   if i*10+j in world.s.fallen:left-=1
  world.box(607,42,366,52)
  world.ink(("Kervan durağı "+str(i+1)+"   •   "+world.REGIONS[world.biome(world.RAIDS[i])]) if world.wave(i)==3 else world.FACTION[i%3]+"   •   "+["Muhafız "+str(left)+"/3","Lider","Sandığı aç"][world.wave(i)],607,42,1,343)
 if world.gear_flash>0:
  world.box(557,501,434,48)
  world.text(world.new_item,557,501)

func raid_map():
 for i in world.RAIDS.size():
  var q=world.to_map(world.RAIDS[i])
  var symbol="war3" if world.wave(i)<2 else ("war4" if world.wave(i)==2 else "roadFlag0")
  world.put(symbol,world.origin+q+Vector2(0,5),27 if world.wave(i)<2 else 17)
  if world.wave(i)<3:world.text(str(world.zone(world.RAIDS[i])),q.x+11,q.y-4)

func clock_draw():
 var day_name="Gece" if world.night>0.7 else ("Şafak" if world.hour<8 else ("Akşam" if world.hour>=17 else "Gündüz"))
 world.set_ui_anchor("right")
 world.box(1050,184,177,38,3)
 world.text(day_name+"  %02d:%02d"%[int(world.hour),int(fposmod(world.hour,1)*60)],1050,184)
 if world.s.letter and not world.s.paths.is_empty():
  world.set_ui_anchor("left")
  world.box(158,207,286,38)
  var offset=world.travellers[1].p-world.player
  world.text("Rıza  "+str(roundi(offset.length()/32))+" m  "+("←" if offset.x<0 else "→"),158,207)

func intro_hud():
 var idx=mini(2,int(world.story_time/5))
 var scene=world.STORY[idx]
 world.full_bar(0,world.ui_offset().y+67*world.ui_scale,"101424")
 world.text(scene[0],576,33)
 world.box(1034,34,162,46)
 world.text("Atla  ›",1034,34)
 var bottom=world.ui_offset().y+514*world.ui_scale
 world.full_bar(bottom,world.frame_size.y-bottom,"101424")
 world.bar(world.origin+Vector2(0,514),maxi(1,int(world.story_time*76.8)),3,"efbd62")
 world.text(scene[1],493,562)
 world.text(scene[2],493,599)
 world.box(1040,581,168,54)
 world.text("Başla" if idx==2 else "İleri  ›",1040,581)

func journal_draw():
 world.box(576,321,904,534)
 world.box(245,94,170,46,1)
 world.ink("Keşif defteri",245,94,2,153)
 world.ink("Yedi Mührün Sessizliği   •   Sefer "+str(world.s.round),540,98,1,367)
 world.box(843,94,177,46,2)
 world.ink("Sınıf sınavı",843,94,1,159)
 world.bar(world.origin+Vector2(202,122),748,2,"9c8055")
 world.box(971,102,63,53)
 world.text("×",971,102)
 var watch=world.repeat_hunt()
 world.text("Nöbet   •   Çanardı'yı Koru" if watch else "I   •   Çanardı'nın Kayıp Çocukları",576,143)
 if watch:world.text("Nöbet tamamlandı. Köprü yolu güvenli." if world.s.q==5 else "Efe ile Lale güvende; köprü yolunu koru.",576,180)
 else:world.text("Efe ile Lale eve döndü." if world.s.q==5 else "Efe ile Lale, sustuğu sanılan çanın sesini izledi.",576,180)
 for i in 5:
  var y=225+i*36
  if i==world.s.q:
   world.bar(world.origin+Vector2(190,y-16),772,33,"154f54")
   world.bar(world.origin+Vector2(190,y-16),4,33,"76fbe0")
   if world.ui_motion:
    var glow=roundi(716*fposmod(world.ui_age*0.42,1.0))
    world.bar(world.origin+Vector2(194+glow,y+14),48,2,"56a9a1")
  world.jewel(217,y,"60dcc8" if i<world.s.q else ("ffc566" if i==world.s.q else "627589"))
  world.ink("Bitti" if i<world.s.q else ("Şimdi" if i==world.s.q else "–"),276,y,2 if i<world.s.q else 1)
  world.ink(world.story_steps()[i]+("   %d/4"%clampi(world.s.hunt_done.size(),0,4) if i==1 and world.s.q==1 else ""),610,y,3 if i>world.s.q else 0)
 var route=world._root_debt.route_tip() if world._root_debt.stage() in [2,3,4,7] and world.s.q==5 else ""
 world.text(route if route!="" else world.story_hint(),576,409)
 world.text(("Alındı" if world.s.q==5 else "Ödül")+"  •  80 altın     Mühür %d/6     Kamp %d/21"%[world.s.marks.size(),world.s.cleared.size()],576,443)
 if world._root_debt.active():
  world.box(576,474,550,32,3)
  world.ink("Köklerin Borcu • "+world._root_debt.step(),576,474,1,520)
 elif world._root_debt.stage()>=9:world.ink("Köklerin Borcu • "+world._root_debt.step(),576,474,2,720)
 else:world.text("Mektubu Rıza'ya götür" if world.s.letter else ("Mektup teslim edildi" if world.rest_day==world.s.delivered else "Yan görev   •   Ulak Ada'yı bul"),576,474)
 for i in 3:
  var x=[327,575,820][i]
  world.box(x,525,[257,210,249][i],51,[3,0,1][i])
  world.text([("İpucu açık" if world.s.tips else "İpucu kapalı"),("İlk öyküyü izle" if watch else "Öyküyü izle"),("Nöbeti izle" if watch else "Ana görevi izle") if world.s.q<5 else "Dünyaya dön"][i],x,525)

# Keep notices in one compact rail. Prefer top-centre; if an NPC's label or
# quest marker occupies it, try bottom-centre (except while aiming).
func notice(message:String,style:int):
 if message=="":return
 var words=message.split(" ",false)
 var lines=[""]
 var width=0
 for word in words:
  var word_width=0
  for ch in word:word_width+=world.widths.get(ch,6)
  if lines.size()==1 and width>0 and width+world.widths.get(" ",6)+word_width>342:
   lines.append(word)
   width=word_width
  else:
   lines[-1]+=(" " if lines[-1]!="" else "")+word
   width+=word_width+(world.widths.get(" ",6) if width>0 else 0)
 var height=56 if lines.size()>1 else 38
 var protected_points=[]
 if world.vault<0:
  for npc in world.town+world.travellers:protected_points.append(npc.p)
  for city in [false,true]:protected_points.append(world.master_position(city))
 for y in [102,608]:
  if y>400 and world.aim_id>=0:continue
  var panel=Rect2(391,y-height*0.5,370,height)
  var clear=true
  for p in protected_points:
   var local=world.ui_local(p-world.frame_origin)
   if panel.intersects(Rect2(local-Vector2(124,112),Vector2(248,118))):
    clear=false
    break
  if not clear:continue
  world.box(576,y,370,height,style)
  for i in lines.size():
   world.ink(lines[i],576,y+(i*24-12 if lines.size()>1 else 0),0,346)
  return

func story_guide():
 var tip=""
 var step=int(world.s.get("onboarding",4))
 var stick_side="Sağ" if world.left_handed() else "Sol"
 var action_side="Soldaki" if world.left_handed() else "Sağdaki"
 if step==0:tip="1/4   "+stick_side+" çubukla yürü"
 elif step==1:tip="2/4   Büyük saldırı tuşuna dokun"
 elif step==2:tip="3/4   Atılma düğmesini dene"
 elif step==3 and not world.s.pack.is_empty():tip="4/4   Heybe → Eşya seç → Kuşan"
 else:
  match world.s.q:
   0:tip=stick_side+" çubukla Mina'ya yaklaş" if world.player.distance_to(world.town[0].p)>=98 else action_side+" Konuş'a dokun"
   1:tip="Büyük saldırı tuşunu basılı tut"
   2:tip="Demirci köyün sağında"
   3:tip="Kırmızı alandan atılarak kaç"
   4:tip="Mina ile konuş ve nöbeti bildir" if world.has_method("repeat_hunt") and world.repeat_hunt() else "Mina ile konuş ve çanı çal"
 notice(tip,3)

func status_panel():
 world.box(158,52,288,86)
 world.put("skill",world.origin+Vector2(59,95),86)
 world.put(world.dressed(world.portrait(world.role)),world.origin+Vector2(59,84),62)
 world.ink("Aras",152,27,1,82)
 if world.remaining()>0:world.ink("+"+str(world.remaining()),202,27,2)
 if world.s.paths.is_empty() and world.menu=="" and world.life<=0 and world.combat_time<=0:
  world.box(157,202,280,40,1)
  world.ink("Mina ile konuş" if world.s.training_stage==0 else "Portreye dokun  •  Yol seç",157,202,2,254)
 if not world.s.paths.is_empty() and world.menu=="" and world.life<=0 and world.combat_time<=0:
  var ready_row=1 if not world.skill_ready(1) and world.skill_blocked(world.family(0),1)=="" else (2 if not world.skill_ready(2) and world.skill_blocked(world.family(0),2)=="" else -1)
  if ready_row>=0:
   world.box(157,202,280,40,1)
   world.ink("Portre • "+("Özel beceri" if ready_row==1 else "Nihai beceri")+" öğren",157,202,2,254)
 world.ink("Sv. "+str(world.level()),257,27,0,64)
 var health=clampi(roundi(178.0*world.hp/world.cap()),0,178)
 world.bar(world.origin+Vector2(103,42),182,24,"0e101e")
 world.bar(world.origin+Vector2(105,44),178,20,"532334")
 world.bar(world.origin+Vector2(105,44),health,20,"e33553" if world.hp>world.cap()*0.25 else "fe5727")
 world.bar(world.origin+Vector2(105,44),health,4,"ff9791")
 world.bar(world.origin+Vector2(105,60),health,4,"ad263d")
 if world.hp<=world.cap()*0.25 and sin(world.t*10)>0:world.bar(world.origin+Vector2(105,43),178,3,"fff0ad")
 world.ink("%d / %d"%[world.hp,world.cap()],194,54)
 world.bar(world.origin+Vector2(105,73),178,8,"31445a")
 world.bar(world.origin+Vector2(105,73),int(178*world.progress()),8,"64f2d3")
 for i in range(1,10):world.bar(world.origin+Vector2(105+roundi(17.8*i),73),2,8,"132434")
 world.box(158,121,288,44)
 world.jewel(34,121,"ffbe53")
 world.ink(world.goal(),169,121,1,237)
 world.box(363,38,112,52,2)
 world.ink("Günlük",363,38)
 if world.s.q in [0,2,4] and (int(world.t)%9>=4 or world.life>0 or world.player.distance_to(world.town[1 if world.s.q==2 else 0].p)>192):
  var npc=world.ui_local(world.town[1 if world.s.q==2 else 0].p-world.frame_origin,"left")
  if npc.x>0 and npc.x<world.view_size.x/world.ui_scale and npc.y>84 and npc.y<650:
   var y=npc.y-84+sin(world.t*4)*3
   world.put("i11",world.origin+Vector2(npc.x,y+15),30)
   world.jewel(npc.x+15,y-8,"ffcd4f")

func tail(x, y):
 for i in 9:
  world.bar(world.origin+Vector2(x-18+2*i,y+2*i),36-i*4,2,"0a1020")
  if i<8:world.bar(world.origin+Vector2(x-16+2*i,y+2*i),32-i*4,2,"e8b459")
  if i<6:world.bar(world.origin+Vector2(x-12+2*i,y+2*i),24-i*4,2,"17253a")

func speech(title, line1, line2, yes, no):
 var person=["mina","smith","ada","riza"].find(world._root_debt.speaker if world.menu=="root_debt" else world.menu)
 var anchor=Vector2(576,374)
 if person>=0:
  anchor=world.ui_local((world.town+world.travellers)[person].p-world.frame_origin)
 var x=clampf(anchor.x,340,812)
 var y=clampf(anchor.y-161,83,335)
 world.box(x,y,646,146)
 if person>=0:world.tail(anchor.x,y+69)
 world.bar(world.origin+Vector2(x-295,y-21),590,2,"836d50")
 world.ink(title,x,y-43,1,555)
 world.ink(line1,x,y+3,0,598)
 world.ink(line2,x,y+37,2,598)
 if person>=0:
  var p=world.origin+Vector2(x-272,y-29)
  world.put(["w8","w12","life8","life12"][person],p+Vector2(0,world.menu_bob(2,2.5)),36)
 world.box(1072,62,66,58,3)
 world.ink("×",1072,62)
 world.box(576,555,650,112)
 for i in 2:
  var cx=424+i*304
  world.box(cx,556,284,68,1 if i==0 else 3)
  world.ink([yes,no][i],cx,556,0,251)

func ambient_talk():
 if world.combat_time>0 or world.life>0 or world.aim_id>=0 or world.menu!="" or int(world.t)%9>=4:return
 # The active story contact takes visual priority over passing idle chatter.
 if world.s.q in [0,2,4] and world.player.distance_to(world.town[1 if world.s.q==2 else 0].p)<140:return
 var who=-1
 var distance=193.0
 var people=world.town+world.travellers
 for j in 4:
  var gap=world.player.distance_to(people[j].p)
  if gap<distance:
   distance=gap
   who=j
 if who<0:return
 var p=world.ui_local(people[who].p-world.frame_origin)
 var hero=world.ui_local(world.player-world.frame_origin)
 var y=p.y-113
 if abs(y-(hero.y-20))<50 and abs(p.x-hero.x)<166:return
 if y<112 or p.x<444 or p.x>810 or (y<142 and p.x>651):return
 var phrase=[
  ["Çocukları gördün mü?","Köprüden bir ses geldi."],
  ["Ocağım hâlâ sıcak.","Göktaşın varsa getir."],
  ["Rıza'yı arıyorum.","Bir mektubum var."],
  ["Yol uzun, iksir al.","Bugün yol nasıldı?"]
 ][who][int(world.t/9)%2]
 if who==0 and world.s.q==4:phrase="Çanın dilini buldun mu?"
 if who==0 and world.s.rescued:
  if world.repeat_hunt():
   phrase=["Nöbeti al.","Köprüye dikkat et.","Boran'la görüş.","Muhafıza dikkat.","Nöbeti haber ver.","Köprü güvende."][world.s.q]
  else:phrase="Efe, Lale! Uzaklaşmayın."
 if who==2 and (world.s.letter or world.s.delivered==world.rest_day):phrase="Yolun açık olsun!"
 if who==3 and world.s.letter:phrase="Ada'dan mı geliyorsun?"
 world.box(p.x,y,280,48)
 world.tail(p.x,y+20)
 world.ink(phrase,p.x,y,0,253)

func draw_paths():
 if world.specialized():
  world.draw_discipline()
  return
 world.box(576,324,1112,610)
 world.ink("ARAS    /    YOL AĞACI",195,59,1)
 world.ink("Sv. %d    •    %d puan"%[world.level(),world.remaining()],526,59,2)
 world.bar(world.origin+Vector2(695,45),2,553,"866640")
 world.links()
 for n in world.PATH_POS.size():
  var p=world.PATH_POS[n]
  var active=world.has_path(n)
  var large=n%7==0 or n in [6,13,20,23]
  var h=68 if large else 54
  if n==world.inspecting:world.put("sun",world.origin+p+Vector2(0,53+world.menu_bob(2)),106+world.menu_bob(4))
  elif not active and world.blocked(n)=="":world.put("blue",world.origin+p+Vector2(0,41),82)
  world.put("ready" if active else "skill",world.origin+p+Vector2(0,h/2),h)
  world.put(world.PATH_ICONS[n],world.origin+p+Vector2(0,19 if large else 15),38 if large else 30)
  if not active and world.blocked(n)!="":
   world.put("node_dim",world.origin+p+Vector2(0,h/2),h)
   world.put("node_lock",world.origin+p+Vector2(h/2-7,h/2+1),20)
  if active:world.jewel(p.x+20,p.y+18,world.PATH_COLOR[int(n/7)])
  if n==world.inspecting:
   for side in [-1,1]:world.jewel(p.x+side*(h/2+3),p.y,"ffec9e")
 world.put("skill",world.origin+Vector2(96,352),80)
 world.put(world.dressed(world.portrait(world.role)),world.origin+Vector2(96,343),62)
 world.ink("Aras",96,259,1)
 for j in 3:
  var pos=[Vector2(115,141),Vector2(162,357),Vector2(123,510)][j]
  world.ink(["Kılıç","Avcı","Ayaz"][j],pos.x,pos.y,1)
 world.ink("Üç tını",96,392,3)
 world.ink("ZİRVE",633,93,3)
 world.box(366,578,235,52,3)
 world.ink("Ustalık  ›",366,578,2)
 world.box(1064,62,57,49,3)
 world.ink("×",1064,62)
 var n=world.inspecting
 var school=int(n/7)
 world.ink(world.PATH_NAME[n],875,63,1,299)
 world.ink(world.PATH_INFO[n][0],906,119,0,355)
 world.ink(world.PATH_INFO[n][1],906,148,0,355)
 world.ink(world.practice_label(school),906,178,2,355)
 var tip=world.blocked(n)
 if tip=="":tip="Açıldı" if world.has_path(n) else "Bir yol puanı gerekir."
 if n in [6,13,20]:tip="Zirve  •  "+tip
 if n==23 and world.has_path(n) and not world.triad():tip="Üç farklı yoldan beceri kuşan."
 world.ink(tip,906,207,3,353)
 world.box(907,272,340,54,3 if world.has_path(n) or world.blocked(n)!="" else 1)
 world.ink("Geri al   •   1 puan" if world.has_path(n) else "Aç   •   1 puan",907,272,2 if world.has_path(n) else 0)
 for row in 3:
  var k=world.family(row) if school==3 else school
  var idx=k*3+row
  var y=349+row*61
  var equipped=world.family(row)==k and world.skill_ready(row)
  var can_learn=world.skill_blocked(k,row)==""
  world.box(907,y,350,56,1 if equipped else (0 if can_learn else 3))
  world.put("skillpix"+str(idx),world.origin+Vector2(764,y+19),38)
  world.ink(world.NAMES5[idx],875,y,0,169)
  var beginning=equipped and row==0 and k==0 and not world.has_path(0)
  world.ink(("Başlangıç" if beginning else "Takılı") if equipped else (("Kuşan" if idx in world.s.trained else "Öğren") if can_learn else "Kilitli"),1029,y,2 if equipped else 1,84)
 var hint=world.explanation
 if hint=="":
  if world.s.training_stage<1:hint="Mina’dan ilk görevi al."
  elif world.s.training_stage<2:hint="Özel: Koru avını bitir."
  elif world.s.training_stage<3:hint="Nihai: Boran’da özü işle."
  elif world.level()<3:hint="Nihai: 3. seviyeye ulaş."
  else:hint="Yollar: Sv.4/7; dallar: yetkinlik."
 world.ink(hint,904,520,1,356)
 world.box(904,570,330,50,2 if world.reset_pending else 0)
 world.ink("Sıfırlamayı onayla" if world.reset_pending else "Puanları geri al",904,570)

func ledger_draw():
 world.box(576,324,1084,600)
 for i in 3:
  world.box(234+i*291,73,266,54,1 if world.ledger_page==i else 3)
  world.ink(["Kervan yolları","Yaratıklar","Başarımlar"][i],234+i*291,73,0)
 world.box(1056,69,56,52,3)
 world.ink("×",1056,69)
 if world.ledger_page==0:
  for n in 29:
   var x=143+n%5*113
   var y=158+int(n/5)*64
   world.box(x,y,106,54,2 if n==world.selected_stop else (1 if world.stop_open(n) else 3))
   world.ink(str(n) if n>0 and n<22 else world.stop_name(n),x,y,0 if world.stop_open(n) else 3,89)
   if n in world.s.shipments:world.jewel(x+37,y-13,"ffe595")
  world.ink("Turkuaz duraklar açık   •   Elmas teslimatı gösterir",362,545,3,552)
  var n=world.selected_stop
  var active_stop=world.stop_open(n)
  var icon="roadMarket"+str(world.biome(world.stop_p(n))) if active_stop else ("war"+str((n-1)%3) if n in range(1,22) else "fort8")
  world.put(icon,world.origin+Vector2(868,200),86)
  world.ink(world.stop_name(n)+"   •   "+world.REGIONS[world.biome(world.stop_p(n))],868,226,1,381)
  var info="Açık   •   Sv. "+str(world.zone(world.stop_p(n))) if active_stop else ("Kamp sandığını aç" if n<=21 else ("Hisara git" if n==28 else "Muhafızı yen"))
  world.ink(info+"   •   %d altın"%world.s.coin,868,264,2,371)
  var fee=world.route_fee(world.local_stop(),n)
  var trip_ok=active_stop and world.local_stop()>=0 and world.local_stop()!=n and world.s.cargo<0 and world.s.coin>=fee
  for j in 3:
   world.box(868,333+j*72,362,56,[0,1 if trip_ok else 3,2][j])
   var job="Yük al   •   %d altın"%world.route_reward(n) if n in range(1,22) and active_stop and n not in world.s.shipments else "Yük sözleşmesi"
   if world.s.cargo>0:job="Yükü bırak" if world.local_stop()==0 else "Teslim et   •   "+world.stop_name(world.s.cargo)
   world.ink(["Hedefi izle","Kervanla git / %d altın"%fee,job][j],868,333+j*72,0,332)
  world.ink("Yük   %d / 21"%world.s.shipments.size(),868,542,1)
  world.ink(world.travel_note if world.travel_note!="" else "Köy pazarından aldığın yükü açtığın durağa yaya götür.",576,584,2,990)
 elif world.ledger_page==1:
  for i in 9:
   var x=242+i%3*333
   var y=190+int(i/3)*144
   world.box(x,y,320,134,3)
   var count=world.s.field_notes.get(world.SPECIES[i],0)
   world.put(world.SKINS[i],world.origin+Vector2(x-101,y+18),66)
   if not count:world.put("node_dim",world.origin+Vector2(x-101,y+33),78)
   world.ink(world.SPECIES_NAMES[i] if count else "Bilinmeyen",x+35,y-34,1,209)
   world.ink("Av   "+str(count),x+38,y,2)
   world.ink(world.TACTICS[i] if count else "İlk avda açılır",x,y+43,0,298)
  world.ink("Kayıtlı tür   %d / 9"%world.s.field_notes.size(),576,579,2)
 else:
  var rows=[["Eve dönüş",int(world.s.rescued),1],["Yedi diyar",world.s.visited.size(),7],["Av günlüğü",world.s.field_notes.size(),9],["Kervan muhafızı",world.s.cleared.size(),21],["Altı mühür",world.s.marks.size(),6],["Yol ustası",world.s.shipments.size(),21]]
  for i in rows.size():
   var row=rows[i]
   var y=151+i*60
   world.ink(row[0],259,y,1)
   world.bar(world.origin+Vector2(420,y-5),390,11,"30475e")
   if row[1]:world.bar(world.origin+Vector2(420,y-5),int(390.0*row[1]/row[2]),11,"5adebd")
   world.ink("Tamamlandı" if row[1]>=row[2] else str(row[1])+" / "+str(row[2]),949,y,2)
  world.box(576,547,413,56,3)
  world.ink("Ek görsel efektler  •  "+("Kapalı" if world.reduced_fx else "Açık"),576,547)

func draw_origin():
 world.full_bar(0,world.frame_size.y,"090f1c")
 for j in 16:world.full_bar(8*j,8,["111d2e","101b2b","0e1728","0b1422"][int(j/4)])
 for side in [-1,1]:
  world.bar(world.origin+Vector2(576+side*334-143,42),286,2,"886544")
  world.jewel(576+side*183,43,"ffc775")
 world.ink("ÇANARDI    /    KARAKTER SEÇİMİ",576,42,1,330)
 for i in 3:
  var x=218+358*i
  var active=i==world.preview
  var c=world.PATH_COLOR[i]
  world.box(x,287,338,406,2 if active else 3)
  world.bar(world.origin+Vector2(x-159,94),318,385,"101d2e")
  world.put("dais"+str(i),world.origin+Vector2(x,334),238)
  for j in 17:
   var phase=fposmod(j*0.725+world.t*(0.27+0.01*j),1.0)
   var off=Vector2(sin(j*3.6+world.t*0.65)*136,290-phase*169)
   world.bar(world.origin+Vector2(x,0)+off,2+j%3,2+j%3,c if phase<0.76 else "546179")
  var moment=int(world.t*3+i)%12
  var key=world.portrait(i)
  if active and moment>=9:
   key="a"+str(4+moment-9) if i==0 else "hero"+str((i-1)*8+6+int(moment>9))
  world.put(key,world.origin+Vector2(x,302+roundi(2*sin(world.t*3+i))),159 if moment<9 or not active else 137)
  world.bar(world.origin+Vector2(x-156,334),312,2,c if active else "354661")
  world.ink(["SAVAŞÇI","OKÇU","BÜYÜCÜ"][i],x,358,1 if active else 0)
  world.ink(["Yakın dövüş  •  Dayanıklılık","Menzil  •  Hareketlilik","Buz büyüsü  •  Alan kontrolü"][i],x,389,0,298)
  for j in 3:
   world.put("relic"+str(i*3+j),world.origin+Vector2(x+86*(j-1),464),58)
  if active:
   world.jewel(x-143,357,c)
   world.jewel(x+143,357,c)
 world.box(576,562,1054,112,3)
 world.put("skillpix"+str(world.preview*3),world.origin+Vector2(103,593),64)
 world.ink("Aras    /    "+world.CLASSES[world.preview]+"    •    "+world.NAMES5[world.preview*3],424,539,1,522)
 world.ink(["Üçüncü kılıç darbesiyle komboyu bitir.","Mesafeni koru ve hareket ederek ateş et.","Ayaz Halkası ile düşmanları dondur."][world.preview],424,575,0,550)
 world.box(918,557,358,72,1)
 world.ink("Sınıfı seç ve başla   ›",918,557,0,318)
 world.ink("Seçimin bu karakter için kalıcıdır.",918,606,1,338)

func draw_discipline():
 world.box(576,324,1112,610)
 world.bar(world.origin+Vector2(695,45),2,553,"866640")
 world.ink("ARAS    /    "+["SAVAŞÇI","OKÇU","BÜYÜCÜ"][world.role],183,59,1,278)
 world.ink("Sv. %d    •    %d puan"%[world.level(),world.remaining()],530,59,2,263)
 var base=world.role*7
 var signature="class"+str(world.role)+str(world.s.paths)+str(world.s.deep)
 if signature!=world.graph_id:
  if world.graph_tex:world.cpu.erase(str(world.graph_tex.get_instance_id())+"_700_548false")
  world.graph_id=signature
  var im=Image.create_empty(700,548,false,Image.FORMAT_RGBA8)
  for k in range(1,7):
   for parent in world.parents(base+k):
    world.path_line(im,world.TREE[parent-base],world.TREE[k],world.PATH_COLOR[world.role] if world.has_path(parent) and world.has_path(base+k) else "50607a")
  var color=world.PATH_COLOR[world.role] if world.has_path(base+6) else "465977"
  world.path_line(im,world.TREE[6],Vector2(626,443),color)
  world.path_line(im,Vector2(626,443),Vector2(231,443),color)
  for k in range(7,10):world.path_line(im,Vector2(world.TREE[k].x,443),world.TREE[k],color)
  world.graph_tex=ImageTexture.create_from_image(im)
 world.put(world.graph_tex,world.origin+Vector2(350,548),548)
 for k in 10:
  var p=world.TREE[k]
  var n=base+k if k<7 else 24+k-7
  var active=world.has_path(n) if k<7 else world.deep(k-7)>0
  var ready=world.blocked(n)=="" if k<7 else world.deep_gate(k-7)==""
  if world.inspecting==n:world.put("sun",world.origin+p+Vector2(0,58+world.menu_bob(2)),116+world.menu_bob(4))
  elif not active and ready:world.put("blue",world.origin+p+Vector2(0,50),100)
  world.put("ready" if active else "skill",world.origin+p+Vector2(0,36),72)
  world.put(world.PATH_ICONS[n] if k<7 else "skillpix"+str(world.role*3+k-7),world.origin+p+Vector2(0,21),42)
  if not ready and not active:world.put("node_lock",world.origin+p+Vector2(24,32),24)
  if world.inspecting==n:
   for side in [-1,1]:world.jewel(p.x+side*39,p.y,"ffec9e")
  var title=world.PATH_NAME[n] if k<7 else world.DEEP_NAMES[world.role][k-7]+" "+str(world.deep(k-7))+"/"+str(world.MAX_RANK[k-7])
  var label_w=103 if k in [5,6] else (127 if k<7 else 152)
  world.bar(world.origin+p+Vector2(-label_w*0.5,37),label_w,24,"142338")
  world.ink(title,p.x,p.y+49,1 if world.inspecting==n else (2 if active else 0),label_w-4)
 world.put(world.dressed(world.portrait(world.role)),world.origin+Vector2(103,192),83)
 world.ink("ZİRVE",626,207,1,99)
 world.ink("İLERİ",106,477,1,100)
 world.ink("USTALIK",106,505,1,100)
 world.box(366,578,235,52,3)
 world.ink("Ustalık  ›",366,578,2)
 world.box(1064,62,57,49,3)
 world.ink("×",1064,62)
 var n=world.inspecting
 var late=n>=24
 var idx=n-24
 var title=world.DEEP_NAMES[world.role][idx] if late else world.PATH_NAME[n]
 var info=world.PATH_INFO[n] if not late else [world.DEEP_DESC[world.role][idx] if idx<2 else "Canı üçte bir kalan hedefe +2 hasar","Her rütbe için   •   "+str(world.deep(idx))+"/"+str(world.MAX_RANK[idx])]
 world.ink(title,875,63,1,299)
 world.ink(info[0],906,116,0,355)
 world.ink(info[1],906,146,0,355)
 world.ink(world.practice_label(world.role),906,177,2,355)
 var reason=world.deep_gate(idx) if late else world.blocked(n)
 world.ink(reason if reason!="" else ("Açıldı" if world.has_path(n) else "Bir puan gerekir."),906,208,3,353)
 var btn="Sınıf yeteneği" if n==base else ("Geri al   •   1 puan" if world.has_path(n) else ("En yüksek rütbe" if late and world.deep(idx)==world.MAX_RANK[idx] else ("Geliştir" if late else "Aç")+"   •   1 puan"))
 world.box(907,272,340,54,3 if n==base or reason!="" else 1)
 world.ink(btn,907,272,0,321)
 for row in 3:
  var id=world.role*3+row
  var y=349+61*row
  var known=world.skill_ready(row)
  var can_learn=world.skill_blocked(world.role,row)==""
  world.box(907,y,350,56,1 if known else (0 if can_learn else 3))
  world.put("skillpix"+str(id),world.origin+Vector2(764,y+19),38)
  world.ink(world.NAMES5[id],875,y,0,169)
  world.ink("Takılı" if known else ("Öğren" if can_learn else "Kilitli"),1029,y,2 if known else 1,84)
 var hint=world.explanation
 if hint=="":hint="Koru avını bitir." if world.s.training_stage<2 else ("Boran’da özü işle." if world.s.training_stage<3 else "Puanlarını köyde geri alabilirsin.")
 world.ink(hint,904,519,1,356)
 world.box(904,570,330,50,2 if world.reset_pending else 0)
 world.ink("Sıfırlamayı onayla" if world.reset_pending else "Puanları geri al",904,570)

func draw_oath():
 var progress_count=world.s.trials[world.role]
 var ready=progress_count>=world.REQUIRED[world.role]
 var locked=progress_count<0
 var choice=world.s.oaths[world.role]
 world.box(576,324,914,540)
 world.ink("SINIF SINAVI    /    "+world.EXAMS[world.role],536,99,1,658)
 world.box(990,98,58,48,3)
 world.ink("×",990,98)
 world.bar(world.origin+Vector2(172,132),808,2,"ab8052")
 world.put("skill",world.origin+Vector2(234,262),121)
 world.put("guideMaster"+str(4*world.role+(int(world.ui_age*5)%4 if world.ui_motion else 0)),world.origin+Vector2(234,251+world.menu_bob(3,2.5)),105)
 world.ink(world.MASTERS[world.role],445,164,2,261)
 world.ink(world.exam_count(),899,164,1)
 world.ink(world.MENTOR_LINE[world.role] if locked else (world.CITY_NAMES[world.role]+" meydanı   •   "+("Yeminini seç." if world.can_bind() else "Ustayı bul.") if ready else world.TASK_TEXT[world.role][0]),635,204,0,660)
 world.ink(("Özel beceri gerekmiyor." if locked else world.TASK_TEXT[world.role][1]) if not ready else ("Seçimini bu meydanda değiştirebilirsin." if choice else "İlk yemininde "+world.HEIRLOOM[world.role]+" ve 85 TP kazan."),635,237,0,660)
 world.bar(world.origin+Vector2(319,265),629,10,"091521")
 if progress_count>0:world.bar(world.origin+Vector2(319,265),roundi(629.0*progress_count/world.REQUIRED[world.role]),10,world.PATH_COLOR[world.role])
 for j in 2:
  var x=387+j*378
  world.box(x,378,350,148,1 if choice==j+1 else (0 if world.can_bind() else 3))
  world.put("skillpix"+str(world.role*3+1+j),world.origin+Vector2(x-128,364),48)
  world.ink(world.OATH_TITLES[world.role][j]+("  •  Etkin" if choice==j+1 else ""),x+24,340,1,238)
  world.ink(world.OATH_TEXT[world.role][j][0],x,386,0,320)
  world.ink(world.OATH_TEXT[world.role][j][1],x,417,0,320)
 var label="Sınava başla" if locked and world.oath_local else ("Ustayı işaretle" if locked else ("Meydana yönel" if ready else "Avlanmaya dön"))
 if world.can_bind():label="Şimdilik ayrıl"
 world.box(576,514,440,58,1)
 world.ink(label,576,514,0)
 if world.specialization_eligible():
  world.box(576,562,420,46,1)
  world.ink("Kalıcı uzmanlık   •   Sv. 10",576,562,1,408)
 else:world.ink("Bir yemine dokunarak etkinleştir." if world.can_bind() else (world.TASK_TEXT[world.role][0] if locked else "İki yeminden yalnızca biri etkin olabilir."),576,562,1,822)

func draw_specialization():
 var choice=int(world.s.get("specialization",0))
 var can_choose=world.can_choose_specialization()
 world.box(576,324,914,540)
 world.ink("USTALIK    /    KALICI UZMANLIK",536,99,1,658)
 world.box(990,98,58,48,3)
 world.ink("×",990,98)
 world.bar(world.origin+Vector2(172,132),808,2,"ab8052")
 world.ink("Sv. 10   •   "+world.MASTERS[world.role],576,172,1,770)
 world.ink("Yeminini değiştirmez; tek bir karakter uzmanlığı kazanırsın.",576,209,0,800)
 world.ink("Yol puanı sıfırlaması bu seçimi değiştirmez.",576,239,0,800)
 for j in 2:
  var x=387+j*378
  var selected=choice==j+1 or world.specialization_pending==j+1
  world.box(x,340,350,148,1 if selected else (0 if can_choose else 3))
  world.put("path"+str(8 if j==0 else 6),world.origin+Vector2(x-128,325),48)
  world.ink(world.SPECIALIZATION_NAMES[j]+("  •  Kalıcı" if choice==j+1 else ""),x+24,304,1,238)
  world.ink(world.SPECIALIZATION_TEXT[j][0],x,345,0,320)
  world.ink(world.SPECIALIZATION_TEXT[j][1],x,378,0,320)
 var hint="Seçim tamamlandı." if choice else ("Birini seç ve onayla. Geri alınamaz." if can_choose else "Ustanın şehir meydanındaki sınav alanına git.")
 world.ink(hint,576,452,1,794)
 if can_choose:
  world.box(576,514,420,52,1 if world.specialization_pending>0 else 3)
  world.ink("Kalıcı seçimi onayla",576,514,0)
 world.box(576,565,420,46,0)
 world.ink("Geri",576,565,1)

func exam_hud():
 return world.vault<0 and world.s.trials[world.role]>=0 and world.s.oaths[world.role]==0 and world.focus_raid<0 and world.s.q!=3

func performance_overlay():
 if not bool(world.control_preference("performance_overlay",false)):return
 world.set_ui_anchor()
 world.box(576,619,408,49,3)
 var memory="%.1f MB %s"%[world.perf_mem,world.perf_mem_kind] if world.perf_mem>=0.0 else "Bellek N/A"
 world.ink("%d FPS  •  %.1f ms  •  %s"%[world.perf_fps,world.perf_ms,memory] if world.perf_ms>0 else "Ölçüm başlıyor...",576,611,1,390)
 world.ink("Kare aralığı / işlem belleği",576,632,0,390)

