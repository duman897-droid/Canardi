extends RefCounted
# One optional village interior. World player/save coordinates always remain at
# the exterior door. No room flag in save records and no vault/reward reuse.
const DOOR=Vector2(800,1216)
const ROOM_DOOR=Vector2(0,204)
const KEEPER=Vector2(-236,-112)
const TALK=Vector2(-238,4)
const BENCH=Vector2(246,-32)
const BOUNDS=Rect2(-454,-156,908,370)
var world
var active=false
var position=Vector2(0,176)
var look=Vector2.UP
var gait=0.0
var moving=false
var age=0.0
var dialog=false
var resting=0.0
var note=""
var note_left=0.0
var touch_id=-1
var stick=Vector2.ZERO
# Each furniture's solid foot rectangle is separate from its visual silhouette.
# Art is independently authored at native 2px and sorted by contact point.
var furniture=[
 {"key":"innHearth","p":Vector2(-80,-112),"size":Vector2(104,104),"solid":Rect2(-128,-140,96,28)},
 {"key":"innCounter","p":Vector2(-238,-22),"size":Vector2(124,70),"solid":Rect2(-294,-70,112,48)},
 {"key":"innLongTable","p":Vector2(-268,108),"size":Vector2(112,62),"solid":Rect2(-318,76,100,32)},
 {"key":"innLongTable","p":Vector2(232,112),"size":Vector2(112,62),"solid":Rect2(182,80,100,32)},
 {"key":"innBed","p":Vector2(376,-38),"size":Vector2(114,74),"solid":Rect2(324,-80,104,42)},
 {"key":"innBench","p":Vector2(246,-64),"size":Vector2(92,34),"solid":Rect2(202,-80,88,16)},
 {"key":"innShelf","p":Vector2(-375,-104),"size":Vector2(108,74),"solid":Rect2(-427,-123,104,19)},
 {"key":"innKeg","p":Vector2(-405,-38),"size":Vector2(56,62),"solid":Rect2(-432,-66,54,28)},
 {"key":"innKeg","p":Vector2(-356,-32),"size":Vector2(50,56),"solid":Rect2(-381,-56,50,24)},
 {"key":"innStool","p":Vector2(-343,100),"size":Vector2(40,38),"solid":Rect2(-357,80,28,20)},
 {"key":"innStool","p":Vector2(-192,100),"size":Vector2(40,38),"solid":Rect2(-206,80,28,20)},
 {"key":"innStool","p":Vector2(156,105),"size":Vector2(40,38),"solid":Rect2(142,85,28,20)},
 {"key":"innStool","p":Vector2(308,105),"size":Vector2(40,38),"solid":Rect2(294,85,28,20)},
 {"key":"innLantern","p":Vector2(-430,-110),"size":Vector2(30,50),"solid":Rect2()},
 {"key":"innLantern","p":Vector2(432,-110),"size":Vector2(30,50),"solid":Rect2()}
]
func _init(owner):
 world=owner

func available():
 return not active and world.vault<0 and world.s.intro_done and world.menu=="" and world.player.distance_to(DOOR)<42

func enter():
 if not available():return
 if not world.at_rest() or world.cast>0:
  world.say("Hana girmeden önce savaşı veya avı bitir.")
  return
 if not world.valid(DOOR):
  world.say("Han yolu kapalı.")
  return
 var old=world.player
 world.player=DOOR
 if not world.save():
  world.player=old
  world.say("Han girişi için güvenli kayıt gerekli.")
  return
 world.clear_controls()
 world.moving=false
 active=true
 position=Vector2(0,176)
 look=Vector2.UP
 gait=0.0
 age=0.0
 moving=false
 dialog=false
 resting=0.0
 note="Yolcu Hanı • Kayıt avluda tutulur."
 note_left=3.5
 cancel_touch()
 world.camera.position=Vector2.ZERO
 world.sound(610)

func leave():
 if not active:return
 active=false
 dialog=false
 resting=0.0
 cancel_touch()
 world.clear_controls()
 world.player=DOOR
 world.camera.position=DOOR-Vector2(0,18)
 world.moving=false
 world.facing=Vector2.DOWN
 world.say("Han avlusuna döndün.")
 world.save()

func back():
 if dialog:dialog=false
 else:leave()

func cancel_touch():
 touch_id=-1
 stick=Vector2.ZERO

func valid(p:Vector2):
 if not BOUNDS.has_point(p):return false
 for a in furniture:
  if a.solid.has_area() and a.solid.grow(9).has_point(p):return false
 # Innkeeper is an actual character, not traversable decor.
 if p.distance_to(KEEPER)<20:return false
 return true

func action_name():
 if position.distance_to(ROOM_DOOR)<48:return "Çık"
 if position.distance_to(KEEPER)<78 or position.distance_to(TALK)<54:return "Konuş"
 if position.distance_to(BENCH)<76:return "Dinlen"
 return "Eylem"

func action():
 if dialog:
  dialog=false
  return
 if resting>0:return
 match action_name():
  "Çık":leave()
  "Konuş":
   dialog=true
   cancel_touch()
   world.sound(510)
  "Dinlen":
   # Atmosphere only. No healing, time skip, currency, resources or reward.
   resting=1.6
   cancel_touch()
   note="Ocak başında soluklanıyorsun."
   note_left=3.1
  _:
   note="Hancıya, banka ya da kapıya yaklaş."
   note_left=2.0

func action_center():
 return world.button_screen(4)

func input(e):
 if e is InputEventKey:
  if not e.pressed or e.echo:return
  if e.keycode==KEY_ESCAPE:back()
  elif e.keycode in [KEY_E,KEY_ENTER]:action()
  return
 if e is InputEventScreenTouch or (e is InputEventMouseButton and e.button_index==1 and e.device!=-1):
  var id=e.index if e is InputEventScreenTouch else 99
  if not e.pressed:
   if id==touch_id:cancel_touch()
   return
  if not world.safe_rect.has_point(e.position):return
  if dialog:
   action()
   return
  if e.position.distance_to(action_center())<(world.button_size(4)*0.5+8)*world.ui_scale:
   action()
   return
  var center=world.joy_screen()
  if e.position.distance_to(center)<115*world.ui_scale and touch_id<0 and resting<=0:
   touch_id=id
   stick=((e.position-center)/(60*world.ui_scale)).limit_length()
   return
  # Optional world tap only when the target is already within interaction range.
  var at=world.frame_origin+e.position
  if (action_name()=="Konuş" and at.distance_to(KEEPER-Vector2(0,24))<48) or (action_name()=="Dinlen" and at.distance_to(BENCH)<64) or (action_name()=="Çık" and at.distance_to(ROOM_DOOR)<55):action()
 elif (e is InputEventScreenDrag and e.index==touch_id) or (e is InputEventMouseMotion and touch_id==99):
  stick=((e.position-world.joy_screen())/(60*world.ui_scale)).limit_length()

func step(dt):
 age+=dt
 note_left=maxf(0,note_left-dt)
 resting=maxf(0,resting-dt)
 moving=false
 if dialog or resting>0:return
 var v=stick
 if touch_id<0:
  v=Vector2(int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A)),int(Input.is_key_pressed(KEY_S))-int(Input.is_key_pressed(KEY_W)))
 if v.length()<0.1:return
 look=v.normalized()
 var delta=look*164.0*dt
 var old=position
 for axis in [Vector2(delta.x,0),Vector2(0,delta.y)]:
  if valid(position+axis):position+=axis
 var distance=position.distance_to(old)
 moving=distance>0.01
 gait=fposmod(gait+distance/78.0,1.0)

func hero():
 var vertical=absf(look.y)>absf(look.x)
 var dir="b" if look.y<0 else "f"
 if not vertical:dir="s"
 var key="a0"
 if moving:key="heroWalk%d_%s%d"%[world.role,dir,clampi(int(gait*8),0,7)]
 elif world.role==0:
  if vertical:key="w4" if look.y<0 else "w0"
 else:key="hero"+str((world.role-1)*8+(2 if vertical and look.y<0 else 0))
 world.put("shade",position+Vector2(0,5),16,false,42)
 world.v21_actor_put(world.dressed(key),position,52,look.x<0 and not vertical)

func draw():
 world.camera.position=Vector2.ZERO
 world.begin_frame()
 world.bar(world.frame_origin,world.frame_size.x,world.frame_size.y,"17171d")
 world.put("innFloor",Vector2(0,268),540,false,1000)
 # Ground contact and localized warm hearth (authored 2D light, not true GI).
 world.put("innLight",Vector2(-80,-22),148,false,224)
 world.put("innLight",Vector2(-430,-66),94,false,128)
 world.put("innLight",Vector2(432,-66),94,false,128)
 var actors=furniture.duplicate()
 actors.append({"key":"hero","p":position})
 actors.append({"key":"keeper","p":KEEPER})
 actors.sort_custom(func(a,b):return a.p.y<b.p.y)
 for a in actors:
  if a.key=="hero":hero()
  elif a.key=="keeper":
   world.put("shade",KEEPER+Vector2(0,5),16,false,38)
   world.c_actor_put("innKeeper"+str(int(age*1.6)%2),KEEPER,50)
  else:
   if a.solid.has_area():world.put("shade",a.p+Vector2(0,6),26,false,int(a.size.x))
   var key=a.key+str(int(age*7)%3) if a.key=="innHearth" else a.key
   world.put(key,a.p,int(a.size.y),false,int(a.size.x))
 # Foreground gate and depth trim.
 world.put("innThreshold",ROOM_DOOR+Vector2(0,38),60,false,124)
 if position.distance_to(KEEPER)<130:world.label_at("Hancı Deniz",KEEPER-Vector2(0,70))
 if position.distance_to(ROOM_DOOR)<120:world.label_at("Avluya çıkış",ROOM_DOOR+Vector2(0,37))
 if position.distance_to(BENCH)<100:world.label_at("Ocak bankı",BENCH-Vector2(0,18))
 world.end_world()
 world.set_ui_anchor()
 world.box(576,42,384,54)
 world.ink("Çanardı • Yolcu Hanı",576,42,1,356)
 world.set_ui_anchor(world.joy_anchor())
 var scale=world.control_scale()
 var center=world.joy_design()
 world.control_alpha=world.control_fade()
 world.put("joy",world.origin+center+Vector2(0,95*scale),roundi(190*scale))
 world.put("thumb",world.origin+center+stick*53*scale+Vector2(0,37*scale),roundi(74*scale))
 world.control_alpha=1.0
 world.set_ui_anchor(world.button_anchor(4))
 var b=world.button_design(4)
 var size=world.button_size(4)
 var icon=roundi(size*0.58)
 world.put("ready" if action_name()!="Eylem" else "skill",world.origin+b+Vector2(0,size/2),size)
 world.put("hud_interact",world.origin+b+Vector2(0,icon/2),icon)
 world.ink(action_name(),b.x,b.y+29,0)
 world.set_ui_anchor()
 if note_left>0 and not dialog:
  world.box(576,566,474,46)
  world.ink(note,576,566,0,446)
 if dialog:
  world.veil()
  world.box(576,369,710,264,2)
  world.ink("Deniz • Han sahibi",576,278,1,664)
  world.ink("Ocak sıcak, yollar uzun. İstersen bankta otur.",576,321,0,664)
  world.ink("Çeşme kuzeyde, köprü doğu yolunda.",576,355,0,664)
  world.ink("Yeniden açtığında han avlusunda başlarsın.",576,389,1,664)
  world.box(576,449,212,54,1)
  world.ink("Kapat",576,449,1)
 world.performance_overlay()
 world.end_ui()
 world.finish_frame()

func exterior_draw():
 # Follow the already visible mug-sign facade, do not add a floating waypoint.
 if world.player.distance_to(DOOR)>430:return
 if world.art_v23_at(DOOR):
  # Sign's bracket sits against the existing left facade above the barrel.
  # Deliberately bypass automatic palette remapping: the 20px source is
  # already native authored on the approved material swatches.
  world.put(world.tex("innSignV23"),DOOR-Vector2(44,96),40,false,40)
 else:
  world.put("innSign",DOOR-Vector2(53,48),36,false,32)
 if available() and world.near()!=null and world.near().k=="inn":
  world.label_at("Yolcu Hanı • Gir",DOOR+Vector2(50,-270))
