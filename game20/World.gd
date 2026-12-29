extends "res://Frontier.gd"
# Composition: World owns the authoritative game state; components own behavior.
var _hud_view=preload("res://WorldHUD.gd").new(self)
var _combat=preload("res://WorldCombat.gd").new(self)
var _root_debt=preload("res://RootDebt.gd").new(self)
var _inn=preload("res://InnRoom.gd").new(self)
var _qa=null
var _qa_checked=false

# Optional source-only harness; its path is not a preloaded release dependency.
func _qa_driver():
 if not _qa_checked:
  _qa_checked=true
  var path="res://QA/WorldQA.gd"
  if ResourceLoader.exists(path):_qa=load(path).new(self)
 return _qa

func _grid_check_qa():
 var q=_qa_driver()
 if q!=null:q.grid_check()
var s={"marks":[],"used":{},"skill":[0,0,0],"last":[1100,948],"q":0,"xp":0,"coin":0,"ore":0,"leaf":0,"pot":3,"blade":0,"round":1}
var hp=100
var foes=[]
var shots=[]
var loot=[]
var effects=[]
var facing=Vector2.DOWN
var moving=false
var step_time=0.0
# Pure visual gait phase. Physical speed, audio cadence and step_time retain their original behavior.
var gait_phase=0.0
var cooldown=0.0
var swing=0.0
var inv=0.0
var dash=0.0
var evade=0.0
var vortex=0.0
var pulse=0.0
var combo=0
var chain=0.0
var target=Vector2.ZERO
var msg=""
var life=0.0
var menu=""
var last_menu=""
var hero_health_visible=false
var hero_health_anchor=Vector2.ZERO

func sync_menu():
 if menu!=last_menu:
  last_menu=menu
  ui_age=0.0
 ui_motion=menu!="" and menu!="intro" and not reduced_fx

func menu_tick(dt):
 sync_menu()
 if menu!="":ui_age+=clampf(dt,0.0,0.05)

func hero_health_bar():
 return _hud_view.hero_health_bar()

var held=-1
var stick=-1
var stick_pos=Vector2.ZERO
var stick_from=Vector2.ZERO
var demo=false
var ai=false
var time=0
var film_max=378
var view=[]
var strikes=0
var hitstop=0.0
const GameAudio=preload("res://GameAudio.gd")
var game_audio
var audio_poll=0.0
var audio_track="town"
var audio_ambience="valley"
var foot_distance=0.0
var foot_alternate=0
var settings_note=""
var perf_elapsed=0.0
var perf_frames=0
var perf_fps=0
var perf_ms=0.0
var perf_mem=-1.0
var perf_mem_kind="N/A"
const SaveStore=preload("res://SaveStore.gd")
const SAVE=SaveStore.CURRENT
var save_warning=false
var save_unavailable=false
var save_reset_confirm=false
var save_reset_error=""
var save_recovered=false
var save_source=""
var warning_return_menu=""
var pause_return_menu=""
var pause_error=""
var sprint=false
var cast=0.0
var save_clock=0.0
var world_video=false
var travel=false
var report=false
var beacon=-1
var goal_name=""
var hunting=[]
var refresh_ticks=0
var motion=Vector2.ZERO
var map_time=0.0
var onboarding_distance=0.0

func cap():return 100+15*(level()-1)+bonus(2)+20*pts(1)+30*pts(3)+15*pts(14)+((deep(1)*8+set_rank()*10) if role==0 else 0)
func _ready():
 if not OS.get_cmdline_user_args().is_empty() or OS.get_environment("CANARDI_TEST")=="yes" or OS.get_environment("CLASS_CHECK")=="yes" or OS.get_environment("OATH_RELOAD")=="yes":_qa_driver()
 if _qa!=null:_qa.configure()
 prepare()
 if offline:roll.seed=851
 else:roll.randomize()
 var loaded_progress=false
 if not offline:
  var loaded=SaveStore.load_latest()
  save_source=loaded.source
  save_warning=loaded.recovered or not loaded.bad.is_empty()
  save_recovered=loaded.recovered
  save_unavailable=loaded.data==null and not loaded.bad.is_empty()
  if loaded.data!=null:
   s.merge(loaded.data,true)
   loaded_progress=true
 for field in ["pack","fallen","cleared","drops","hunt_done"]:
  if not s.has(field):s[field]=[]
 for field in ["shipments","visited","shrines","towers","vaults","towns"]:
  if not s.has(field):s[field]=[]
 if not s.has("trials"):s.trials=[-1,-1,-1]
 if not s.has("oaths"):s.oaths=[0,0,0]
 game_audio=GameAudio.new()
 add_child(game_audio)
 game_audio.setup(not offline and not ai and OS.get_environment("CANARDI_TEST")!="yes" and OS.get_environment("CLASS_CHECK")!="yes" and OS.get_environment("OATH_RELOAD")!="yes",not offline)
 reduced_fx=s.get("reduced_fx",game_audio.prefs.reduce_fx)
 if not s.has("cargo"):s.cargo=-1
 if not s.has("harvest"):s.harvest={}
 if not s.has("grain"):s.grain=0
 if not s.has("field_notes"):s.field_notes={}
 if not s.has("equipped"):s.equipped=[null,null,null]
 if not s.has("encounters"):s.encounters={}
 if not s.has("mastery"):s.mastery=[0,0,0,0,0,0,0,0,0]
 if not s.has("intro_done"):s.intro_done=s.has("role") or (offline and not (storyfilm or storytest or progression_test)) or OS.get_environment("CANARDI_TEST")=="yes"
 if not s.has("rescued"):s.rescued=s.q==5 or s.round>1
 if not s.has("tips"):s.tips=not s.intro_done
 role=clampi(int(s.get("role",0)),0,2)
 if not s.has("paths"):
  s.paths=[role*7] if s.has("role") else []
  s.loadout=[role,role,role]
 migrate_level_curve()
 init_training(loaded_progress)
 hp=clampi(int(s.get("player_hp",cap())),1,cap())
 if showcase:menu="class"
 landscape()
 setup_world()
 init_life()
 player=Vector2(s.last[0],s.last[1])
 update_cells()
 if not valid(player):player=Vector2(1100,948)
 if s.cargo>0:
  map_mark=stop_p(s.cargo)
  goal_name="Yük "+str(s.cargo)
 if _qa!=null:_qa.prepare_scene()
 for id in ["upcut","downcut"]:
  var arc=tex("slash").get_image().duplicate()
  arc.rotate_90(COUNTERCLOCKWISE if id=="upcut" else CLOCKWISE)
  cache[id]=ImageTexture.create_from_image(arc)
 routines()
 reset_enemies()
 camera.position=player-Vector2(0,18)
 if _qa!=null and _qa.after_world():return
 if _qa!=null and _qa.prepare_origin():pass
 elif not offline and OS.get_environment("CANARDI_TEST")!="yes" and not specialized() and s.paths.is_empty():
  menu="origin"
 if _qa!=null and _qa.after_origin():return
 if menu=="" and not s.intro_done:begin_intro()
 if save_warning:
  warning_return_menu=menu
  menu="save_warning"
 if _qa!=null:_qa.after_ready()


func award_xp(amount):
 var before=level()
 s.xp+=amount
 if level()>before:
  note_left=4.5
  hp=cap()

func save():
 if offline or menu=="origin" or (menu in ["pause","settings","controls"] and pause_return_menu=="origin"):return true
 if save_warning or save_unavailable:return false
 s.clock=before_clock if menu=="intro" or (menu in ["pause","settings","controls"] and pause_return_menu=="intro") else clock
 s.last=[room_center.x,room_center.y] if vault>=0 else [player.x,player.y]
 s.save_version=SaveStore.VERSION
 s.player_hp=clampi(int(hp),1,cap())
 if not SaveStore.write_record(s):
  say("Kayıt yazılamadı. Tekrar dene.")
  pause_error="Kayıt yazılamadı. Tekrar dene."
  return false
 pause_error=""
 return true

func clear_controls():
 clear_aim()
 stick=-1
 held=-1
 stick_pos=Vector2.ZERO
 target=Vector2.ZERO

func acknowledge_save_warning():
 if menu!="save_warning" or save_reset_confirm:return
 save_warning=false
 menu=warning_return_menu
 warning_return_menu=""
 save_reset_error=""
 if not save_unavailable:save()

func begin_new_record_confirmation():
 if not save_unavailable:return
 if menu=="pause":
  warning_return_menu=pause_return_menu
  menu="save_warning"
  save_warning=true
 if menu!="save_warning":return
 save_reset_confirm=true
 save_reset_error=""

func cancel_new_record_confirmation():
 save_reset_confirm=false
 save_reset_error=""

func confirm_new_record():
 if menu!="save_warning" or not save_unavailable or not save_reset_confirm:return
 var result=SaveStore.archive_unreadable()
 if not result.ok:
  save_reset_error="Kayıt okunabilir durumda. Oyunu yeniden aç." if result.get("valid_found",false) else "Arşiv tamamlanamadı. Yeni kayıt açılmadı."
  return
 # Corrupt files remain on disk; writing the replacement is allowed only after the verified archive.
 var next_menu=warning_return_menu
 save_warning=false
 save_unavailable=false
 menu=next_menu
 if not save():
  menu="save_warning"
  save_warning=true
  save_unavailable=true
  save_reset_error="Arşiv tamamlandı fakat yeni kayıt yazılamadı."
  return
 save_source=""
 save_recovered=false
 save_reset_confirm=false
 save_reset_error=""
 warning_return_menu=""

func handle_back():
 if _inn.active:
  _inn.back()
  return
 if menu=="save_warning":
  if save_reset_confirm:cancel_new_record_confirmation()
  return
 if aim_id>=0:
  clear_aim()
  return
 clear_controls()
 if menu=="controls":
  menu="settings"
  return
 if menu=="settings":
  menu="pause"
  return
 if menu=="pause":
  menu=pause_return_menu
  return
 if menu in ["","intro","origin"]:
  pause_return_menu=menu
  menu="pause"
  pause_error=""
 elif menu=="specialization":close_specialization()
 elif menu=="oath":menu="" if oath_local else "journal"
 else:menu=""

func exit_game():
 # A damaged record without a usable backup remains untouched.
 if save_unavailable or save_warning or save():
  if game_audio!=null:game_audio.shutdown()
  get_tree().quit()
 else:
  if menu!="pause":
   pause_return_menu=menu
   menu="pause"

func _notification(what):
 if not is_node_ready():return
 if what in [NOTIFICATION_APPLICATION_PAUSED,NOTIFICATION_APPLICATION_FOCUS_OUT,NOTIFICATION_WM_WINDOW_FOCUS_OUT]:
  clear_controls()
  if _inn.active:_inn.cancel_touch()
 if game_audio!=null:
  if what in [NOTIFICATION_APPLICATION_PAUSED,NOTIFICATION_APPLICATION_FOCUS_OUT,NOTIFICATION_WM_WINDOW_FOCUS_OUT]:game_audio.suspend_app(true)
  elif what in [NOTIFICATION_APPLICATION_RESUMED,NOTIFICATION_APPLICATION_FOCUS_IN,NOTIFICATION_WM_WINDOW_FOCUS_IN]:game_audio.suspend_app(false)
 if what==NOTIFICATION_APPLICATION_PAUSED and not offline:save()
 elif what==NOTIFICATION_WM_GO_BACK_REQUEST:handle_back()
 elif what==NOTIFICATION_WM_CLOSE_REQUEST:exit_game()

func lifecycle_panel():
 return _hud_view.lifecycle_panel()

func lifecycle_tap(pos):
 if menu=="pause" and abs(pos.y-476)<=24 and abs(pos.x-576)<=165:
  settings_note=""
  menu="settings"
  return
 if menu=="pause" and save_unavailable and abs(pos.y-532)<=24 and abs(pos.x-576)<=230:
  begin_new_record_confirmation()
  return
 if menu=="save_warning" and save_unavailable:
  if save_reset_confirm and abs(pos.y-413)<=32:
   if abs(pos.x-402)<=153:confirm_new_record()
   elif abs(pos.x-750)<=153:cancel_new_record_confirmation()
   return
  if not save_reset_confirm and abs(pos.y-337)<=32 and abs(pos.x-576)<=230:
   begin_new_record_confirmation()
   return
 if abs(pos.y-413)>32:return
 if abs(pos.x-402)<=153:
  if menu=="save_warning":acknowledge_save_warning()
  else:handle_back()
 elif abs(pos.x-750)<=153:exit_game()

func audio_cue(key,priority=1):
 if game_audio==null or offline:return
 game_audio.play_cue(key,priority)

func sound(hz:int):
 # Retain legacy story/dialogue call sites; use cached authored cues, never allocate PCM per hit.
 var key="confirm"
 if hz==465:key=["sword","bow","frost"][clampi(role,0,2)]
 elif hz==130:key="damage"
 elif hz==610:key="dash"
 elif hz==770:key="heal"
 elif hz in [345,760,1050,129,520,260]:key="skill"
 elif hz>=910:key="loot"
 audio_cue(key,2 if key in ["damage","skill","loot"] else 1)

func tick_audio(dt):
 if game_audio==null or offline or not game_audio.enabled:return
 audio_poll-=dt
 if audio_poll<=0:
  audio_poll=0.32
  var b=clampi(biome(player),0,6)
  audio_ambience=GameAudio.AMBIENCE[b] if vault<0 else "vault"
  var town=player.distance_to(Vector2(1100,900))<535
  if not town and vault<0:
   for i in 7:
    if city_inside(i):
     town=true
     break
  var boss=false
  for e in foes+wild:
   if e.hp>0 and (e.id==12 or e.get("elite",false) or e.has("warden")) and player.distance_to(e.p)<550:
    boss=true
    break
  audio_track="boss" if boss else ("town" if town and vault<0 else "wild")
  if menu in ["origin","intro"]:audio_track="town"
 game_audio.update_context(audio_track,audio_ambience,menu in ["pause","settings","controls","save_warning"],minf(dt,0.1))

func footstep(moved,running):
 if game_audio==null or offline or moved<0.001 or dash>0:return
 foot_distance+=moved
 if foot_distance<(48.0 if running else 39.0):return
 foot_distance=0.0
 var name="stone" if vault>=0 else ["grass","grass","snow","marsh","grass","sand","stone"][clampi(biome(player),0,6)]
 audio_cue("step_"+name+str(foot_alternate),0)
 foot_alternate=1-foot_alternate

const AUDIO_ROWS=["master","music","ambient","effects"]
const AUDIO_LABELS=["Ana ses","Müzik","Ortam sesi","Ses efektleri"]
func controls_panel():
 return _hud_view.controls_panel()

func controls_tap(p):
 if abs(p.y-516)<=30 and abs(p.x-576)<=170:
  menu="settings"
  return
 if abs(p.x-765)>160:return
 var key=""
 var value
 if abs(p.y-203)<=32:
  key="control_size"
  var choices=[0,80,90,100]
  value=choices[(choices.find(control_preference(key,0))+1)%choices.size()]
 elif abs(p.y-282)<=32:
  key="control_opacity"
  var choices=[0,65,80,100]
  value=choices[(choices.find(control_preference(key,0))+1)%choices.size()]
 elif abs(p.y-361)<=32:
  key="left_handed"
  value=not left_handed()
 elif abs(p.y-425)<=27:
  key="performance_overlay"
  value=not bool(control_preference(key,false))
 else:return
 clear_controls()
 settings_note="Ayar kaydedildi." if game_audio.set_preference(key,value) else "Ayar kaydı yazılamadı."

func settings_panel():
 return _hud_view.settings_panel()

func settings_tap(p):
 if abs(p.y-94)<=23 and abs(p.x-910)<=105:
  menu="controls"
  settings_note=""
  return
 for i in AUDIO_ROWS.size():
  if abs(p.y-(140+51*i))>23:continue
  var key=AUDIO_ROWS[i]
  var value=int(game_audio.prefs[key])
  if abs(p.x-535)<=35:value-=10
  elif abs(p.x-882)<=35:value+=10
  elif p.x>=590 and p.x<=792:value=roundi((p.x-590)/202.0*100)
  else:return
  settings_note="Ayar kaydedildi." if game_audio.set_preference(key,value) else "Ayar kaydı yazılamadı."
  if game_audio.enabled:game_audio.play_cue("ui",1,true)
  return
 if abs(p.x-720)<=136:
  if abs(p.y-344)<=22:
   settings_note="Ayar kaydedildi." if game_audio.set_preference("vibration",not game_audio.prefs.vibration) else "Ayar kaydı yazılamadı."
   return
  if abs(p.y-395)<=22:
   reduced_fx=not reduced_fx
   s.reduced_fx=reduced_fx
   var ok=game_audio.set_preference("reduce_fx",reduced_fx)
   settings_note="Ayar kaydedildi." if ok and save() else "Ayar kaydı yazılamadı."
   return
  if abs(p.y-447)<=22:
   if pause_return_menu=="origin":
    settings_note="Sınıfını seçtikten sonra zorluk değişebilir."
    return
   if not at_rest():
    settings_note="Zorluk yalnız savaş dışında değişir."
    return
   s.difficulty=(clampi(int(s.get("difficulty",0)),0,2)+1)%3
   settings_note="Zorluk kaydedildi." if save() else "Zorluk kaydı yazılamadı."
   return
 if abs(p.y-545)>32:return
 if abs(p.x-382)<=172:
  menu="pause"
 elif abs(p.x-765)<=189:
  if offline or save_unavailable or save_warning or pause_return_menu=="origin":
   settings_note="Geçerli oyun kaydı olmadan yedek alınamaz."
  elif save() and SaveStore.copy_manual_backup():
   settings_note="Doğrulanmış manuel yedek oluşturuldu."
  else:
   settings_note="Yedek yazılamadı. Eski dosyalar korundu."

func say(m):
 msg=m
 life=2.65

func spawn(id,x,y,health,hunt_slot=-1):
 var m=roundi(health*(1+0.2*(s.round-1)))
 foes.append({"p":Vector2(x,y),"k":"enemy","id":id,"h":100 if id==12 else 34,"hp":m,"max":m,"wait":0.65,"warn":0.0,"hit":0.0,"turn":0,"fire":false,"aim":Vector2.ZERO,"lv":2 if id==12 else 1})
 if hunt_slot>=0:foes.back().hunt_slot=hunt_slot

func reset_enemies():
 foes.clear()
 shots.clear()
 loot.clear()
 if s.q==1:
  # The four hunt slots identify this round’s quest foes, including across death and relaunch.
  if 0 not in s.hunt_done:spawn(8,2165,885,63,0)
  if 1 not in s.hunt_done:spawn(8,2325,965,78,1)
  if 2 not in s.hunt_done:spawn(10,2420,820,48,2)
  if 3 not in s.hunt_done:spawn(10,2530,945,48,3)
 if s.q==3:spawn(12,2390,878,940)
 if s.q in [1,3]:
  var places=[Vector2(2030,962),Vector2(2280,811),Vector2(2480,1015)]
  # Restock for the next hunt/stage, never on death or reopening the same stage.
  for i in places.size():
   var key="quest_herb:%d:%d:%d"%[s.round,s.q,i]
   if not s.used.has(key):loot.append({"k":"herb","p":places[i],"h":22,"quest_key":key})

func closest():
 var e=null
 for a in foes+wild:
  if e==null or player.distance_to(a.p)<player.distance_to(e.p):e=a
 return e

func near():
 if vault>=0:
  if room_wave>room_stage and player.distance_to(room_center+Vector2(0,-185))<105:
   return {"k":"leave" if room_wave==3 else "advance","p":room_center+Vector2(0,-185)}
  if player.distance_to(room_center+Vector2(0,174))<105:return {"k":"leave","p":room_center+Vector2(0,174)}
  return null
 var case=_root_debt.nearest()
 if case!=null:return case
 var mentor=mentor_near()
 if mentor!=null:return mentor
 var obj=landmark_near()
 if obj!=null:return obj
 var stop=local_stop()
 if focus_raid>=0 and wave(focus_raid)==2 and player.distance_to(raid_point(focus_raid))<98:
  return {"k":"chest","id":focus_raid,"uid":"reward","p":raid_point(focus_raid)}
 var best=null
 var d=98.0
 for a in town+loot+resources()+travellers:
  var gap=a.p.distance_to(player)
  if gap<d:
   d=gap
   best=a
 if stop>=0 and player.distance_to(counter_pos(stop))<79 and (best==null or (d>47 and best.k!="chest")):
  return {"k":"trade","id":stop,"p":counter_pos(stop)}
 if player.distance_to(MILL)<310:
  var nearest=mini(65,int(player.distance_to(MILL)))
  var grain=-1
  for i in 6:
   var distance=player.distance_to(grain_pos(i))
   if distance<nearest and harvestable(i):
    nearest=ceili(distance)
    grain=i
  if grain>=0:return {"k":"wheat","p":grain_pos(grain),"i":grain}
  if player.distance_to(MILL)<99:return {"k":"mill","p":MILL}
 if s.q in [0,2,4] and d>23 and best!=null and best.k=="person":
  var objective=town[1 if s.q==2 else 0]
  if player.distance_to(objective.p)<98:return objective
 # Existing quests, services and nearby pickups always take priority.
 if best==null and _inn.available():return {"k":"inn","p":_inn.DOOR}
 return best

# The rescue is canonically completed once; later rounds are local defense watches.
func repeat_hunt():return s.round>1

func story_steps():return WATCH_STEPS if repeat_hunt() else STEPS

func story_hint():return (WATCH_HINTS if repeat_hunt() else HINTS)[s.q]

func goal():
 if vault>=0:return VAULT_NAMES[vault]
 if showcase:return "Antrenman   •   "+CLASSES[role]
 if map_mark!=Vector2.ZERO:
  var rel=map_mark-player
  if (map_mark.x-1780)*(player.x-1780)<0 and abs(player.x-river_x(player.y))>108:
   var bridge=nearest_bridge()
   if abs(bridge.y-player.y)>14:rel=bridge-player
  var arrow=("→" if rel.x>0 else "←") if abs(rel.x)>abs(rel.y) else ("↓" if rel.y>0 else "↑")
  return goal_name+" "+str(roundi(player.distance_to(map_mark)/32))+" m "+arrow
 if s.cargo>=0:return "Yük  •  Durak "+str(s.cargo)
 if s.q==5 and _root_debt.active():return _root_debt.goal()
 if s.q==5:return "Mühür "+str(s.marks.size())+"/6  •  Kamp "+str(s.cleared.size())+"/21"
 var titles=["Mina ile konuş","Koruya git","Boran'ı bul","Alageyiği bul","Mina'ya dön","Çan yeniden çalıyor"]
 if repeat_hunt():titles=["Mina'dan nöbeti al","Koru nöbeti","Boran'ı bul","Koru muhafızını bul","Nöbeti bildir","Nöbet tamam"]
 var title=titles[s.q]
 var dest=[town[0].p,Vector2(2250,900),town[1].p,Vector2(2390,900),town[0].p,player][s.q]
 if foes and foes[0].p.distance_to(player)<360 and player.x>1960:
  dest=foes[0].p
  title=(("Nöbet" if repeat_hunt() else "Av")+"  "+str(4-foes.size())+" / 4") if s.q==1 else ("Koru Muhafızı" if repeat_hunt() else "Alageyik")
  if dest.distance_to(player)<100:return title
 if (dest.x-1780)*(player.x-1780)<0 and abs(player.x-1780)>108:dest=nearest_bridge()
 var d=dest-player
 if d.length()<92:return title
 return title+"  "+(("→" if d.x>0 else "←") if abs(d.x)>abs(d.y) else ("↓" if d.y>0 else "↑"))

func interact(picked=null):
 var a=near() if picked==null else picked
 if not a:
  say(goal())
  return
 if a.k=="inn":
  _inn.enter()
  return
 if a.k=="root_case":
  _root_debt.interact(a)
  return
 if a.k=="mentor":
  if not at_rest() or cast>0:
   say("Önce savaşı veya balık avını bitir.")
   return
  target=Vector2.ZERO
  facing=player.direction_to(a.p)
  oath_local=true
  oath_city=a.city
  menu="oath"
  clear_aim()
  return
 if a.k=="advance":
  advance_room()
  return
 if a.k=="leave":
  leave_room()
  return
 if a.k in ["enter","look","rite"]:
  use_landmark(a)
  return
 facing=player.direction_to(a.p)
 target=Vector2.ZERO
 if a.k=="wheat":
  if not harvestable(a.i):return
  s.harvest[a.i]=rest_day
  s.grain+=1
  sound(645)
  say("Başak   •   %d demet   •   Değirmene götür"%s.grain)
  save()
  return
 if a.k=="mill":
  if s.grain>=3:
   s.grain-=3
   s.pot+=1
   s.bread_day=rest_day
   say("Değirmenciye 3 demet verdin   •   +1 iksir")
   sound(955)
   save()
  else:say("Tarladan üç demet topla   •   %d / 3"%s.grain)
  return
 if a.k=="trade":
  open_ledger(0)
  return
 if a.k=="person":menu="ada" if a.i==0 else "riza"
 elif a.has("uid"):
  gather(a)
 elif a.k=="herb":
  var key=a.get("quest_key","")
  if key!="" and s.used.has(key):return
  if key!="":s.used[key]=true
  s.leaf+=1
  loot.erase(a)
  say("Şifa otu +1")
  sound(820)
  save()
 else:
  menu="mina" if a.i==0 else "smith"

func choose(n):
 if menu=="root_debt":
  _root_debt.choose(n)
  return
 if menu in ["ada","riza"]:
  visitor_choice(n)
  return
 if menu=="camp":
  if n==1:
   hp=cap()
   if s.leaf>=2:
    s.leaf-=2
    s.pot+=1
    say("İksir hazır. Canın yenilendi.")
   else:say("Kamp ateşinde dinlendin.")
  elif s.ore>=3 and s.q in [1,2] and s.ore<5:
   say("Boran için iki göktaşını ayırdım.")
  elif s.ore>=3:
   s.ore-=3
   s.coin+=18
   say("Üç cevher sattın. +18 altın")
  else:say("Üç cevher gerekli.")
 elif menu=="mina":
  if n==2:
   if s.leaf>=2:
    s.leaf-=2
    s.pot+=1
    say("İksir +1")
   else:say("İki şifa otu gerekli")
  elif s.q==0 or s.q==5:
   if s.q==5:
    s.round+=1
    s.blade=0
    s.pot+=2
   s.q=1
   s.hunt_done=[]
   advance_training()
   reset_enemies()
   say("Köy nöbeti başladı • Dört tehdidi durdur." if repeat_hunt() else ("Portreden Kılıç, Avcı veya Ayaz yolunu seç." if s.paths.is_empty() else "Doğu köprüsünden geç ve dört yaratığı yen."))
  elif s.q==4:
   s.q=5
   s.rescued=true
   bell_echo=4.0
   s.coin+=80
   say("Köy nöbeti tamamlandı  •  +80 altın" if repeat_hunt() else "Çocuklar eve döndü  •  +80 altın")
   sound(934)
 elif menu=="smith":
  if s.q==2 and s.ore>=2:
   s.ore-=2
   s.blade=n
   s.q=3
   advance_training()
   reset_enemies()
   say("Boran nöbet için silahını hazırladı." if repeat_hunt() else "Boran öğretti. Ustalığını geliştir.")
  elif s.coin>=8:
   s.coin-=8
   s.pot+=1
   say("İksir +1")
  else:say("8 altın gerekli")
 elif menu=="loot":home()
 menu=""
 save()

func home():
 if vault>=0:leave_room()
 clear_aim()
 bolts.clear()
 delayed.clear()
 particles.clear()
 _combat.clear_visual()
 player=Vector2(1100,945)
 hp=cap()
 shots.clear()
 target=Vector2.ZERO
 dash=0
 swing=0
 inv=0
 camera.position=player-Vector2(0,18)
 save()

func hurt(d):
 return _combat.hurt(d)

func damage(e,d,school=-1,token=0,basic=false,direction=Vector2.ZERO):
 return _combat.damage(e, d, school, token, basic, direction)

# Optional teaching cues for a new character; never gate combat, loot or travel.
func onboarding_complete(step,write_now=true):
 if s.get("onboarding",4)!=step:return
 s.onboarding=step+1
 if write_now:save()

func action(i):
 return _combat.action(i)

func move_field(e,delta):
 return _combat.move_field(e, delta)

# V21 · Kök Labirenti keeper only. Retain the original species id, HP and reward contract.
func root_keeper(e):
 return vault==1 and room_stage==2 and e.get("vault",-1)==1 and e.get("elite",false)

func root_fan_angle(index,count):
 return (index-(count-1)*0.5)*1.52/(count-1)

func root_sprite(e):
 var direction=e.p.direction_to(e.aim if e.warn>0 else player)
 if direction==Vector2.ZERO:direction=Vector2.DOWN
 var side=1 if direction.x>=0 else 3
 var heading=side if absf(direction.x)>absf(direction.y) else (0 if direction.y>=0 else 2)
 var phase="idle"
 if e.warn>0:phase="fan" if e.fire else "slam"
 elif e.get("moving",false):phase="walk"+str(1+posmod(int(e.get("gait",0.0)),2))
 return "rootKeeper%d_%s"%[heading,phase]

func root_warning_range(e,v:Vector2)->float:
 # Canonical keeper is a champion with raid marker; existing shot lifetime is 2.4s.
 var speed=240.0 if e.has("raid") or e.has("roam") or e.has("warden") else 185.0
 var distance=speed*2.4
 var stop=projectile_barrier(e.p,e.p+v*distance)
 return distance*minf(stop,1.0)

func root_warning(e):
 if not e.fire:
  var key="rootWarning"+str(int(e.radius==83))
  if art_manual_v27:
   # Existing .84s windup, visual-only phase. Never interpolate actual radius.
   var phase=clampi(2-floori(e.warn/0.28),0,2)
   var candidate="v27RootWarning%d_%d"%[int(e.radius==83),phase]
   if ResourceLoader.exists("res://art/"+candidate+".png"):key=candidate
  put(key,e.aim+Vector2(0,e.radius),e.radius*2,false,e.radius*2)
  return
 # Distinct directional thorn lanes, locked exactly to the actual release angle.
 # Keeper uses existing champion projectile speed/lifetime (240 * 2.4 in this room).
 # Show near contact strongly, sparse distant marks only until the first real barrier.
 var count=int(e.get("root_shot_count",5))
 var heading=e.p.direction_to(e.aim)
 if heading==Vector2.ZERO:heading=Vector2.DOWN
 var hot=e.warn<0.28
 for k in count:
  var v=heading.rotated(root_fan_angle(k,count))
  var distance=root_warning_range(e,v)
  var step=30
  while step<floori(distance)-(7 if art_manual_v27 else 4):
   var p=e.p+v*step
   var near=step<176
   if art_manual_v27:
    # Bright directional lane core plus dark contact edge, clipped to actual ray.
    # Preserve the old near/far spacing and reduce-FX behavior.
    var diameter=8 if near else 6
    if not reduced_fx or near:bar(p-Vector2(diameter/2,diameter/2),diameter,diameter,"341f29")
    var core=4 if near else 2
    bar(p-Vector2(core/2,core/2),core,core,"ffe1a1" if hot else ("ff8f64" if near else "f06d53"))
    if near and not reduced_fx and step>=66:
     var cross=v.orthogonal()
     for side in [-1,1]:bar(p-v*5+cross*side*4-Vector2(1,1),2,2,"ffbb76" if hot else "e27255")
    step+=18 if near else (38 if reduced_fx else 28)
    continue
   if not reduced_fx or near:
    bar(p-Vector2(2,2),6 if near else 4,6 if near else 4,"502b32")
   bar(p-Vector2(1,1),4 if near else 2,4 if near else 2,"ffb56e" if hot or near else "cb7556")
   # Small angular tips point along the actual thorn travel, unmistakably not an area ring.
   if near and (step%2==0) and not reduced_fx:
    var cross=v.orthogonal()
    for side in [-1,1]:bar(p-v*6+cross*side*4,2,2,"e2b17b")
   step+=18 if near else (38 if reduced_fx else 28)

func fight(dt):
 return _combat.fight(dt)

func game(dt,v,attacking):
 if _inn.active:return _inn.step(dt)
 return _combat.game(dt, v, attacking)

# V22A extends the approved actor scale and contour globally. The compatibility
# predicate still serves actor rendering only; pilot environment art stays separate.
const PILOT_BRIDGE_APPROACH=Rect2(1570,740,640,320)
# V23 visual opt-in is based on the actual object's world anchor, not the
# current player biome. Other cities keep their V22-D art and cache keys.
func art_v23_at(p):
 if not art_pipeline_v23:return false
 if _inn.active:return true
 if vault>=0:return vault==1
 return (pilot_world_area(p)
  or (PILOT_VILLAGE.grow(180).has_point(p) and biome(p)==0)
  or (PILOT_FOREST.grow(180).has_point(p) and biome(p)==1)
  or PILOT_BRIDGE_APPROACH.grow(160).has_point(p))

# Tall crowns at the southern edge of the inn frame project into the village
# even when their feet are outside its initial art rectangle. Trace verified
# same-biome crown anchors through y1696; local margin is crown-only.
func art_v23_asset_at(key:String,p:Vector2)->bool:
 if art_v23_at(p):return true
 return art_pipeline_v23 and vault<0 and key.begins_with("crown") and PILOT_VILLAGE.grow(410).has_point(p) and biome(p)==0

func art_v23_night_tier(p:Vector2)->int:
 if not art_v23_at(p) or vault>=0 or _inn.active:return 0
 return clampi(roundi(night*4.0),0,4)

# Names in the interaction layer remain fixed; ambient name plates calm down
# close to the actor and fade at the edge of the local read range.
func v23_npc_label(message:String,label_p:Vector2,anchor:Vector2,limit:float=170.0):
 if not art_v23_at(anchor):
  label_at(message,label_p)
  return
 var distance=player.distance_to(anchor)
 if distance>limit or distance<30.0 or not visible_tag(anchor):return
 var alpha=0.58 if distance<65.0 or distance>limit-32.0 else 0.85
 label_at(message,label_p,alpha)


func c_character_pilot(_p:Vector2)->bool:
 return true

func c_actor_height(a)->int:
 match a.k:
  "hero","mentor":return 52
  "npc","person","citizen":return clampi(grid_size(float(a.h)*1.30),48,52)
  "child":return 34
  "road":
   if a.part in ["keeper","vendor","carrier"]:return clampi(grid_size(float(a.h)*1.30),48,52)
  "enemy":
   # The original root keeper is authored at 56×41 native; labels and shadows
   # must follow its actual 82px image, not the 65px boss placeholder field.
   if root_keeper(a):return 102 if art_manual_v27 else 82
   return int(a.h) if a.h>=65 else grid_size(float(a.h)*1.23)
 return int(a.h)

func c_hero_height()->int:
 return 52

func c_actor_put(key,p:Vector2,h:int,flip=false):
 # Enhance existing licensed/original identity on the native two-screen-pixel grid.
 # Pixel-cluster edge light is restricted to the upper/left edge; no blur, detached halo or new geometry.
 if not c_character_pilot(p):
  put(key,p,h,flip)
  return
 var source=tex(key)
 var width=grid_size(roundi(h*source.get_width()/float(source.get_height())))
 var height=grid_size(h)
 var pilot=art_v23_at(p)
 var night_tier=art_v23_night_tier(p)
 var token="c_actor_"+key+"_"+str(width)+"_"+str(height)+"_"+str(flip)+("_v23n"+str(night_tier) if pilot else "")
 if not pixel_art.has(token):
  var sprite=baked(key,source,width,height,pilot).get_image()
  var original=sprite.get_data()
  var out=original.duplicate()
  var size=sprite.get_size()
  for y in range(size.y):
   for x in range(size.x):
    var i=(y*size.x+x)*4
    if original[i+3]==0:continue
    var edge_up=y==0 or original[i-size.x*4+3]==0
    var edge_side=(x==size.x-1 or original[i+7]==0) if flip else (x==0 or original[i-1]==0)
    var light=maxi(original[i],maxi(original[i+1],original[i+2]))
    if pilot:
     var gain=0
     if light>=58 and light<218:gain=night_tier*5
     if edge_up or edge_side:
      if light<175:gain+=24 if edge_up else 16
      if light>=48 and light<208:gain+=night_tier*(7 if edge_up else 4)
     for channel in 3:out[i+channel]=clampi(original[i+channel]+gain,0,255)
    elif edge_up or edge_side:
     if light<175:
      for channel in 3:out[i+channel]=clampi(roundi((original[i+channel]+(24 if edge_up else 16))/8.0)*8,0,255)
  if pilot:out=_art_pilot.remap(out,size.x,size.y,key,false)
  pixel_art[token]=ImageTexture.create_from_image(Image.create_from_data(size.x,size.y,false,Image.FORMAT_RGBA8,out))
 put(pixel_art[token],p,height,flip,width)

# V21 pilot: a cached one-cell contour outside the native sprite, plus a restrained
# interior value lift. The original pose, equipment colours, hand, feet and world pivot stay fixed.
func v21_actor_put(key,p:Vector2,h:int,flip=false,hero_cloth=false):
 if not c_character_pilot(p):
  c_actor_put(key,p,h,flip)
  return
 var source=tex(key)
 var width=grid_size(roundi(h*source.get_width()/float(source.get_height())))
 var height=grid_size(h)
 var pilot=art_v23_at(p)
 var night_tier=art_v23_night_tier(p)
 var local_cloth=art_manual_v26 and pilot and hero_cloth
 var token="v21_actor_"+key+"_"+str(width)+"_"+str(height)+"_"+str(flip)+("_v23n"+str(night_tier) if pilot else "")+("_v26cloth"+str(role) if local_cloth else "")+("_v27archer" if art_manual_v27 and pilot and hero_cloth and role==1 else "")
 if not pixel_art.has(token):
  var sprite=baked(key,source,width,height,pilot).get_image()
  var original=sprite.get_data()
  var size=sprite.get_size()
  var padded=size+Vector2i(2,1)
  var out=PackedByteArray()
  out.resize(padded.x*padded.y*4)
  # One native = two final pixels. No bottom padding: contact point is unchanged.
  for y in range(padded.y):
   for x in range(padded.x):
    var sx=x-1
    var sy=y-1
    var i=(sy*size.x+sx)*4
    var j=(y*padded.x+x)*4
    var inside=sx>=0 and sx<size.x and sy>=0 and sy<size.y
    if inside and original[i+3]>0:
     var edge_up=sy==0 or original[i-size.x*4+3]==0
     var edge_lit=(sx==size.x-1 or original[i+7]==0) if flip else (sx==0 or original[i-1]==0)
     var hi=maxi(original[i],maxi(original[i+1],original[i+2]))
     var lo=mini(original[i],mini(original[i+1],original[i+2]))
     var gain=12 if hi>=96 and hi<224 and hi-lo>=48 else 0
     if hi>=40 and hi<208:
      if edge_up:gain+=24
      elif edge_lit:gain+=16
     # Night: lift readable interior selectively and add a pixel rim, before
     # the inherited night tint. No second actor draw above occluders.
     if pilot and hi>=58 and hi<218:gain+=night_tier*6
     if pilot and hi>=48 and hi<208 and (edge_up or edge_lit):gain+=night_tier*(7 if edge_up else 4)
     # Lift only local bright surfaces; shadows and class hues remain readable.
     for channel in 3:
      out[j+channel]=clampi(original[i+channel]+mini(gain,255-hi),0,255) if pilot else clampi(roundi((original[i+channel]+mini(gain,255-hi))/8.0)*8,0,255)
     out[j+3]=255
     continue
    # A sharp cardinal outline follows the opaque silhouette. No disconnected glow.
    for neighbor in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
     var nx=sx+neighbor.x
     var ny=sy+neighbor.y
     if nx<0 or nx>=size.x or ny<0 or ny>=size.y:continue
     if original[(ny*size.x+nx)*4+3]>0:
      out[j]=33 if pilot else 24
      out[j+1]=29 if pilot else 24
      out[j+2]=28 if pilot else 32
      out[j+3]=255
      break
  if pilot:out=_art_pilot.remap(out,padded.x,padded.y,key,false)
  if local_cloth:out=v26_hero_cloth(out,padded.x,padded.y,flip)
  if art_manual_v27 and pilot and hero_cloth and role==1:out=v27_archer_trim(out,padded.x,padded.y,flip)
  pixel_art[token]=ImageTexture.create_from_image(Image.create_from_data(padded.x,padded.y,false,Image.FORMAT_RGBA8,out))
 put(pixel_art[token],p,height+GRID,flip,width+GRID*2)

# A one-native-pixel fabric seam cue, only on existing class-colored torso cloth.
# Preserve authored pose/armor accents, hair, face, boots, alpha and foot pivot.
func v26_hero_cloth(data:PackedByteArray,w:int,h:int,flip:bool)->PackedByteArray:
 var ramp_start=30 if role==0 else (15 if role==1 else 25)
 var palette=_art_pilot.rgb
 var source=data.duplicate()
 for y in range(maxi(1,ceili(h*0.42)),mini(h-1,floori(h*0.76))):
  for x in range(1,w-1):
   var j=(y*w+x)*4
   if source[j+3]!=255:continue
   var slope=-1
   for n in range(ramp_start+1,ramp_start+3):
    var c:Color=palette[n]
    if source[j]==c.r8 and source[j+1]==c.g8 and source[j+2]==c.b8:slope=n;break
   if slope<0:continue
   var below=j+w*4
   var lit=j+(4 if flip else -4)
   if source[below+3]!=255 or source[lit+3]!=255:continue
   var above=j-w*4
   var current:Color=palette[slope]
   var darker:Color=palette[slope-1]
   var brighter:Color=palette[slope+1]
   var low_same=source[below]==current.r8 and source[below+1]==current.g8 and source[below+2]==current.b8
   var side_same=source[lit]==current.r8 and source[lit+1]==current.g8 and source[lit+2]==current.b8
   var low_dark=source[below]==darker.r8 and source[below+1]==darker.g8 and source[below+2]==darker.b8
   var side_dark=source[lit]==darker.r8 and source[lit+1]==darker.g8 and source[lit+2]==darker.b8
   var above_bright=source[above+3]==255 and source[above]==brighter.r8 and source[above+1]==brighter.g8 and source[above+2]==brighter.b8
   if not (low_dark and side_same or side_dark and low_same or above_bright and side_same or (role==1 and (low_dark or side_dark or above_bright))):continue
   var next:Color=palette[slope+1]
   data[j]=next.r8;data[j+1]=next.g8;data[j+2]=next.b8
 return data

# Warm leather trim on the existing green shoulder boundary, retaining green identity.
func v27_archer_trim(data:PackedByteArray,w:int,h:int,flip:bool)->PackedByteArray:
 var old=data.duplicate()
 for y in range(maxi(1,roundi(h*0.36)),mini(h-1,roundi(h*0.62))):
  for x in range(1,w-1):
   var i=(y*w+x)*4
   if old[i+3]!=255 or old[i+1]<old[i]+14 or old[i+1]<old[i+2]+16:continue
   var side=i+(4 if flip else -4)
   var above=i-w*4
   if old[above+3]==0 or old[side+3]==0:continue
   if old[above+1]>=old[above]+12 and old[side+1]>=old[side]+12:continue
   var c=Color("e0b36b") if old[i+1]>=115 else Color("a27d49")
   data[i]=c.r8;data[i+1]=c.g8;data[i+2]=c.b8
 return data

func v211_gait_key()->String:
 var direction="b" if facing.y<0 else "f"
 if absf(facing.x)>=absf(facing.y):direction="s"
 var mode="Run" if sprint and swing<=0 and dash<=0 and aim_id<0 else "Walk"
 var frame_id=clampi(int(gait_phase*8.0),0,7)
 return "hero"+mode+str(role)+"_"+direction+str(frame_id)

func hero_draw():
 var id=int(step_time)%4
 var left=facing.x<0
 var vertical=abs(facing.y)>abs(facing.x)
 var key="a0"
 var flip=false
 if vertical:
  key="w"+str((4 if facing.y<0 else 0)+(id if moving else 0))
 else:
  flip=left
  if moving:key="a"+str([1,2,3,2][id])
 if swing>0 and not vertical:
  key="a"+str(4+clampi(int((0.32-swing)*12.5),0,3))
  flip=left
 if pose>0 and not vertical:
  key="a"+str(4+clampi(int((0.35-pose)*11.4),0,3))
  flip=left
 if role==0 and swing>0.05 and swing<0.23:
  var pilot_shift=8 if c_character_pilot(player) else 0
  put(("upcut" if facing.y<0 else "downcut") if vertical else "slash",player+facing*13+Vector2(0,23-pilot_shift),84,left and not vertical)
 if aim_id>=0 and swing<=0 and not vertical and not moving:
  key="a4"
  flip=left
 if role>0:
  var frame_id=0 if facing.y>=0 else 2
  if moving:frame_id+=id%2
  if not vertical:frame_id=(4+id%2) if moving else 0
  if swing>0 or pose>0 or aim_id>=0:
   frame_id=6 if aim_id>=0 or swing>0.16 or pose>0.17 else 7
  key="hero"+str((role-1)*8+frame_id)
  flip=left
 # Original front/rear weapon poses: prep -> delivery -> recovery. The
 # artwork uses a common 160x128 canvas, foot pivot x80,y128. No change to hit timing.
 var directional_attack=vertical and (swing>0 or pose>0 or aim_id>=0)
 var attack_frame=0
 var attack_back=facing.y<0
 if directional_attack:
  if aim_id<0:
   var remaining=pose if pose>0 else swing
   attack_frame=0 if remaining>(0.25 if pose>0 else 0.24) else (1 if remaining>0.085 else 2)
  key="heroAttack"+str(role)+("_b" if attack_back else "_f")+str(attack_frame)
  flip=false
 # Locomotion only: aim, skill, attack and dash retain their original pose and timing.
 if moving and swing<=0 and pose<=0 and aim_id<0 and dash<=0:
  key=v211_gait_key()
  flip=left and not vertical
 if inv<=0 or int(t*18)%3!=0:v21_actor_put(dressed(key),player,c_hero_height()+(2 if key=="a4" else 0),flip,true)
 if (swing>0 or pose>0 or aim_id>=0) and inv<=0:
  var channel=family(1 if aim_button==2 else 2) if aim_id>=0 else (cast_school if pose>0 else role)
  var hand=player+facing*(20 if c_character_pilot(player) else 14)-Vector2(0,24 if c_character_pilot(player) else 16)
  var side=facing.orthogonal()
  # Map the native authored hand/gem to world scale, independent of collision.
  # Horizontal originals and cross-school effect behavior stay intact.
  if directional_attack:
   var hand_pixels=[
    [[Vector2(105,53),Vector2(105,82),Vector2(103,86)],[Vector2(112,55),Vector2(113,42),Vector2(113,73)]],
    [[Vector2(101,77),Vector2(96,77),Vector2(102,82)],[Vector2(94,55),Vector2(98,42),Vector2(104,65)]],
    [[Vector2(104,60),Vector2(99,85),Vector2(106,74)],[Vector2(110,64),Vector2(112,47),Vector2(111,67)]]
   ]
   var gem_pixels=[[Vector2(108,35),Vector2(104,107),Vector2(115,56)],[Vector2(116,25),Vector2(121,12),Vector2(126,43)]]
   var socket:Vector2=gem_pixels[int(attack_back)][attack_frame] if role==2 and channel==2 else hand_pixels[role][int(attack_back)][attack_frame]
   hand=player+(socket-Vector2(80,128))*float(c_hero_height())/128.0
  if channel==1 and directional_attack and role==1:
   # The bow, string, draw grip and arrow are already illustrated in the pose;
   # a small charge glint replaces the old duplicated procedural side-bow.
   if aim_id>=0 and charge>0.3:
    bar(hand-Vector2(1,1),4,4,"ddfff7")
  elif channel==1:
   var draw=clampf((swing-0.14)*5.0+charge,0.0,1.0)
   for j in range(-11,12):
    var f=j/11.0
    bar(hand+side*j*2+facing*(10-15*f*f),4,3,"6cfdca")
    bar(hand+side*j*2-facing*(5+draw*11*(1-absf(f))),2,2,"ddfff7")
   put("shaft"+str(posmod(roundi(facing.angle()*16/TAU),16)),hand+Vector2(0,19)-facing*draw*5,38)
  elif channel==2:
   # Keep the authored vertical staff gem readable, not a full-body glow.
   if art_manual_v27 and art_v23_at(player):
    var phase=roundi(t*12)%3
    var r=5+phase*2
    for j in 8:
     var offset=Vector2.from_angle(j*TAU/8)*r
     bar(hand+offset-Vector2(1,1),2,2,"2b83b8" if j%2 else "79d8ea")
    for j in (2 if reduced_fx else 4):
     bar(hand+Vector2.from_angle(t*8+j*TAU/4)*(r+4),2,2,"c6f3ef")
    bar(hand-Vector2(2,2),4,4,"6bdaf2")
    bar(hand-Vector2(1,1),2,2,"eefdf2")
   elif directional_attack and role==2:
    put("blue",hand+Vector2(0,11),22)
    for j in 4:
     bar(hand+Vector2.from_angle(t*9+j*TAU/4)*7,2,2,"90e7ff")
   else:
    put("blue",hand+Vector2(0,19),38)
    for j in 5:
     bar(hand+Vector2.from_angle(t*9+j*TAU/5)*11,4,4,"90e7ff")
 if dash>0:put("blue",player-facing*13+Vector2(0,7),49)
 hero_health_visible=true
 hero_health_anchor=player

# V21.2: original native-pixel settlement paving, not a new collision layer.
# Culling uses the view rather than player biome; no pop at biome transitions.
func draw_city_roads():
 for i in 7:
  var p=CITIES[i]
  if absf(camera.position.x-p.x)<view_size.x*0.5+680 and absf(camera.position.y-p.y)<view_size.y*0.5+500:
   put("cityRoad"+str(i),p+Vector2(0,500),1000,false,1360)
 for patch in [
  ["cityRoadStarterNorth",Vector2(1134,644),Vector2(300,232)],
  ["cityRoadStarterSouth",Vector2(1108,1328),Vector2(200,264)]
 ]:
  var p:Vector2=patch[1]
  var size:Vector2=patch[2]
  if absf(camera.position.x-p.x)<view_size.x*0.5+size.x*0.5 and absf(camera.position.y-p.y)<view_size.y*0.5+size.y*0.5:
   put(patch[0],p+Vector2(0,size.y*0.5),int(size.y),false,int(size.x))

# One source-pose selector used by living actor, hit flash and collapse effect.
func enemy_visual(a):
 var h=c_actor_height(a)
 var bat=a.id==10
 var boss=a.id==12
 var key="a"+str(a.id+(int(a.warn>0) if boss else int(t*(9 if bat else 4))%2))
 var flip=a.p.x>player.x if boss else a.p.x<player.x
 if root_keeper(a):
  key=root_sprite(a)
  if art_manual_v26:
   var candidate="v26Keeper"+key.trim_prefix("rootKeeper")
   if ResourceLoader.exists("res://art/"+candidate+".png") and tex(candidate).get_size()==Vector2(56,41):key=candidate
  flip=false
 elif a.has("warden") or a.has("roam") or a.has("raid"):
  var skin="mob" if a.id>=29 else "beast"
  var stride=posmod(int(a.get("gait",0.0)),2) if a.get("moving",false) else 0
  key=skin+str(a.id-(29 if a.id>=29 else 20)+(2 if a.warn>0 else stride))
  flip=not a.get("left",player.x<a.p.x)
 var source=tex(key)
 var width=(140 if art_manual_v27 else 112) if root_keeper(a) else grid_size(roundi(h*source.get_width()/float(source.get_height())))
 return {"key":key,"h":grid_size(h),"w":width,"flip":flip}

# Local boss labels only: when the larger sprite approaches the top HUD,
# move its title/HP together to the adjacent safe lane, not over the horns.
func v27_keeper_tag(pos:Vector2,h:int,w:int,title:String)->Vector2:
 var normal=pos-Vector2(0,h+30)
 var safe_top=frame_origin.y+ui_screen(Vector2(0,96),"center").y
 if normal.y>=safe_top:return normal
 var title_width=0.0
 for ch in title:title_width+=widths.get(ch,6)
 var half_width=title_width*0.5+6
 var mid=frame_origin.x+frame_size.x*0.5
 var dx=(float(w)*0.5+half_width+14.0)*(1.0 if pos.x<=mid else -1.0)
 var x=clampf(pos.x+dx,frame_origin.x+safe_rect.position.x+half_width+10,frame_origin.x+safe_rect.end.x-half_width-10)
 var y=maxf(safe_top+18.0,pos.y-h+20.0)
 var left_panel_right=frame_origin.x+ui_screen(Vector2(310,0),"left").x
 if x-half_width<left_panel_right:y=maxf(y,frame_origin.y+ui_screen(Vector2(0,164),"left").y)
 return Vector2(x,y)

func v23_enemy_orb():
 if not cache.has("v23EnemyOrb"):
  var im=Image.create_empty(14,14,false,Image.FORMAT_RGBA8)
  for y in 14:
   for x in 14:
    var d=absf(x-6.5)+absf(y-6.5)
    if d<=7.0:
     im.set_pixel(x,y,Color("6e413b" if d>5.0 else ("d4b477" if d>2.0 else "ffce60")))
  im.fill_rect(Rect2i(5,5,2,2),Color("ede0a0"))
  cache["v23EnemyOrb"]=ImageTexture.create_from_image(im)
 return cache["v23EnemyOrb"]

func display():
 if _inn.active:
  _inn.draw()
  return
 sync_menu()
 hero_health_visible=false
 begin_frame(Rect2(Vector2(-12000,-9600),Vector2(28800,19200)) if vault<0 else Rect2())
 if menu=="origin":
  in_world=false
  set_ui_anchor()
  draw_origin()
  end_ui()
  finish_frame()
  return
 if vault>=0:room_floor()
 else:
  ground()
  draw_city_roads()
  if absf(camera.position.x-915)<view_size.x*0.5+150 and absf(camera.position.y-1100)<view_size.y*0.5+130:
   put("innApproach",Vector2(915,1230),260,false,320)
  field_floor()
 paint_aim()
 pilot_occlusion_targets.clear()
 if vault<0 and (pilot_world_area(player) or art_v23_at(player)):
  for e in foes+wild:
   if e.p.distance_squared_to(player)<324000 and (pilot_world_area(e.p) or art_v23_at(e.p)):
    pilot_occlusion_targets.append(e.p)
 var actors=[{"k":"hero","p":player,"h":36}]
 if vault>=0:
  actors.append_array(wild)
  for pivot in room_pillars():
   actors.append({"k":"vaultpillar","p":room_center+pivot,"h":140})
 else:
  realm_actors(actors)
  oath_actors(actors)
  if menu=="intro":
   actors.clear()
   if story_time>=10:actors.append({"k":"hero","p":DAWN,"h":36})
  children(actors)
  for a in bridges:
   if a.distance_to(camera.position)<860+(view_size.x-DESIGN_SIZE.x)*0.5:actors.append({"k":"rail","p":a+Vector2(0,22),"h":1})
  for a in props:
   if abs(a.p.x-camera.position.x)<view_size.x*0.5+161 and abs(a.p.y-camera.position.y)<view_size.y*0.5+253:
    if a.get("station",-1)==-3 and a.get("outpost",-1) in s.cleared:
     actors.append({"k":"fort"+str([3,2,0,5,3,6,8][biome(a.p)]),"p":a.p,"h":151})
    else:actors.append(a)
  road_actors(actors)
  actors.append_array(town+critters+foes+loot+wild+resources())
  raid_draw(actors)
  life_actors(actors)
  _root_debt.add_actors(actors)
 actors.append_array(_combat.active_falls())
 max_visible=maxi(max_visible,actors.size())
 actors.sort_custom(func(a,b):return a.p.y<b.p.y)
 if vault<0:light_pools(actors)
 for a in actors:
  if a.k=="rail":continue
  var visual_h=c_actor_height(a)
  var w=int(visual_h*1.28)
  var d=int(visual_h*0.28)
  if a.k=="tree4":w=28
  if art_v23_asset_at(a.k,a.p) and (visual_h>70 or a.k in ["hero","npc","enemy","person","citizen","mentor","child","pet","animal","fallen"] or (a.k=="road" and a.part in ["keeper","vendor","carrier"])):
   var contact_w=grid_size(clampf(visual_h*0.72,18,128))
   var contact_h=grid_size(clampf(visual_h*0.21,6,40))
   # Upper-left key light: a single down-right cast plus localized foot contact.
   var cast_w=grid_size(clampf(visual_h*0.94,22,178))
   var cast_h=grid_size(clampf(visual_h*0.27,8,50))
   put("shade",a.p+Vector2(visual_h*0.19,visual_h*0.05+cast_h*0.5),cast_h,false,cast_w)
   put("shade",a.p+Vector2(0,contact_h*0.5),contact_h,false,contact_w)
   continue
  put("shade",a.p+Vector2(0,d/2),d,false,w)
  if visual_h>70:
   put("shade",a.p+Vector2(int(visual_h*0.21*cos(hour*TAU/24+1.57)),9),d+26,false,w)
  elif a.k in ["hero","npc","enemy","person","citizen","mentor","child"] or (a.k=="road" and a.part in ["keeper","vendor","carrier"]):
   put("shade",a.p+Vector2(0,5),grid_size(clampf(visual_h*0.30,10,20)),false,grid_size(clampf(visual_h*0.81,26,60)))
 for e in foes+wild:
  if e.warn>0:
   if root_keeper(e):root_warning(e)
   else:put("danger",e.aim+Vector2(0,e.radius*0.76),int(e.radius*1.52),false,e.radius*2)
  if root_keeper(e) and e.get("root_burst",0.0)>0.0:
   var radius=int(e.root_burst_radius)
   put("rootBurst"+str(int(radius==83)),e.root_burst_at+Vector2(0,radius),radius*2,false,radius*2)
 if pulse>0:
  var r=30+int((0.46-pulse)*20)*27
  put("wave",player+Vector2(0,r*0.38),int(r*0.76),false,r)
 for a in actors:
  if a.k=="hero":
   var actual=player
   player=a.p
   hero_draw()
   player=actual
  elif a.k=="vaultpillar":put("vaultPillar"+str(vault),a.p+Vector2(0,-8),140)
  elif a.k=="root_case":_root_debt.paint(a)
  elif a.k=="mentor":paint_master(a)
  elif a.k=="npc" and c_character_pilot(a.p):
   var h=c_actor_height(a)
   var id=8+a.i*4+(int(t*7)%4 if a.walk else 0)
   c_actor_put("w"+str(id),a.p,h,a.side)
   if visible_tag(a.p):v23_npc_label("Mina" if not a.i else "Boran",a.p-Vector2(0,h+16),a.p)
  elif a.k=="citizen":draw_citizen(a)
  elif a.k=="road":paint_road(a)
  elif a.k in ["person","animal"]:draw_life(a)
  elif a.k=="child":
   var child_h=c_actor_height(a)
   c_actor_put("life"+str(8+4*a.i+int(t*9+a.i)%4),a.p,child_h,a.left)
   if menu=="intro":
    put("sun",a.p+Vector2(0,8),42)
    c_actor_put("life"+str(8+4*a.i+int(t*9+a.i)%4),a.p,child_h,a.left)
    label_at(["Efe","Lale"][a.i],a.p+Vector2(0,20) if a.i==1 else a.p-Vector2(0,child_h+17))
   elif player.distance_to(a.p)<156:v23_npc_label(["Efe","Lale"][a.i],a.p-Vector2(0,child_h+13),a.p,156.0)
  elif a.k=="rail":put(tex("railV23" if art_v23_at(a.p) and cache.has("railV23") else "rail"),a.p+Vector2(0,38),120,false,267)
  elif a.k=="fish":
   put("wave",a.p-Vector2(0,29),17,false,43)
   label_at("Balık tut",a.p-Vector2(0,57))
  elif a.k=="camp":put("pet"+str(12+int(t*9)%4),a.p,23)
  elif a.k=="drop":draw_drop(a)
  elif a.k=="chest":
   put("sun",a.p,84)
   put("war4",a.p,48)
  elif a.k=="rock":put("i6",a.p,23)
  elif a.k=="herb":put("i7",a.p,22)
  elif a.k=="fallen":_combat.paint_fall(a)
  elif a.k=="enemy":
   var visual=enemy_visual(a)
   var visual_h=int(visual.h)
   var pos:Vector2=a.p-Vector2(0,16+sin(t*8)*4 if a.id==10 else 0)
   var body=pos+_combat.hit_offset(a)
   if root_keeper(a):
    if visual.key.begins_with("v26Keeper"):put(tex(visual.key),body,visual_h,false,visual.w)
    else:put(visual.key,body,visual_h,false,visual.w)
   elif vault==1 and a.get("elite",false):c_actor_put(visual.key,body,visual_h,visual.flip)
   else:v21_actor_put(visual.key,body,visual_h,visual.flip)
   _combat.flash_enemy(a,visual,body)
   if a.get("stun",0)>0:put("bolt"+str(role),body-Vector2(0,visual_h-5),29)
   if a.has("warden"):label_at(["Kırağı Dişi","Yosun Sırt","Köz Kuyruk"][int((a.id-20)/3)],pos-Vector2(0,visual_h+29))
   var bar_anchor=pos-Vector2(0,visual_h+13)
   if a.get("elite",false):
    var title=VAULT_KEEPERS[vault] if a.has("vault") else "Lider"
    title+="  •  Sv. "+str(a.lv)
    var tag=pos-Vector2(0,visual_h+30)
    if art_manual_v27 and root_keeper(a):
     tag=v27_keeper_tag(pos,visual_h,int(visual.w),title)
     bar_anchor=tag+Vector2(0,17)
    label_at(title,tag)
   var health_w=grid_size(clampf(visual_h*0.91,36,72))
   var xy=bar_anchor-Vector2(health_w*0.5,0)
   bar(xy,health_w,8,"21182a")
   var filled=clampi(roundi((health_w-4)*clampf(float(a.hp)/a.max,0,1)/2.0)*2,0,health_w-4)
   if filled>0:bar(xy+Vector2(2,2),filled,4,"ea524b")
   if a.has("lv") and not a.get("elite",false) and not a.has("warden") and player.distance_to(a.p)<265:_combat.paint_level_badge(a.lv,xy+Vector2(health_w+2,-3))
  else:surroundings(a)
 if vault<0 and menu!="intro":_inn.exterior_draw()
 draw_fx()
 for a in effects:
  if a.size()<4:label_at(a[1],a[0]-Vector2(0,78-a[2]*43))
 for sh in shots:
  if sh.size()>4 and sh[4]=="root":
   var heading=posmod(roundi(sh[1].angle()*16/TAU),16)
   put("rootNeedle"+str(heading),sh[0]+Vector2(0,18),36,false,36)
  elif art_v23_at(sh[0]):
   put(v23_enemy_orb(),sh[0]+Vector2(0,14),28,false,28)
  else:
   put("sun",sh[0]+Vector2(0,6),40)
   put("pet12",sh[0]-Vector2(0,5),15)
 if vault<0:
  weather()
  if night<0.35 and biome(player) in [0,1,3,4]:
   for seed_id in range(0,ground_things.size(),5):
    var patch=ground_things[seed_id]
    if patch[1] not in ["tuft3","tuft4","tuft5"]:continue
    var stem=patch[0]
    if abs(stem.x-player.x)>600 or abs(stem.y-player.y)>360:continue
    var cycle=stem.x*0.05+t*1.66
    var lift=clampf((sin(cycle*0.52)+0.42)*1.2,0,1)
    var flee=maxf(0,1.0-stem.distance_to(player)/92)
    var pos=stem+Vector2(34*cos(cycle)*lift,-11-lift*(19+14*sin(cycle*1.5))-40*flee)
    var wing=2 if sin(cycle*10)>0 else 4
    var hue="ffe485" if int(stem.x)%2 else "8ef9ff"
    bar(pos-Vector2(wing,2),wing,4,hue)
    bar(pos+Vector2(2,-2),wing,4,hue)
    bar(pos,2,4,"603b46")
  dusk_draw(actors)
  road_lights()
  echoes()
  if cast>0:
   put("target",player-Vector2(0,53),25,false,47)
   label_at("Yakala!" if cast<1.1 else "Bekle...",player-Vector2(0,94))
 _combat.layout_numbers()
 end_world()
 _combat.draw_numbers()
 hero_health_bar()
 set_ui_anchor()
 hud()
 end_ui()
 finish_frame()

const BUTTONS=[Vector2(1049,540),Vector2(912,565),Vector2(943,434),Vector2(830,479),Vector2(1076,385),Vector2(928,60),Vector2(248,570),Vector2(838,366)]
const SIZES=[142,100,98,84,90,77,78,101]
const JOY=Vector2(134,510)
const RADAR=Vector2(1050,78)

# Only the new C sample gets the smaller automatic controls; explicit settings
# apply everywhere, while the previous six regional visual defaults stay intact.
func control_pilot():
 return vault==1 or (vault<0 and ((biome(player)==0 and Rect2(285,465,1405,835).has_point(player)) or (biome(player)==1 and Rect2(2050,400,2900,1500).has_point(player))))

func control_preference(key,default):
 return game_audio.prefs.get(key,default) if game_audio!=null else default

func control_scale():
 var value=int(control_preference("control_size",0))
 if value==0:return 0.80 if control_pilot() else 1.0
 return clampf(value/100.0,0.8,1.0)

func control_fade():
 var value=int(control_preference("control_opacity",0))
 if value==0:return 0.65 if control_pilot() else 1.0
 return clampf(value/100.0,0.65,1.0)

# Dim decorative plates during the actual keeper wind-up only; never move or
# resize input targets, change icon/countdown opacity or override explicit settings.
func v26_fountain_reduced()->bool:return reduced_fx

func v26_warning_plates()->bool:
 if not art_manual_v26 or vault!=1 or room_stage!=2 or int(control_preference("control_opacity",0))!=0:return false
 for e in wild:
  if root_keeper(e) and e.warn>0.0:return true
 return false

func left_handed():return bool(control_preference("left_handed",false))

func mirrored_control(p):return Vector2(DESIGN_SIZE.x-p.x,p.y) if left_handed() else p

func combat_anchor():return "left" if left_handed() else "right"

func joy_anchor():return "right" if left_handed() else "left"

func joy_design():return mirrored_control(JOY)

func joy_screen():return ui_screen(joy_design(),joy_anchor())

func button_anchor(i):
 if i==5:return "right"
 return joy_anchor() if i==6 else combat_anchor()

const PILOT_BUTTONS=[Vector2(1067,556),Vector2(930,578),Vector2(968,450),Vector2(860,489),Vector2(1090,397),Vector2(928,60),Vector2(248,570),Vector2(864,386)]
func button_design(i):
 var pos=PILOT_BUTTONS[i] if control_pilot() else BUTTONS[i]
 return pos if i==5 else mirrored_control(pos)

func button_size(i):
 return SIZES[i] if i==5 else roundi(SIZES[i]*control_scale())

func button_screen(i):
 return ui_screen(button_design(i),button_anchor(i))

var mini:ImageTexture
var map_image:Image
var radar_base=Vector2(-90000,0)
var respawns={}

func radar():
 return _hud_view.radar()

func performance_memory():
 # Android/Linux report this process's actual resident memory, not total device RAM.
 perf_mem=-1.0
 perf_mem_kind="N/A"
 if OS.get_name() in ["Android","Linux"] and FileAccess.file_exists("/proc/self/status"):
  var status=FileAccess.open("/proc/self/status",FileAccess.READ)
  if status!=null:
   for i in range(96):
    var line=status.get_line()
    if line.begins_with("VmRSS:"):
     var parts=line.trim_prefix("VmRSS:").replace("\t"," ").strip_edges().split(" ",false)
     if parts.size()>0 and parts[0].is_valid_int() and int(parts[0])>0:
      perf_mem=float(parts[0])/1024.0
      perf_mem_kind="RSS"
     break
    if status.eof_reached():break
   status.close()
 if perf_mem<0.0:
  var bytes=Performance.get_monitor(Performance.MEMORY_STATIC)
  if bytes>0.0:
   perf_mem=bytes/1048576.0
   perf_mem_kind="Godot"

func performance_tick(dt):
 if not bool(control_preference("performance_overlay",false)):
  perf_elapsed=0.0
  perf_frames=0
  return
 perf_elapsed+=maxf(dt,0.0)
 perf_frames+=1
 if perf_elapsed>=0.5:
  perf_fps=Engine.get_frames_per_second()
  perf_ms=1000.0*perf_elapsed/maxi(1,perf_frames)
  performance_memory()
  perf_elapsed=0.0
  perf_frames=0

func performance_overlay():
 return _hud_view.performance_overlay()

func hud():
 return _hud_view.hud()

func conversation():
 return _hud_view.conversation()

func select(n):
 if n==2 and (menu in ["bag","loot"] or (menu=="smith" and s.q!=2)):
  menu=""
 else:choose(n)

func tap(pos,id):
 # Godot input events already use expanded logical viewport coordinates.
 var actual=pos
 if not safe_rect.has_point(actual):return
 var left=ui_local(actual,"left")
 var right=ui_local(actual,"right")
 pos=ui_local(actual)
 if menu!="" and not Rect2(Vector2.ZERO,DESIGN_SIZE).has_point(pos):return
 if menu=="controls":
  controls_tap(pos)
  return
 if menu=="settings":
  settings_tap(pos)
  return
 if menu in ["pause","save_warning"]:
  lifecycle_tap(pos)
  return
 if menu in ["forge","vendor"]:
  economy_tap(pos)
  return
 if _root_debt.button(menu) and abs(pos.x-576)<180 and abs(pos.y-386)<26:
  _root_debt.open(menu)
  return
 if shop_available(menu) and abs(pos.x-576)<180 and abs(pos.y-450)<26:
  open_economy(menu)
  return
 if menu=="specialization":
  specialization_tap(pos)
  return
 if menu=="oath":
  oath_tap(pos)
  return
 if menu=="origin":
  for i in 3:
   if abs(pos.x-218-358*i)<170 and pos.y>=85 and pos.y<=486:
    preview=i
    sound(430+i*85)
    return
  if abs(pos.x-918)<183 and abs(pos.y-557)<40:choose_origin()
  return
 if menu=="ledger":
  ledger_tap(pos)
  return
 if menu=="intro":
  if pos.x>945 and pos.y<95:finish_intro()
  elif pos.y>516 and pos.x>916:next_scene()
  return
 if menu=="journal":
  if abs(pos.x-843)<91 and abs(pos.y-94)<27:
   oath_local=false
   oath_city=false
   menu="oath"
   return
  if pos.x<345 and pos.x>145 and abs(pos.y-98)<30:
   open_ledger(0)
   return
  if pos.x>934 and pos.y<131:menu=""
  elif _root_debt.active() and abs(pos.y-474)<18 and abs(pos.x-576)<230:
   if s.cargo<0:
    map_mark=Vector2.ZERO
    goal_name=""
   menu=""
  elif abs(pos.y-525)<35:
   if abs(pos.x-327)<133:
    s.tips=not s.tips
    save()
   elif abs(pos.x-575)<108:
    if player.distance_to(DAWN)<300 and at_rest():begin_intro(true)
    else:
     menu=""
     say("Öykü için köy çeşmesine dön.")
   elif abs(pos.x-820)<131:
    map_mark=Vector2.ZERO
    menu=""
  return
 if menu=="" and exam_hud() and abs(pos.x-604)<161 and abs(pos.y-42)<24:
  oath_local=false
  oath_city=false
  menu="oath"
  return
 if menu=="" and ((abs(left.x-363)<61 and left.y>=0 and left.y<68) or (left.x>=0 and left.x<304 and abs(left.y-119)<22)):
  menu="journal"
  clear_aim()
  return
 if menu=="bag":
  pack_tap(pos)
  return
 if menu=="book":
  book_click(pos)
  return
 if menu=="" and right.distance_to(BOOK)<42:
  open_book()
  return
 if menu=="class":
  path_tap(pos)
  return
 if menu=="" and (left.distance_to(Vector2(59,55))<48 or (s.paths.is_empty() and abs(left.y-202)<22 and abs(left.x-157)<141)):
  open_classes()
  return
 if menu=="map":
  set_mark(pos)
  return
 if menu!="":
  if abs(pos.y-556)<39:
   if abs(pos.x-424)<144:select(1)
   elif abs(pos.x-728)<144:select(2)
  elif pos.distance_to(Vector2(1072,62))<44:menu=""
  return
 for i in BUTTONS.size():
  if actual.distance_to(button_screen(i))<=(button_size(i)*0.5+3)*ui_scale:
   if aimed(i):
    start_aim(i,id,actual)
    return
   if i==0:held=id
   if i==6:sprint=not sprint
   else:action(i)
   return
 # Inventory's circular touch target takes priority over the adjacent minimap.
 if vault<0 and abs(right.x-1050)<92 and right.y>=0 and right.y<160:
  menu="map"
  return
 var joy_local=ui_local(actual,joy_anchor())
 var joy_side=joy_local.x>=858 and joy_local.x<=1152 if left_handed() else joy_local.x>=0 and joy_local.x<294
 if joy_side and joy_local.y>365 and joy_local.y<=648:
  if stick<0:
   stick=id
   stick_from=joy_screen()
   stick_pos=((actual-stick_from)/(60*ui_scale)).limit_length()
   target=Vector2.ZERO
  return
 if left.y>=0 and left.y<145 and left.x>=0 and left.x<300:return
 var p=frame_origin+actual
 if vault>=0:
  target=p
  return
 var master=mentor_near()
 if master!=null and p.distance_to(master.p-Vector2(0,26))<43:
  interact(master)
  return
 var stop=local_stop()
 if player.distance_to(MILL)<99 and p.distance_to(MILL-Vector2(0,74))<82:
  interact({"k":"mill","p":MILL})
  return
 if stop>=0 and p.distance_to(counter_pos(stop)-Vector2(0,30))<70:
  open_ledger(0)
  return
 for a in town+loot+resources()+travellers+_root_debt.objects():
  if a.k=="root_case" and a.part=="village":continue
  if p.distance_to(a.p-Vector2(0,15))<35 and player.distance_to(a.p)<98:
   interact(a)
   return
 if _inn.available() and p.distance_to(_inn.DOOR-Vector2(0,38))<64:
  interact({"k":"inn","p":_inn.DOOR})
  return
 target=p

func _input(e):
 if _inn.active:
  _inn.input(e)
  return
 if menu in ["forge","vendor"] and e is InputEventKey:
  if e.pressed and not e.echo:
   if e.keycode==KEY_ESCAPE:menu=""
   elif e.keycode in [KEY_1,KEY_2,KEY_3]:
    economy_slot=e.keycode-KEY_1
    economy_pending=""
  return
 if menu in ["pause","save_warning","settings","controls"] and e is InputEventKey:
  if e.pressed and not e.echo:
   if e.keycode==KEY_ESCAPE:handle_back()
   elif e.keycode==KEY_ENTER:
    if menu=="save_warning":
     if save_reset_confirm:confirm_new_record()
     else:acknowledge_save_warning()
    else:handle_back()
  return
 if menu=="" and e is InputEventKey and e.pressed and not e.echo and e.keycode==KEY_ESCAPE and aim_id<0:
  handle_back()
  return
 if menu=="specialization" and e is InputEventKey:
  if e.pressed and not e.echo:
   if e.keycode==KEY_ESCAPE:close_specialization()
   elif e.keycode==KEY_ENTER:specialization_tap(Vector2(576,514))
   elif e.keycode in [KEY_1,KEY_2]:specialization_tap(Vector2(387 if e.keycode==KEY_1 else 765,340))
  return
 if menu=="oath" and e is InputEventKey:
  if e.pressed and not e.echo:
   if e.keycode==KEY_ESCAPE:menu="" if oath_local else "journal"
   elif e.keycode==KEY_ENTER:oath_tap(Vector2(576,514))
   elif e.keycode in [KEY_1,KEY_2]:oath_tap(Vector2(387 if e.keycode==KEY_1 else 765,380))
   elif e.keycode==KEY_U and specialization_eligible():open_specialization()
  return
 if menu=="origin" and e is InputEventKey:
  if e.pressed and not e.echo:
   if e.keycode==KEY_LEFT:preview=posmod(preview-1,3)
   if e.keycode==KEY_RIGHT:preview=(preview+1)%3
   if e.keycode in [KEY_1,KEY_2,KEY_3]:preview=e.keycode-KEY_1
   if e.keycode==KEY_ENTER:choose_origin()
  return
 if e is InputEventKey and e.pressed and not e.echo:
  if menu=="ledger":
   if e.keycode in [KEY_ESCAPE,KEY_N]:menu=""
   return
  if menu=="" and e.keycode==KEY_N:
   open_ledger(0)
   return
 if e is InputEventKey and e.pressed and not e.echo:
  if menu=="intro":
   if e.keycode==KEY_ESCAPE:finish_intro()
   elif e.keycode==KEY_ENTER:next_scene()
   return
  if menu=="journal":
   if e.keycode in [KEY_G,KEY_ESCAPE]:menu=""
   return
  if menu=="" and e.keycode==KEY_G:
   clear_aim()
   menu="journal"
   return
 if e is InputEventKey and not e.echo:
  if e.keycode==KEY_ESCAPE and aim_id>=0:
   clear_aim()
   return
  if e.keycode==KEY_R or (family(1)==1 and e.keycode==KEY_L):
   var i=7 if e.keycode==KEY_R else 2
   if e.pressed and menu=="":start_aim(i,MOUSE_AIM,Vector2.ZERO)
   elif not e.pressed and aim_button==i:release_aim(MOUSE_AIM,get_viewport().get_mouse_position())
   return
 if e is InputEventKey and e.pressed and not e.echo:
  if menu=="bag":
   if e.keycode in [KEY_B,KEY_ESCAPE]:menu=""
   return
  if menu=="class":
   if e.keycode in [KEY_C,KEY_ESCAPE]:menu=""
   elif e.keycode==KEY_U:open_book()
   return
  if e.keycode==KEY_U and menu in ["","book"]:
   if menu=="book":menu=""
   else:open_book()
   return
  if menu=="book":
   if e.keycode==KEY_ESCAPE:menu=""
   return
  if e.keycode==KEY_C and menu=="":open_classes()
  elif vault<0 and e.keycode==KEY_M and menu in ["","map"]:menu="" if menu=="map" else "map"
  elif e.keycode==KEY_SHIFT:sprint=not sprint
  elif e.keycode==KEY_ESCAPE:menu=""
  elif menu=="map":return
  elif menu!="":
   if e.keycode in [KEY_1,KEY_ENTER]:select(1)
   if e.keycode==KEY_2:select(2)
  else:
   var idx=[KEY_J,KEY_K,KEY_L,KEY_H,KEY_E,KEY_B,KEY_SHIFT,KEY_R].find(e.keycode)
   if idx>=0:action(idx)
 if e is InputEventScreenTouch or (e is InputEventMouseButton and e.button_index==1 and e.device!=-1):
  var id=e.index if e is InputEventScreenTouch else 99
  if e.pressed:
   tap(e.position,id)
   if menu!="":clear_aim()
  else:
   release_aim(id,e.position,e.canceled)
   if held==id:held=-1
   if stick==id:
    stick=-1
    stick_pos=Vector2.ZERO
 if (e is InputEventScreenDrag and e.index==aim_id) or (e is InputEventMouseMotion and aim_id==99):
  move_aim(e.position)
 if (e is InputEventScreenDrag and e.index==stick) or (e is InputEventMouseMotion and stick==99):
  stick_pos=((e.position-stick_from)/(60*ui_scale)).limit_length()

func _process(dt):
 performance_tick(dt)
 tick_audio(dt)
 if _inn.active:
  _inn.step(minf(dt,0.04))
  display()
  return
 menu_tick(dt)
 if _qa!=null and _qa.skip_frame():return
 if menu!="":
  clear_aim()
  held=-1
  stick=-1
  stick_pos=Vector2.ZERO
  target=Vector2.ZERO
 if _qa!=null and _qa.before_origin_frame():return
 if menu=="origin":
  t+=minf(dt,0.05)
  display()
  return
 if _qa!=null and _qa.before_intro_frame():return
 if menu=="intro":
  intro_step(minf(dt,0.05))
  display()
  return
 if _qa!=null and _qa.after_intro_frame():return
 dt=min(dt,0.04)
 if menu=="":
  t+=dt
  routines()
 var v=stick_pos
 if stick<0:v=Vector2(int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A)),int(Input.is_key_pressed(KEY_S))-int(Input.is_key_pressed(KEY_W)))
 game(dt,v,held>=0 or Input.is_key_pressed(KEY_J) or Input.is_key_pressed(KEY_SPACE))
 display()

func pilot():
 var q=_qa_driver()
 if q!=null:return q.pilot()

func run_tests():
 var q=_qa_driver()
 if q!=null:return q.run_tests()

func nearest_bridge():
 var p=bridges[0]
 for a in bridges:
  if a.distance_to(player)<p.distance_to(player):p=a
 return p

func region_name():
 for i in 7:
  if city_inside(i):return CITY_NAMES[i]
  for j in 3:
   if player.distance_to(LANDMARKS[i][j])<238:return VAULT_NAMES[i] if j==0 else SPOTS[j]
 if player.distance_to(RING[6])<425:return "Şafak Hisarı"
 if abs(player.x-river_x(player.y))<104:return "Gökçay"
 if player.distance_to(Vector2(1100,900))<535:return "Çanardı"
 for i in PLACES.size():
  if player.distance_to(PLACES[i])<420:return NAMES[i]
 for l in LAKES:
  if player.distance_to(Vector2(l.x,l.y))<l.z+180:return "Göl kıyısı"
 return REGIONS[biome(player)]

func resources():
 var things=[]
 if focus_raid>=0 and wave(focus_raid)==2:things.append({"k":"chest","p":raid_point(focus_raid),"uid":"reward","h":49,"id":focus_raid})
 for a in active:
  if a.k!="den" and not s.used.has(a.uid) and abs(player.x-a.p.x)<613 and abs(player.y-a.p.y)<388:things.append(a)
 for a in sites:
  if a.station>=-1 and abs(player.x-a.p.x)<700 and abs(player.y-a.p.y)<436:
   things.append({"k":"camp","p":a.p+Vector2(22,34),"uid":"camp","h":23})
 return things

func gather(a):
 if a.k=="chest":
  claim(a.id)
  return
 if a.k=="camp":
  menu="camp"
  return
 var i=["herb","rock","fish"].find(a.k)
 if i==2:
  if cast<=0:
   cast=2.8
   say("Şamandıra batınca tekrar E tuşuna bas.")
   return
  if cast>1.1:
   cast=0.0
   say("Balık kaçtı. Tekrar dene.")
   return
  cast=0
  s.coin+=15
  s.pot+=1
 elif i==0:s.leaf+=1+int(s.skill[0]>=5)
 else:s.ore+=1+int(s.skill[1]>=5)
 s.skill[i]+=1
 s.used[a.uid]=true
 award_xp(5)
 sound(885)
 say(["Şifa otu topladın","Cevher çıkardın","Alabalık  •  +15 altın  +1 iksir"][i]+"  •  +5 TP")
 save()

func explore(dt):
 for i in 7:
  if i not in s.towns and city_inside(i):
   s.towns.append(i)
   say(CITY_NAMES[i]+"   •   "+CITY_TRADES[i])
   save()
   break
 gear_flash-=dt
 pick_drops()
 raid_tick()
 sky(dt)
 if RING[6].distance_to(player)<128 and not stop_open(28):
  s.citadel=true
  save()
 var land_id=biome(player)
 if land_id not in s.visited:
  s.visited.append(land_id)
  if s.visited.size()>1:say("Keşif  •  "+REGIONS[land_id]+"   "+str(s.visited.size())+"/7")
 if cast>0:
  cast-=dt
  if cast<=0:say("Balık kaçtı.")
 if map_mark!=Vector2.ZERO and player.distance_to(map_mark)<68:
  say(goal_name+" hedefine ulaştın.")
  map_mark=Vector2.ZERO
 save_clock+=dt
 if save_clock>8:
  save_clock=0
  save()
 for a in wild.duplicate():
  if a.base.distance_to(player)>822:wild.erase(a)
 for a in active:
  if a.k!="den" or player.distance_squared_to(a.p)>455000:continue
  if respawns.has(a.uid):
   if t<respawns[a.uid] or player.distance_to(a.p)<300:continue
   respawns.erase(a.uid)
  var live=false
  for enemy in wild:
   if enemy.get("roam","")==a.uid:live=true
  if not live:
   var health=94 if a.id==35 else (54 if a.id==32 else 70)
   wild.append({"k":"enemy","id":a.id,"base":a.p,"p":a.p,"h":42 if a.id==35 else (29 if a.id==32 else 36),"hp":health,"max":health,"wait":0.92,"warn":0.0,"hit":0.0,"turn":0,"fire":false,"aim":Vector2.ZERO,"roam":a.uid})
   scale_enemy(wild.back(),zone(a.p))
 for i in PLACES.size():
  if i in s.marks or player.distance_to(PLACES[i])>674:continue
  var exists=false
  for a in wild:
   if a.get("warden",-1)==i:exists=true
  if exists:continue
  var p=PLACES[i]+Vector2(71,13)
  var h=145+35*i
  wild.append({"k":"enemy","id":[23,23,20,23,26,26][i],"base":p,"p":p,"h":61,"hp":h,"max":h,"wait":1.0,"warn":0.0,"hit":0.0,"turn":0,"fire":false,"aim":Vector2.ZERO,"warden":i})
  scale_enemy(wild.back(),zone(p))

func to_map(p):
 return Vector2(576,320)+(p-Vector2(2400,0))/36.0

func atlas():
 return _hud_view.atlas()

func set_mark(pos):
 if abs(pos.x-273)<94 and abs(pos.y-30)<23:
  explorer_map=not explorer_map
  return
 menu=""
 if explorer_map and pos.y>53 and pos.y<588:
  for i in 7:
   for j in 4:
    var pt=landmark_point(i,j)
    if pos.distance_to(to_map(pt))<16:
     guide_to(i,j)
     return
 if pos.y<54 or pos.y>587 or pos.x<176 or pos.x>976:
  if pos.y>587:map_mark=Vector2.ZERO
  return
 for i in RAIDS.size():
  if pos.distance_to(to_map(RAIDS[i]))<16:
   map_mark=raid_point(i)
   goal_name="Durak "+str(i+1) if wave(i)==3 else "Kamp Sv. "+str(zone(RAIDS[i]))
   return
 map_mark=(pos-Vector2(576,320))*36.0+Vector2(2400,0)
 map_mark=map_mark.clamp(MINIMUM,MAXIMUM)
 goal_name="İşaret"
 var min_d=39.0
 if pos.distance_to(to_map(RING[6]))<min_d:
  map_mark=RING[6]
  goal_name="Şafak Hisarı"
  min_d=pos.distance_to(to_map(RING[6]))
 for i in PLACES.size():
  var d=pos.distance_to(to_map(PLACES[i]))
  if d<min_d:
   min_d=d
   map_mark=PLACES[i]
   goal_name=NAMES[i]
 for a in sites:
  if a.station!=-1:continue
  var gap=pos.distance_to(to_map(a.p))
  if gap<minf(min_d,13):
   min_d=gap
   map_mark=a.p+Vector2(22,34)
   goal_name="Kamp"
 var home_pos=Vector2(1100,900)
 if pos.distance_to(to_map(home_pos))<min_d:
  min_d=pos.distance_to(to_map(home_pos))
  map_mark=home_pos
  goal_name="Çanardı"
 for p in hydro:
  if pos.distance_to(to_map(p))<minf(min_d,19):
   map_mark=p
   goal_name="Balık kıyısı"
 if water(map_mark) and not valid(map_mark):
  map_mark=Vector2.ZERO
  say("Suyun üzerinde hedef seçemezsin.")

func position_test(p):
 var q=_qa_driver()
 if q!=null:return q.position_test(p)

func press_test(id,p,down):
 var q=_qa_driver()
 if q!=null:return q.press_test(id, p, down)

func check_controls():
 var q=_qa_driver()
 if q!=null:return q.check_controls()

func verify_map():
 var q=_qa_driver()
 if q!=null:return q.verify_map()

func record_route():
 var q=_qa_driver()
 if q!=null:return q.record_route()

const CLASSES=["Savaşçı","Okçu","Büyücü"]
const NAMES5=["Üçlü Kesik","Kor Çemberi","Yer Kıran","Hızlı Atış","Beşli Yaylım","Ok Yağmuru","Buz Oku","Ayaz Halkası","Yıldız Düşüşü"]
const DETAILS=["Güçlü bitiriş","Alan hasarı  •  5 sn","Sarsar  •  10 sn","Uzaktan tek hedef","Delici oklar  •  4 sn","Üç dalga  •  10 sn","Menzilli büyü","Dondurur  •  6 sn","Alan hasarı  •  10 sn"]
var role=0
var ultimate=0.0
var bolts=[]
var particles=[]
var delayed=[]
var pose=0.0
var combat_time=0.0
var showcase=false

func portrait(i):
 return _hud_view.portrait(i)

func class_panel():
 return _hud_view.class_panel()

func change_class(i):
 var q=_qa_driver()
 if q!=null:return q.change_class(i)

func open_classes():
 clear_aim()
 menu="class"
 inspecting=role*7
 reset_pending=false
 explanation=""

func fx(kind,p,size,duration,source=-1):
 return _combat.fx(kind, p, size, duration, source)

# Small, cached, native-pixel impacts. Actual hit contact only; nothing in this
# layer changes damage, target, collision, rewards, or control windows.
var contact_textures={}

func impact_feedback(e,school,heavy,lethal,direction=Vector2.ZERO,guarded=false):
 return _combat.impact_feedback(e, school, heavy, lethal, direction,guarded)

func player_hit_feedback():
 return _combat.player_hit_feedback()

func pixel_streak(im,a,b,tone,width=1):
 return _combat.pixel_streak(im, a, b, tone, width)

func contact_texture(style,heading,heavy,lethal,phase):
 return _combat.contact_texture(style, heading, heavy, lethal, phase)

func paint_contact(a):
 return _combat.paint_contact(a)

func aim_point(reach):
 return _combat.aim_point(reach)

func cast_skill(big,manual=null,charged=0.0):
 return _combat.cast_skill(big, manual, charged)

func fire(direction,amount,pierces,source=-1,token=0):
 return _combat.fire(direction, amount, pierces, source, token)

func update_fx(dt):
 return _combat.update_fx(dt)

func draw_fx():
 return _combat.draw_fx()

func showcase_frame():
 var q=_qa_driver()
 if q!=null:return q.showcase_frame()

func check_skills():
 var q=_qa_driver()
 if q!=null:return q.check_skills()

# One independent two-way choice per ability, stored separately per class.
const OPTIONS=[
 ["Keskin Uç","Her kesik +6 hasar","Kan Bağı","Vuruş başına +3 can"],
 ["Alev Dalgası","Çap +%30","Köz","Bekleme 3,5 sn"],
 ["Fay Hattı","İkinci darbe +40 hasar","Demir Yumruk","Hasar +35"],
 ["Delici Uç","Hedefleri deler","Seri Atış","Atış aralığı 0,33 sn"],
 ["Geniş Yay","İki ek ok","Avcı Gözü","Ok başına +10 hasar"],
 ["Sağanak","Bir ek dalga","Kuşatma","Çap +%35"],
 ["Buz Mızrağı","Hedefleri deler","Kutup Işığı","Mermi hasarı +12"],
 ["Derin Ayaz","Donma +1 sn • normal","Buz Kabuğu","2 sn boyunca yarı hasar"],
 ["İkiz Yıldız","İkinci darbe +60 hasar","Meteor","Hasar +50"]
]
const BOOK=Vector2(839,60)
var protection=0.0
var note=""
var note_left=0.0
var demo6=false

func learned(row):
 if row>(level()-1) or not skill_ready(row):return 0
 return s.mastery[family(row)*3+row]

func at_rest():
 return combat_time<=0 and bolts.is_empty() and delayed.is_empty() and swing<=0 and dash<=0 and shots.is_empty()

func open_book():
 menu="book"
 note=""
 held=-1
 stick=-1
 target=Vector2.ZERO

func book_click(pos):
 if abs(pos.x-516)<94 and abs(pos.y-76)<29:
  open_classes()
  return
 if pos.distance_to(Vector2(1050,77))<46:
  menu=""
  return
 for row in 3:
  if abs(pos.y-187-141*row)>56:continue
  for j in 2:
   if abs(pos.x-506-354*j)>166:continue
   if not skill_ready(row):note="Önce bu beceriyi yol ağacından öğren."
   elif row>(level()-1):
    note="Bu ustalık için seviye "+str(row+1)+" gerekli."
   elif not at_rest():note="Değiştirmek için çatışmanın bitmesini bekle."
   else:
    s.mastery[family(row)*3+row]=j+1
    note=OPTIONS[family(row)*3+row][j*2]+" seçildi."
    sound(680+row*120)
    save()
   return

func book_draw():
 return _hud_view.book_draw()

func book_icon():
 return _hud_view.book_icon()

func basic_power():
 return _combat.basic_power()

func test_mastery():
 var q=_qa_driver()
 if q!=null:return q.test_mastery()

const CANCEL_SPOT=Vector2(1051,236)
const MOUSE_AIM=101
var aim_id=-1
var aim_button=-1
var aim_down=Vector2.ZERO
var aim_drag=Vector2.ZERO
var aim_cancel=false
var charge=0.0
var aim_base=Vector2.DOWN

func aimed(i):
 return _combat.aimed(i)

func start_aim(i,id,pos):
 return _combat.start_aim(i, id, pos)

func move_aim(pos):
 return _combat.move_aim(pos)

func aim_pos():
 return _combat.aim_pos()

func clear_aim():
 return _combat.clear_aim()

func release_aim(id,pos,canceled=false):
 return _combat.release_aim(id, pos, canceled)

func aim_tick(dt):
 return _combat.aim_tick(dt)

func skill_radius():
 return _combat.skill_radius()

func paint_aim():
 return _combat.paint_aim()

func aim_hud():
 return _hud_view.aim_hud()

func drag_test(id,pos):
 var q=_qa_driver()
 if q!=null:return q.drag_test(id, pos)

func test_aim():
 var q=_qa_driver()
 if q!=null:return q.test_aim()

const GRADE=["Sıradan","Nadir","Epik","Efsanevi"]
const INK=["d6d6c9","55cfff","d38aff","ffb13d"]
const SLOT=["Silah","Zırh","Tılsım"]
const BONUS=["hasar","savunma","can"]
const FACTION=["Kızıl Pençe","Kül Nöbeti","Zehir Ocağı"]
var chosen=-1
var selling=false
var focus_raid=-1
var gear_flash=0.0
var new_item=""
var roll=RandomNumberGenerator.new()
var raid_film=false

func requirement(n):
 return 100+maxi(0,n-2)*45

func threshold(n):
 return 100*(n-1)+int(45*maxi(0,n-3)*maxi(0,n-2)/2)

func old_threshold(n):
 return 100*(n-1)+int(25*maxi(0,n-3)*maxi(0,n-2)/2)

func migrate_level_curve():
 if int(s.get("level_curve",12))>=13:return
 var xp=maxi(0,int(s.xp))
 var old_level=1
 while old_level<20 and xp>=old_threshold(old_level+1):old_level+=1
 if old_level==20:s.xp=threshold(20)+xp-old_threshold(20)
 else:
  var old_step=old_threshold(old_level+1)-old_threshold(old_level)
  s.xp=threshold(old_level)+mini(requirement(old_level)-1,roundi(float(xp-old_threshold(old_level))/old_step*requirement(old_level)))
 s.level_curve=13

func level():
 var n=1
 while n<20 and s.xp>=threshold(n+1):n+=1
 return n

func progress():
 return 1.0 if level()==20 else float(s.xp-threshold(level()))/requirement(level())

func zone(p):
 var d=p.distance_to(Vector2(1100,900))
 if d<1700 or p.distance_to(RING[6])<370:return 1
 return clampi(maxi([1,3,9,5,4,12,14][biome(p)],int(d/830.0))+mini(s.round-1,4),1,20)

func danger(p):
 var gap=zone(p)-level()
 return "Ölümcül" if gap>=5 else ("Zorlu" if gap>=2 else ("Kolay" if gap< -2 else "Dengeli"))

func bonus(slot):
 var item=s.equipped[slot]
 return item.power if item!=null else 0

func scale_enemy(e,lv,elite=false):
 return _combat.scale_enemy(e, lv, elite)

func strike_power(e,base):
 return _combat.strike_power(e, base)

func item_name(item):
 if item.has("heirloom"):return HEIRLOOM[item.heirloom]
 return GRADE[item.grade]+" "+gear_name(item)+(" +%d"%item.forge if item.get("forge",0)>0 else "")

func item_value(item):
 return 5+item.lv*2+item.grade*12

# Two new loot-only talisman traits; old records remain exactly as stored.
func equipped_trait():
 var a=s.equipped[2]
 return int(a.get("talisman_trait",0)) if a!=null and a.get("school",role)==role else 0

func trait_text(a):
 if a==null:return ""
 var trait_kind=int(a.get("talisman_trait",0))
 if trait_kind==2 and pts(8)>0:return "Nöbetçi • 1,2 sn sınırında"
 return ["","Yolcu • Savaş dışında koşu +%8","Nöbetçi • Atılma -%8 (min. 1,2 sn)"][trait_kind]

func roll_item(lv,minimum,slot=-1,trait_allowed=true):
 var x=roll.randf()
 var grade=maxi(minimum,3 if x<0.018 else (2 if x<0.13 else (1 if x<0.45 else 0)))
 if slot<0:slot=roll.randi_range(0,2)
 var strength=roundi((2+lv*0.8+grade*3)*[1.0,0.72,4.0][slot])
 var result={"lv":lv,"grade":grade,"slot":slot,"power":strength}
 if specialized():result.school=role
 if trait_allowed and slot==2 and lv>=5 and grade>=1:
  # Reuse the existing grade draw; trait selection must not alter the RNG sequence.
  result.talisman_trait=1+int(x*10000.0)%2
 return result

# Economy is opt-in at the two existing merchants; story and quest dialogue
# buttons keep their previous coordinates and reward values.
var economy_slot=0
var economy_pending=""
var economy_note=""

func difficulty_name():
 return ["Keşif","Macera","Zorlu"][int(s.get("difficulty",0))]

func difficulty_hint():
 return ["Ölümde para kaybı yok","Ölümde %5 altın / en çok 30","Ölümde %10 altın / en çok 60 • Alınan hasar +%15"][int(s.get("difficulty",0))]

func death_fee():
 var mode=int(s.get("difficulty",0))
 if mode==0 or s.coin<=0:return 0
 return mini(s.coin,clampi(ceili(s.coin*0.05*mode),1,30*mode))

func shop_available(which):
 if vault>=0 or not at_rest() or cast>0:return false
 if which in ["smith","forge"]:return s.q!=2 and player.distance_to(town[1].p)<112
 if which in ["riza","vendor"]:return not s.letter and player.distance_to(travellers[1].p)<112
 return false

func open_economy(which):
 if not shop_available(which):return
 menu="forge" if which=="smith" else "vendor"
 economy_slot=0
 economy_pending=""
 economy_note="Bir eşya ve işlem seç."
 clear_controls()

func forge_rank(a):
 return int(a.get("forge",0)) if a!=null else 0

func forge_gain(slot):
 return [2,1,6][slot]

func forge_price(a):
 return 12+a.lv*3+a.grade*5+forge_rank(a)*12

func reroll_price(a):
 return 16+a.lv*2+a.grade*4

func reroll_limits(a):
 var original=roundi((2+a.lv*0.8+a.grade*3)*[1.0,0.72,4.0][a.slot])
 var raised=forge_rank(a)*forge_gain(a.slot)
 return Vector2i(maxi(1,floori(original*0.85))+raised,ceili(original*1.15)+raised)

func vendor_item(slot):
 var lv=level()
 var grade=1 if lv>=5 else 0
 var item={"lv":lv,"grade":grade,"slot":slot,"power":roundi((2+lv*0.8+grade*3)*[1.0,0.72,4.0][slot])}
 if specialized():item.school=role
 return item

func vendor_price(a):
 return item_value(a)*2+10

func economy_blocked(a,operation):
 if not shop_available(menu):return "Savaşı bitir ve dükkâna yaklaş."
 if save_unavailable or save_warning:return "Kayıt güvenli değil; işlem yapılmaz."
 if operation=="buy":
  if s.coin<vendor_price(a):return "Altın yetersiz."
  return ""
 if a==null:return "Önce bu yuvaya eşya kuşan."
 if a.get("locked",false):return "Eşyan kilitli. Heybeden kilidini aç."
 if a.get("school",role)!=role:return "Eşya sınıfınla uyumsuz."
 if a.has("heirloom"):return "Yemin yadigârları değiştirilemez."
 if operation=="upgrade":
  if forge_rank(a)>=3:return "En yüksek dövme rütbesi."
  if a.power>2147483647-forge_gain(a.slot):return "Eşya gücü sınırda."
  if s.coin<forge_price(a):return "Altın yetersiz."
 elif s.coin<reroll_price(a):return "Altın yetersiz."
 return ""

func economy_offer(operation):
 var a=vendor_item(economy_slot) if operation=="buy" else s.equipped[economy_slot]
 var reason=economy_blocked(a,operation)
 if reason!="":
  economy_note=reason
  economy_pending=""
  return
 economy_pending=operation
 economy_note="Onayla; belirtilen bedel çantandan alınır."

func economy_confirm():
 if economy_pending=="":return
 var operation=economy_pending
 economy_pending=""
 var a=vendor_item(economy_slot) if operation=="buy" else s.equipped[economy_slot]
 var reason=economy_blocked(a,operation)
 if reason!="":
  economy_note=reason
  return
 var previous_hp=hp
 var previous_coin=s.coin
 var fee=vendor_price(a) if operation=="buy" else (forge_price(a) if operation=="upgrade" else reroll_price(a))
 s.coin-=fee
 var old_power=int(a.power)
 var old_rank=forge_rank(a)
 var had_rank=a.has("forge")
 if operation=="buy":s.pack.push_front(a)
 elif operation=="upgrade":
  a.forge=old_rank+1
  a.power+=forge_gain(a.slot)
 else:
  var limits=reroll_limits(a)
  # Uniform draw from the displayed range, excluding the identical attribute.
  var value=roll.randi_range(limits.x,limits.y-1) if old_power>=limits.x and old_power<=limits.y else roll.randi_range(limits.x,limits.y)
  if old_power>=limits.x and old_power<=limits.y and value>=old_power:value+=1
  a.power=value
 hp=mini(cap(),hp)
 if not save():
  s.coin=previous_coin
  hp=previous_hp
  if operation=="buy":s.pack.pop_front()
  else:
   a.power=old_power
   if had_rank:a.forge=old_rank
   else:a.erase("forge")
  economy_note="Kayıt yazılamadı; ödeme iptal edildi."
  return
 if operation=="buy":economy_note="Heybene eklendi. -%d altın"%fee
 else:economy_note="+%d → +%d %s • -%d altın"%[old_power,a.power,BONUS[a.slot],fee]
 sound(856)

func economy_draw():
 return _hud_view.economy_draw()

func economy_tap(pos):
 if pos.distance_to(Vector2(1050,69))<36:
  menu=""
  economy_pending=""
  return
 if abs(pos.y-180)<44:
  for j in 3:
   if abs(pos.x-242-j*334)<155:
    economy_slot=j
    economy_pending=""
    economy_note="Bir işlem seç."
    return
 if abs(pos.y-378)<36:
  if menu=="vendor" and abs(pos.x-576)<255:economy_offer("buy")
  elif menu=="forge":
   if abs(pos.x-339)<224:economy_offer("upgrade")
   elif abs(pos.x-813)<224:economy_offer("reroll")
  return
 if abs(pos.y-532)<32 and abs(pos.x-576)<195:economy_confirm()

func reward_item(item):
 s.pack.push_front(item)
 new_item=item_name(item)+"  +"+str(item.power)+" "+BONUS[item.slot]
 gear_flash=3.1
 sound(910+item.grade*90)

func drop_at(pos,lv,minimum):
 var item=roll_item(lv,minimum)
 s.drops.append({"p":pos,"item":item,"h":28,"k":"drop"})

func pick_drops():
 for drop in s.drops.duplicate():
  if player.distance_to(drop.p)<84:
   reward_item(drop.item)
   s.drops.erase(drop)
   save()

func loot_icon(item,p,size):
 return _hud_view.loot_icon(item, p, size)

func draw_drop(a):
 var p=a.p
 var c=INK[a.item.grade]
 bar(p-Vector2(1,60),3,56,c)
 put("bolt"+str(a.item.slot),p+Vector2(0,10),53)
 put(gear_key(a.item),p-Vector2(0,6+sin(t*4)*4),29)
 if player.distance_to(p)<230:label_at(item_name(a.item),p-Vector2(0,68))

func open_pack():
 menu="bag"
 chosen=0 if s.pack else -1
 selling=false
 gear_flash=0

# Inventory layout stays on the existing 1152×648 logical touch viewport.
# One existing item consumes one slot; new talisman traits use that same real slot.
const PACK_PAGE_SIZE=12
const PACK_GRID_COLS=6

func pack_grid_center(i):
 return Vector2(494+(i%PACK_GRID_COLS)*103,217+int(i/PACK_GRID_COLS)*87)

func pack_page():
 return maxi(0,int(chosen/PACK_PAGE_SIZE))

func pack_pages():
 return maxi(1,ceili(float(s.pack.size())/PACK_PAGE_SIZE))

func pack_rarity_edge(item,p,w,h):
 return _hud_view.pack_rarity_edge(item, p, w, h)

func pack_small_lock(p):
 return _hud_view.pack_small_lock(p)

func pack_equip_row(slot,y):
 return _hud_view.pack_equip_row(slot, y)

func pack_draw():
 return _hud_view.pack_draw()

func pack_tap(pos):
 if pos.distance_to(Vector2(1051,75))<35:
  menu=""
  return
 if chosen>=0 and chosen<s.pack.size() and abs(pos.y-145)<23:
  var prior=s.duplicate(true)
  var old_choice=chosen
  selling=false
  if abs(pos.x-532)<76:
   s.pack.sort_custom(func(a,b):return a.power>b.power)
   chosen=0
  elif abs(pos.x-954)<90:
   var selected=s.pack[chosen]
   selected.locked=not selected.get("locked",false)
  else:return
  if not save():
   s=prior
   chosen=old_choice
  return
 if chosen>=0 and chosen<s.pack.size() and abs(pos.y-481)<23:
  var prior=s.duplicate(true)
  var old_choice=chosen
  var old_hp=hp
  var old_selling=selling
  var a=s.pack[chosen]
  if abs(pos.x-609)<109:
   if a.get("school",role)!=role:return
   var prev=s.equipped[a.slot]
   s.equipped[a.slot]=a
   if prev!=null:s.pack[chosen]=prev
   else:s.pack.remove_at(chosen)
   hp=mini(cap(),hp)
   onboarding_complete(3,false)
  elif abs(pos.x-892)<136:
   if a.get("locked",false):
    selling=false
    return
   if not selling:
    selling=true
    return
   s.coin+=item_value(a)
   s.pack.remove_at(chosen)
  else:return
  chosen=mini(chosen,s.pack.size()-1)
  selling=false
  if not save():
   s=prior
   chosen=old_choice
   hp=old_hp
   selling=old_selling
  else:sound(715)
  return
 selling=false
 var page=pack_page()
 if abs(pos.y-365)<20:
  if abs(pos.x-478)<33 and page>0:chosen=PACK_PAGE_SIZE*(page-1)
  if abs(pos.x-1031)<33 and page+1<pack_pages():chosen=PACK_PAGE_SIZE*(page+1)
  return
 for i in PACK_PAGE_SIZE:
  var center=pack_grid_center(i)
  if page*PACK_PAGE_SIZE+i<s.pack.size() and abs(pos.x-center.x)<48 and abs(pos.y-center.y)<40:
   chosen=page*PACK_PAGE_SIZE+i
   return

func wave(i):
 return 3 if i in s.cleared else s.encounters.get(i,0)

func raid_point(i):
 return RAIDS[i]+Vector2(0,-10)

func raid_tick():
 return _combat.raid_tick()

func raid_kill(e):
 return _combat.raid_kill(e)

func claim(i):
 if wave(i)!=2 or player.distance_to(raid_point(i))>99:return
 s.cleared.append(i)
 var lv=zone(RAIDS[i])
 reward_item(roll_item(lv,3 if s.cleared.size()==RAIDS.size() else (2 if lv>=10 else 1),i%3))
 s.coin+=25+lv*5
 award_xp(40+lv*3)
 fx("ring",raid_point(i),200,0.6)
 say("Pazar açıldı  •  Durak "+str(i+1)+"   /   21")
 save()

func raid_draw(actors):
 for i in RAIDS.size():
  var p=RAIDS[i]
  if player.distance_to(p)>900:continue
  if wave(i)<2:
   actors.append({"k":"war3","p":p+Vector2(-121,-47),"h":95})
   actors.append({"k":"camp","p":p+Vector2(103,-62),"h":28})
  if wave(i)==3:actors.append({"k":"war5","p":raid_point(i)+Vector2(102,-36),"h":37})
 for a in s.drops:
  if a.p.distance_to(player)<740:actors.append(a)

func raid_hud():
 return _hud_view.raid_hud()

func raid_map():
 return _hud_view.raid_map()

func sentries(i):
 return wild.filter(func(a):return a.get("raid",-1)==i)

func check_raids():
 var q=_qa_driver()
 if q!=null:return q.check_raids()

func film_raid():
 var q=_qa_driver()
 if q!=null:return q.film_raid()

# A day lasts 12 active minutes. Time is persistent, not tied to wall time.
var clock=270.0
var travellers=[]
var wildlife={}
var living_demo=false
var day_phase=0.0
var night=0.0
var amber=0.0
var hour=9.0
var rest_day=0

func init_life():
 clock=float(s.get("clock",270.0))
 if not s.has("letter"):s.letter=false
 if not s.has("delivered"):s.delivered=-1
 for i in 2:
  travellers.append({"k":"person","i":i,"p":[Vector2(862,891),Vector2(1390,933)][i],"h":38 if i==0 else 40,"f":0.0,"left":i==1,"walk":false,"stop":0,"wait":0.0})
 # Keep hue/time transitions, but avoid a dense full-screen fog-like colour wash.
 for idx in 7:
  var spr="roadMarket"+str(idx)
  ambient_mask(spr,spr+"fade",0.32)
 ambient_mask("cloud","env_cloud",0.40)
 ambient_mask("mist","env_mist",0.32)
 ambient_mask("sun","env_sun",0.44)
 ambient_mask("blue","env_blue",0.36)
 for j in range(1,5):ambient_mask("sun","env_pool"+str(j),j*0.15)
 for mode in ["dusk","night"]:
  for i in range(1,17):
   var layer=Image.create_empty(1,1,false,Image.FORMAT_RGBA8)
   layer.fill(Color(0.040,0.055,0.145,0.46*i/16.0) if mode=="night" else Color(0.96,0.48,0.15,0.085*i/16.0))
   cache[mode+str(i)]=ImageTexture.create_from_image(layer)
 light_time()

func light_time():
 hour=fposmod(clock/30.0,24.0)
 rest_day=floori(clock/720)
 night=1.0-smoothstep(4.8,7.4,hour)+smoothstep(17.3,20.9,hour)
 amber=maxf(0,1-absf(hour-18.2)/2.05)+maxf(0,1-absf(hour-6.4)/1.7)

func advance_people(dt):
 for n in travellers:
  var i=n.i
  var route=[Vector2(865,882),Vector2(1318,882),Vector2(1637,898),Vector2(1172,889)] if i==0 else [Vector2(1255,934),Vector2(790,940),Vector2(662,938),Vector2(1155,940)]
  if night>0.7:route=[Vector2(832,885),Vector2(989,882)] if i==0 else [Vector2(1372,937),Vector2(1238,950)]
  n.stop=n.stop%route.size()
  var dest=route[n.stop]
  n.walk=false
  if n.wait>0:
   n.wait-=dt
   if player.distance_to(n.p)<75:n.left=player.x<n.p.x
   continue
  if n.p.distance_to(dest)<2:
   n.stop=(n.stop+1)%route.size()
   n.wait=(1.6+i*1.3) if night<0.7 else 6.0+i
   continue
  var old=n.p
  n.p=n.p.move_toward(dest,(73 if i==0 else 48)*dt)
  n.walk=true
  n.left=dest.x<old.x
  n.f+=old.distance_to(n.p)/9.0

func fauna_cell(key):
 var gen=RandomNumberGenerator.new()
 gen.seed=100239+key.x*12001+key.y*420013
 var animals=[]
 var anchor=Vector2(key)*600
 for i in 2:
  for attempt in 12:
   var p=anchor+Vector2(gen.randi_range(38,562),gen.randi_range(38,562))
   var b=biome(p)
   if b in [5,6] or generation_lanes(p)<10 or not valid(p):continue
   if p.distance_to(Vector2(1100,900))<525:continue
   var fox=i==0 and gen.randf()<0.7
   animals.append({"k":"animal","p":p,"home":p,"i":0 if fox else 1,"h":26 if fox else 18,"f":0.0,"phase":gen.randf()*TAU,"left":false,"walk":false,"flee":false})
   break
 return animals

func living_animals(dt):
 var here=Vector2i((player/600).floor())
 for key in wildlife.keys():
  if abs(key.x-here.x)>2 or abs(key.y-here.y)>1:wildlife.erase(key)
 for y in range(here.y-1,here.y+2):
  for x in range(here.x-2,here.x+3):
   var key=Vector2i(x,y)
   if not wildlife.has(key):wildlife[key]=fauna_cell(key)
 var visible=[]
 for group in wildlife.values():
  for a in group:
   if a.p.distance_squared_to(player)<680000:visible.append(a)
 for a in visible:
  var phase=a.phase+t*0.56
  var dest=a.home+Vector2(95*sin(phase),46*cos(phase*1.63))
  var threat=player
  var distance=player.distance_to(a.p)
  if a.i==1:
   for other in visible:
    if other.i==0 and other.p.distance_to(a.p)<distance:
     distance=other.p.distance_to(a.p)
     threat=other.p
  var fear=156 if swing>0 or dash>0 else (120 if a.i==1 else 100)
  a.flee=distance<fear
  if a.flee:dest=a.p+threat.direction_to(a.p)*125
  var old=a.p
  if a.flee or sin(phase*2.8)>-0.4 or a.p.distance_to(a.home)>145:
   var speed=(169 if a.i==0 else 147) if a.flee else (47 if a.i==0 else 33)
   var delta=old.direction_to(dest)*minf(speed*dt,old.distance_to(dest))
   a.p=move_safe(old,delta)
   if a.p==old:a.p=move_safe(old,delta.orthogonal())
  a.walk=old.distance_to(a.p)>0.01
  if a.walk:
   a.f+=old.distance_to(a.p)/(8.0 if a.i==0 else 6.0)
   if abs(a.p.x-old.x)>0.01:a.left=a.p.x<old.x

func life_step(dt):
 clock+=dt
 light_time()
 advance_people(dt)
 living_animals(dt)

func life_actors(actors):
 actors.append_array(travellers)
 for group in wildlife.values():
  for a in group:
   if abs(a.p.x-player.x)<view_size.x*0.5+64 and abs(a.p.y-player.y)<view_size.y*0.5+68:actors.append(a)

func draw_life(a):
 var f=int(a.f)%4 if a.walk else 0
 if a.k=="person":
  var visual_h=c_actor_height(a)
  c_actor_put("life"+str(8+4*a.i+f),a.p,visual_h,a.left)
  var name_tag="Ada" if a.i==0 else "Rıza"
  if (a.p.distance_to(player)<172 or (a.i==1 and s.letter)) and visible_tag(a.p):
   v23_npc_label(name_tag+(" •" if s.letter and a.i==1 else ""),a.p-Vector2(0,visual_h+15),a.p,172.0)
 else:
  var rise=[0,4,9,2][f] if a.i==1 else [0,1,0,2][f]
  var size=[18,20,16,18][f] if a.i==1 else [26,26,25,24][f]
  put("life"+str(4*a.i+f),a.p-Vector2(0,rise),size,a.left)

# Ground-projected pools draw before actors and shadows, not over their silhouettes.
func light_pools(actors):
 var strength=roundi(clampf(night+amber*0.3,0,1)*4)
 if strength==0:return
 for a in actors:
  if a.p.distance_squared_to(player)>650000:continue
  var p=a.p
  var width=0
  var height=0
  if a.k=="tree4":
   p+=Vector2(10,3)
   width=128
   height=40
  elif a.k.begins_with("house"):
   width=94
   height=32
  elif a.k in ["camp","chest"]:
   width=90
   height=32
  if width:put("env_pool"+str(strength),p+Vector2(0,height*0.5),height,false,width)

func dusk_draw(actors):
 var warm=roundi(amber*16)
 var cool=roundi(night*16)
 if warm:put("dusk"+str(warm),origin+Vector2(frame_size.x/2.0,frame_size.y),frame_size.y,false,frame_size.x)
 if cool:put("night"+str(cool),origin+Vector2(frame_size.x/2.0,frame_size.y),frame_size.y,false,frame_size.x)
 if warm+cool==0:return
 var light=night+amber*0.27
 for a in actors:
  var p=a.p
  if p.distance_squared_to(player)>650000:continue
  var glow=0
  # Small, source-anchored local glows. No false light glued to the hero.
  if a.k=="tree4":
   p+=Vector2(10,-34)
   glow=96
  elif a.k in ["camp","chest"]:
   glow=94
  elif a.k.begins_with("house"):
   p-=Vector2(0,a.h*0.25)
   glow=82
  elif a.k=="tree5":
   put("env_blue",p-Vector2(0,8),85)
  if glow:
   var size=roundi(glow*(0.48+0.50*light)+sin(t*4.6+p.x)*3)
   if art_manual_v27 and art_v23_at(a.p):
    v27_local_light(p,grid_size(size*0.84),true)
    if a.k=="tree4" and a.h==66:
     # Re-light the actual native amber glass after the dusk tint, not the lamp pole.
     var core=a.p+Vector2(12,-38)
     bar(core-Vector2(2,2),4,4,"cc8843")
     bar(core,2,2,"ffe4a2")
   else:put("env_sun",p+Vector2(0,size*0.48),size)
 if night>0.25 and biome(player) in [0,1,3,4]:
  for i in 33:
   var a=i*8.743
   var p=origin+Vector2(fposmod(a*187-origin.x+27*sin(t+a),frame_size.x+40)-20,fposmod(127*a-origin.y+15*cos(1.43*t+a),688)-20)
   if sin(a+t*2)>0.06:
    if art_v23_at(p):
     if not reduced_fx:bar(p-Vector2(2,2),6,6,"ae925f")
     bar(p,2,2,"ede0a0")
    else:
     put("env_sun",p+Vector2(0,9),18)
     bar(p,3,3,"ffffa2")

func clock_draw():
 return _hud_view.clock_draw()

func visitor_choice(n):
 if n==1:
  if menu=="ada":
   if s.letter:say("Rıza'yı köyün güney yolunda bul.")
   elif s.delivered==rest_day:say("Yarın yeni mektup var.")
   else:
    s.letter=true
    say("Mektubu tüccar Rıza'ya ulaştır.")
  elif s.letter:
   s.letter=false
   s.delivered=rest_day
   s.coin+=15
   award_xp(25)
   say("Mektup teslim edildi   +15 altın   +25 TP")
  elif s.coin>=6:
   s.coin-=6
   s.pot+=1
   say("İksir alındı.")
  else:say("6 altın gerekli.")
 menu=""
 save()

func check_life():
 var q=_qa_driver()
 if q!=null:return q.check_life()

func film_life():
 var q=_qa_driver()
 if q!=null:return q.film_life()

# Chapter I
var storyfilm=false
var storytest=false
var story_time=0.0
var before_clock=0.0
var before_cam=Vector2.ZERO
var replaying=false
var bell_echo=0.0
const FOUNTAIN=Vector2(1100,850)
const DAWN=Vector2(1100,948)
const STORY=[
 ["Yedi Mührün Sessizliği","Yedi diyar, yerin altındaki varlığı yedi çanla mühürledi.","O gece son vuruş yarıda kaldı."],
 ["Doğu Köprüsü","Köy sessizdi. Efe ile Lale bir sesin peşinden koştu.","Köprünün öbür ucuna hiç varmadılar."],
 ["Çanardı   •   Şafak","Mina seni çeşmenin yanında buldu. Adın dışında her şeyi unuttun.","Bileğindeki işaret çanla aynı. Aras, o sesi sen de duyuyorsun."]
]
const STEPS=["Mina ile konuş","Doğu korusundaki dört yaratığı yen","Boran'a iki göktaşı götür","Diken Taçlı Alageyiği yen","Mina'ya dön ve çanı çal"]
const HINTS=["Çeşmenin solunda, köy yolunda.","Doğu köprüsünü geç. Yaratıkların izini sür.","Pınar can yeniler. Kor vuruşunu güçlendirir.","Kırmızı alanı görünce kenara atıl.","Tunç dili yerine tak. Çocukları eve çağır.","Çan yeniden çalıyor. Altı mührü ara."]
const WATCH_STEPS=["Mina'dan nöbeti al","Doğu korusundaki dört tehdidi yen","Boran'a iki göktaşı götür","Koru Muhafızını yen","Mina'ya dön, nöbeti bildir"]
const WATCH_HINTS=["Çeşmenin solundaki Mina nöbeti verir.","Köprü yolunu tehditlerden temizle.","Pınar can yeniler. Kor vuruşunu güçlendirir.","Muhafızın kırmızı alanından atılarak kaç.","Çanla güvenli geçişi duyur.","Köprü güvenli. Altı mührü keşfet."]

func begin_intro(replay=false):
 replaying=replay
 before_clock=clock
 before_cam=camera.position
 menu="intro"
 story_time=0
 clear_aim()
 sound(455)
 intro_step(0)

func finish_intro():
 clock=before_clock if replaying else 192.0
 light_time()
 camera.position=before_cam if replaying else player-Vector2(0,18)
 menu="journal" if replaying else ""
 if not replaying:
  s.intro_done=true
  say("Bölüm I   •   Çanardı'nın Kayıp Çocukları")
  save()
 replaying=false

func next_scene():
 story_time=(floori(story_time/5)+1)*5.0
 intro_step(0)

func intro_step(dt):
 var old=story_time
 story_time+=dt
 if story_time>=15:
  finish_intro()
  return
 if old<8.7 and story_time>=8.7:sound(157)
 if old<10 and story_time>=10:sound(740)
 t+=dt
 routines()
 var u=story_time
 if u<10:
  clock=635.0
  camera.position=Vector2(1000+100*smoothstep(0,3,u)+686*smoothstep(3,8.8,u),815+78*smoothstep(0,7,u))
 else:
  clock=158+34*smoothstep(10,15,u)
  camera.position=Vector2(1192,855).lerp(DAWN-Vector2(0,18),smoothstep(10,15,u))
 light_time()
 advance_people(dt)
 living_animals(dt)

func children(actors):
 for i in 2:
  var p=Vector2.ZERO
  var left=false
  if menu=="intro":
   if story_time>=8.65+i*0.29:continue
   p=Vector2(860+maxf(0,story_time-2.1-i*0.29)*140,898+16*i)
  elif s.rescued:
   var phase=t*1.3+i*2.7
   p=Vector2(942+sin(phase)*88,868+cos(phase)*16)
   left=cos(phase)<0
  else:return
  actors.append({"k":"child","i":i,"p":p,"h":28,"left":left})

func echoes():
 var intro=menu=="intro"
 if not intro and bell_echo<=0 and not s.rescued:return
 var u=story_time
 if not intro or u<3.6:
  # Keep the existing story bell/echo separate from the taller fountain arch.
  var lift=64.0 if v26_big_fountain(Vector2(1100,859)) else 0.0
  var p=FOUNTAIN-Vector2(0,90+lift+sin(t*4)*4)
  if not intro or u<2.6:
   put("sun",p+Vector2(0,26),92)
   put("i8",p,38)
  if bell_echo>0 or intro:
   var w=48+int(fposmod(t,1.1)*180)
   put("wave",p+Vector2(0,w*0.22),int(w*0.52),false,w)
 elif u>=7.1 and u<10:
  var p=Vector2(1778,906)
  put("blue",p+Vector2(0,50),134)
  put("mark0_"+str(int(t*10)%12),p+Vector2(0,44),104)
  for i in 16:
   var a=i*TAU/16+t*3
   var r=12+75*absf(sin(t*2))
   bar(p+Vector2(cos(a)*r,sin(a)*r*0.55-13),4,4,"a2fcff")
 elif u>=10:
  var p=DAWN if replaying else player
  put("wave",p+Vector2(0,14),28,false,78)
  var sigil=p+Vector2(28,-21+sin(t*3)*4)
  put("blue",sigil+Vector2(0,24),52)
  put("mark0_"+str(int(t*10)%12),sigil+Vector2(0,15),32)

func intro_hud():
 return _hud_view.intro_hud()

func journal_draw():
 return _hud_view.journal_draw()

func story_guide():
 return _hud_view.story_guide()

func test_story():
 var q=_qa_driver()
 if q!=null:return q.test_story()

func film_story():
 var q=_qa_driver()
 if q!=null:return q.film_story()

var ui_demo=false
func status_panel():
 return _hud_view.status_panel()

func tail(x,y):
 return _hud_view.tail(x, y)

func speech(title,line1,line2,yes,no):
 return _hud_view.speech(title, line1, line2, yes, no)

func ambient_talk():
 return _hud_view.ambient_talk()

func preview_ui():
 var q=_qa_driver()
 if q!=null:return q.preview_ui()

# Aras shares one inventory, level and skill bar across all three paths.
var path_demo=false
var path_test=false
var progression_test=false
var inspecting=0
var reset_pending=false
var explanation=""
var rush=0.0
var cast_school=0
var swing_practice=0
var practice_serial=0
var practice_awarded={}
var rank_notice_left=0.0
var rank_notice=""
const PRACTICE_LEVELS=[0,10,35,75,130]
const PATH_POS=[
 Vector2(212,152),Vector2(320,117),Vector2(320,187),Vector2(430,117),Vector2(430,187),Vector2(533,152),Vector2(638,152),
 Vector2(212,312),Vector2(320,277),Vector2(320,347),Vector2(430,277),Vector2(430,347),Vector2(533,312),Vector2(638,312),
 Vector2(212,472),Vector2(320,437),Vector2(320,507),Vector2(430,437),Vector2(430,507),Vector2(533,472),Vector2(638,472),
 Vector2(212,232),Vector2(212,392),Vector2(96,440)]
const PATH_NAME=[
 "Kılıç yolu","Sağlam duruş","Demir ten","Derin nefes","Bilek gücü","Son direniş","Sarsılmaz",
 "Avcı yolu","Hafif adım","Keskin göz","Uzak av","Rüzgâr adımı","Seri hamle","Pusu",
 "Ayaz yolu","Şifalı öz","Buz zırhı","Soğuk kıvılcım","Çatlak buz","Kısa kış","Kırılgan güç",
 "Akın","Kar avcısı","Üç tını"]
const PATH_INFO=[
 ["Boran’ın çeliği: Üçlü Kesik.","+2 hasar; yetkinlik her basamak +1."],
 ["Azami can +20.",""],["Savunma +3.",""],["Azami can +30.",""],["Her vuruşa +4 hasar.",""],
 ["Canın yarıdan azsa","vuruşların +8 hasar verir."],["%25 daha az hasar alırsın.","Hareket hızın %10 azalır."],
 ["Koru avcısının yayı: Hızlı Atış.","%8 hareket; yetkinlik atış hızını açar."],
 ["Atılma beklemesi 0,35 sn kısalır.",""],["Her vuruşa +3 hasar.",""],
 ["150 birimden uzaktaki","hedeflere +8 hasar."],["Atılmada dokunulmazlık","+0,14 saniye."],
 ["Temel saldırı bekleme süresi","%12 azalır."],["Canı tam hedeflere +20 hasar.",""],
 ["Mina’nın ayazı: Buz Oku.","+15 can; yetkinlik donmayı uzatır."],["İksirler 25 ek can verir.",""],
 ["Savunma +2.",""],["Özel ve nihai becerilere","+5 hasar."],["Sersemlemiş hedeflere","+9 hasar."],
 ["Nihai beceri bekleme süresi","2 saniye kısalır."],["Özel ve nihai hasar +15.","%15 fazla hasar alırsın."],
 ["Atılma sonrası 2 saniye","vuruşlarına +12 hasar."],["Sersemlemiş hedefe vurunca","2 can yenilersin."],
 ["Üç yolun becerilerini aynı anda","kuşanınca vuruşlara +8 hasar."]]
const PATH_ICONS=["path0","path1","path2","path3","path4","path5","path6","path7","path8","path9","path10","path11","path12","path13","path14","path15","path16","path17","path18","path19","path20","path21","path22","path23"]
const PATH_COLOR=["f9ad57","59dba7","7fcaff","dcb4ff"]

func triad():
 return skill_ready(1) and skill_ready(2) and family(0)!=family(1) and family(0)!=family(2) and family(1)!=family(2)

func init_training(loaded):
 if not s.has("training_stage"):
  # Earlier versions already exposed all equipped skills; preserve the player's earned loadout.
  s.training_stage=3 if loaded else 0
 if not s.has("trained"):
  s.trained=[0]
  if loaded:
   for row in 3:
    var id=s.loadout[row]*3+row
    if id not in s.trained:s.trained.append(id)
 if not s.has("practice"):s.practice=[0,0,0]
 # Preserve qualification for already earned nodes without inventing practice points.
 if not s.has("known_paths"):s.known_paths=s.paths.duplicate()
 # Before V13, three roots could be simultaneously owned below the new level gates.
 # Preserve only that actual legacy simultaneous ownership, never mere respec history.
 if not s.has("legacy_roots"):
  s.legacy_roots=[]
  var permitted=1 if level()<4 else (2 if level()<7 else 3)
  if loaded and root_count()>permitted:
   for n in s.paths:
    if n in [0,7,14]:s.legacy_roots.append(n)
 # A formerly usable skill remains qualified to learn again after points are reset.
 if not s.has("known_skills"):s.known_skills=s.trained.duplicate()
 advance_training()
 role=s.loadout[0]

func new_practice_token():
 practice_serial+=1
 return practice_serial

func practice_rank(school):
 var rank=1
 for n in range(1,PRACTICE_LEVELS.size()):
  if s.practice[school]>=PRACTICE_LEVELS[n]:rank=n+1
 return rank

func earn_practice(e,school,token):
 return _combat.earn_practice(e, school, token)

func practice_gate(n):
 if n in s.known_paths:return ""
 if n in [21,22,23]:
  var schools=[0,1] if n==21 else ([1,2] if n==22 else [0,1,2])
  for school in schools:
   if practice_rank(school)<2:return ["Kılıç","Avcı","Ayaz"][school]+" yetkinliği 2 gerekli."
 elif n not in [0,7,14]:
  var required=[1,1,1,2,2,3,4][n%7]
  if practice_rank(int(n/7))<required:return "Bu yol için yetkinlik "+str(required)+" gerekli."
 return ""

func practice_label(school):
 if school==3:return "Yetkinlik   %d / %d / %d"%[practice_rank(0),practice_rank(1),practice_rank(2)]
 var rank=practice_rank(school)
 var bonus_text=["+%d hasar"%(rank-1),"-%d%% atış süresi"%((rank-1)*2),"+%.1f sn donma"%((rank-1)*0.1)][school]
 if rank==5:return "Yetk. 5/5  •  "+bonus_text
 return "Yetk. %d/5  •  %d/%d  •  %s"%[rank,s.practice[school],PRACTICE_LEVELS[rank],bonus_text]

func advance_training():
 s.training_stage=maxi(s.training_stage,mini(s.q,3))
 if s.rescued:s.training_stage=3

func root_count():
 return int(has_path(0))+int(has_path(7))+int(has_path(14))

func skill_ready(row):
 return family(row)*3+row in s.trained

func skill_blocked(school,row):
 if specialized() and school!=role:return "Başka sınıfın becerisi."
 if not has_path(school*7):return "Önce "+PATH_NAME[school*7]+" aç."
 if school*3+row in s.trained or school*3+row in s.known_skills:return ""
 if row==1 and s.training_stage<2:return "Önce koru avını tamamla."
 if row==2 and s.training_stage<3:return "Önce Boran'da özünü işle."
 if level()<row+1:return "Seviye "+str(row+1)+" gerekli."
 return ""

func learn_skill(school,row):
 var id=school*3+row
 if id not in s.trained:s.trained.append(id)
 if id not in s.known_skills:s.known_skills.append(id)

# Used only by isolated, inherited QA fixtures to exercise the pre-existing full skill mechanics.
func trained_fixture():
 var q=_qa_driver()
 if q!=null:return q.trained_fixture()

func family(row):
 return role if row==0 else s.loadout[row]

func has_path(idx):
 return idx in s.paths

func pts(idx):
 return int(has_path(idx))

func remaining():
 return maxi(0,level()-s.paths.size()-extra_spent())

func evade_time():
 return maxf(1.2,(1.55-0.35*pts(8))*(0.92 if equipped_trait()==2 else 1.0))

func ult_time():
 return 10.0-2.0*pts(19)-(deep(1)*0.5 if role==2 else 0.0)

func special_time():
 if family(1)==0 and learned(1)==2:return 3.5
 return [5.0,4.0,6.0][family(1)]

func parents(n):
 if n==21:return [0,7]
 if n==22:return [7,14]
 if n==23:return [0,7,14]
 var root=n-n%7
 return [[],[root],[root],[root+1],[root+2],[root+3,root+4],[root+5]][n%7]

func blocked(n):
 if specialized() and int(n/7)!=role:return "Başka sınıfın yeteneği."
 if has_path(n):return ""
 if n in [0,7,14]:
  if s.training_stage<1:return "Mina ile konuş ve avı üstlen."
  var required=[1,4,7][mini(root_count(),2)]
  if level()<required and n not in s.legacy_roots:return "Yeni yol için Sv. "+str(required)+" gerekli."
  if player.distance_to(FOUNTAIN)>475:return "Eğitime köyde başla."
 if n in [6,13,20] and (has_path(6) or has_path(13) or has_path(20)):return "Tek bir zirve seçebilirsin."
 var ids=parents(n)
 if n in [5,12,19]:
  if not has_path(ids[0]) and not has_path(ids[1]):return "Önce iki koldan birini ilerlet."
 else:
  for i in ids:
   if not has_path(i):return "Önce "+PATH_NAME[i]+" aç."
 var practice=practice_gate(n)
 if practice!="":return practice
 if remaining()==0:return "Yeni puan için seviye kazan."
 return ""

func path_tap(pos):
 if pos.distance_to(Vector2(1064,62))<37:
  menu=""
  return
 if abs(pos.y-570)<29 and abs(pos.x-904)<163:
  if not at_rest() or player.distance_to(FOUNTAIN)>475:
   explanation="Köyde, savaş dışında sıfırla."
   return
  if not reset_pending:
   reset_pending=true
   explanation="Tüm yol puanları geri döner."
   return
  if specialized():
   s.paths=[role*7]
   s.deep=[0,0,0]
   hp=mini(cap(),hp)
   reset_pending=false
   inspecting=role*7
   explanation="Sınıfın ve becerilerin korundu."
   save()
   return
  s.paths=[]
  role=0
  s.erase("role")
  s.loadout=[0,0,0]
  s.trained=[0]
  hp=mini(cap(),hp)
  reset_pending=false
  inspecting=0
  explanation="Puanların geri verildi."
  save()
  return
 reset_pending=false
 explanation=""
 if specialized():
  for j in 10:
   if pos.distance_to(TREE[j])<43:
    inspecting=role*7+j if j<7 else 24+j-7
    return
 for n in PATH_POS.size():
  if not specialized() and pos.distance_to(PATH_POS[n])<35:
   inspecting=n
   return
 if abs(pos.y-578)<33 and abs(pos.x-366)<130:
  open_book()
  return
 if not at_rest():
  explanation="Önce çatışmanın bitmesini bekle."
  return
 var n=inspecting
 var school=role if specialized() else int(n/7)
 if abs(pos.y-272)<31 and abs(pos.x-907)<168:
  if specialized() and n>=24:
   deepen(n-24)
   return
  if specialized() and n==role*7:
   explanation="Başlangıç sınıfın kalıcı."
   return
  if has_path(n):
   refund(n)
   return
  explanation=blocked(n)
  if explanation!="":return
  var old_cap=cap()
  s.paths.append(n)
  if n not in s.known_paths:s.known_paths.append(n)
  if n in [0,7,14]:
   learn_skill(school,0)
   if root_count()==1:
    role=school
    s.role=role
    # The unopened slots preview this path, but only the trained basic is usable.
    s.loadout=[role,role,role]
  hp=mini(cap(),hp+cap()-old_cap)
  explanation="Açıldı  •  "+PATH_NAME[n]
  sound(830)
  save()
  return
 for row in 3:
  if abs(pos.y-349-61*row)>29 or abs(pos.x-907)>171:continue
  if school==3:school=family(row)
  explanation=skill_blocked(school,row)
  if explanation!="":return
  learn_skill(school,row)
  s.loadout[row]=school
  role=s.loadout[0]
  s.role=role
  explanation=NAMES5[school*3+row]+" kuşanıldı."
  sound(635)
  save()
  return


func refund(n):
 if specialized() and extra_spent()>0:
  explanation="Önce köyde tüm puanları geri al."
  return
 if player.distance_to(FOUNTAIN)>475:
  explanation="Puanları köyde geri alabilirsin."
  return
 if n in [0,7,14]:
  for row in 3:
   if int(n/7)==family(row) and skill_ready(row):
    explanation="Önce bu yolun becerilerini çıkar."
    return
 var index=s.paths.find(n)
 s.paths.erase(n)
 for child in s.paths:
  var deps=parents(child)
  if n not in deps:continue
  if child in [5,12,19] and (has_path(deps[0]) or has_path(deps[1])):continue
  s.paths.insert(index,n)
  explanation="Önce "+PATH_NAME[child]+" geri alınmalı."
  return
 if n in [0,7,14]:
  for row in 3:
   if int(n/7)*3+row!=0:s.trained.erase(int(n/7)*3+row)
 hp=mini(hp,cap())
 explanation="Bir puan geri aldın."
 save()

func path_line(im,a,b,c):
 var steps=ceili(a.distance_to(b))
 for j in steps:
  var p=a.lerp(b,float(j)/steps)
  im.fill_rect(Rect2i(int(p.x)-2,int(p.y)-2,4,4),Color("08111e"))
 for j in steps:
  var p=a.lerp(b,float(j)/steps)
  im.fill_rect(Rect2i(int(p.x)-1,int(p.y)-1,2,2),Color(c))

var graph_id=""
var graph_tex:ImageTexture
func links():
 var signature=str(s.paths)
 if graph_id!=signature:
  if graph_tex:cpu.erase(str(graph_tex.get_instance_id())+"_700_548false")
  graph_id=signature
  var im=Image.create_empty(700,548,false,Image.FORMAT_RGBA8)
  for n in PATH_POS.size():
   var sources=parents(n)
   if sources.is_empty() or n==23:sources=[-1]
   for source in sources:
    var bright=source==-1 or has_path(source)
    var c=PATH_COLOR[int(n/7)] if bright and has_path(n) else ("958865" if bright else "465977")
    path_line(im,Vector2(96,312) if source==-1 else PATH_POS[source],PATH_POS[n],c)
  graph_tex=ImageTexture.create_from_image(im)
 put(graph_tex,origin+Vector2(350,548),548)

func draw_paths():
 return _hud_view.draw_paths()

func buy_path(n):
 tap(PATH_POS[n],3)
 tap(Vector2(907,272),3)

func verify_paths():
 var q=_qa_driver()
 if q!=null:return q.verify_paths()

func verify_combos():
 var q=_qa_driver()
 if q!=null:return q.verify_combos()

func path_film():
 var q=_qa_driver()
 if q!=null:return q.path_film()

# Ordinary touch UI route: no seeded progress, no direct XP or damage grants.
func verify_training():
 var q=_qa_driver()
 if q!=null:return q.verify_training()

# V14 | Kervan yolları
const SPECIES=[8,10,12,20,23,26,29,32,35]
const SPECIES_NAMES=["Koru kurdu","Gece kanadı","Diken Taçlı Alageyik","Kırağı Dişi","Yosun Sırt","Köz Kuyruk","Kızıl Pençe","Zehir Örümceği","Zırhlı Nöbetçi"]
const SKINS=["a8","a10","a12","beast0","beast3","beast6","mob0","mob3","mob6"]
const TACTICS=["Saldırı öncesi yana çık.","Uzakta kalır. Mermiyi yandan geç.","Boynuz kalkınca sırtına geç.","Hızlı kovalar. Atılmanı sakla.","Ağır gövdesini arkadan vur.","Menzilden ateş eder. Hareket et.","Tek tek üzerine çek.","Yaklaşırken mermiden kaç.","Yavaş vurur. Darbesi ağırdır."]
const MILL=Vector2(1096,660)
const BAZAAR=Vector2(1390,1010)
var road_test=false
var road_film=false
var ledger_page=0
var selected_stop=0
var travel_note=""
var reduced_fx=false

func stop_p(n):
 if n==0:return BAZAAR-Vector2(0,75)
 if n<=21:return raid_point(n-1)+Vector2(-78,75)
 return PLACES[n-22] if n<28 else RING[6]

func counter_pos(n):
 return BAZAAR if n==0 else (stop_p(n)+Vector2(-36,-42) if n<=21 else stop_p(n)-Vector2(0,57))

func stop_open(n):
 if n==0:return true
 if n<=21:return n-1 in s.cleared
 if n==28:return s.get("citadel",false)
 return n-22 in s.marks

func stop_name(n):
 if n==0:return "Çanardı"
 if n<=21:return "Durak "+str(n)
 return "Şafak Hisarı" if n==28 else NAMES[n-22]

func local_stop():
 if vault>=0:return -1
 if player.distance_to(BAZAAR)<145:return 0
 for i in s.cleared:
  if player.distance_to(stop_p(i+1))<158:return i+1
 for i in s.marks:
  if player.distance_to(PLACES[i])<128:return i+22
 if player.distance_to(RING[6])<128:return 28
 return -1

func grain_pos(i):
 return MILL+Vector2((-1 if i<3 else 1)*(96+60*(i%3)),0)

func harvestable(i):
 return s.harvest.get(i,-1)!=rest_day

func field_floor():
 if abs(player.x-1100)<820 and player.y>120 and player.y<1100:
  for side in [-1,1]:
   for j in 3:
    for i in 3:
     var slot=i+(3 if side>0 else 0)
     var p=grain_pos(slot)+Vector2(0,-42+24*j)
     if not harvestable(slot):
      put("roadGrain0",p,12,false,58)
      continue
     if p.distance_squared_to(player)<1350:continue
     put("roadGrain"+str(posmod(int(t*5)+i+j,6)),p,42)
 if reduced_fx:return
 if abs(player.x-1780)<850 or region_name()=="Göl kıyısı":
  for j in 4:
   var sy=floorf(player.y/300)*300+175*j-240
   var q=Vector2(river_x(sy)-58+j*26,sy)
   for l in LAKES:
    if player.distance_to(Vector2(l.x,l.y))<l.z+250:q=Vector2(l.x+cos(j*1.5+t*0.08)*l.z*0.84,l.y+sin(j*1.5+t*0.08)*l.w*0.84)
   var phase=fposmod(clock*0.29+j*0.31,1.0)
   if phase>0.35 or not water(q) or valid(q):continue
   if phase<0.21:
    var z=q+Vector2(phase*126,-32*sin(phase*PI/0.21))
    bar(z,14,6,"24628b")
    bar(z+Vector2(2,2),10,2,"bcffff")
    bar(z-Vector2(4,1),4,8,"f4a348")
   else:put("wave",q+Vector2(27,7),14,false,roundi(24+200*(phase-0.21)))
 # Wind gusts lift different material from each terrain, anchored to the game clock.
 var b=biome(player)
 var gale=sin(clock*0.13+b*1.7)
 if gale<0.43:return
 var colors=["ffe69b","b8da75","d4f7ff","b2eed3","ff973e","ffd28d","fb844e"]
 for j in int(42*(gale-0.43)):
  var p=origin+Vector2(fposmod(j*137+clock*126,frame_size.x+48)-24,fposmod(j*227+sin(t*2+j)*34,704)-24)
  bar(p,6,2,colors[b])
  bar(p+Vector2(4,2),2,2,colors[b])

func road_add(out,kind,p,h,n=0):
 if abs(p.x-camera.position.x)<view_size.x*0.5+139 and abs(p.y-camera.position.y)<view_size.y*0.5+241:
  out.append({"k":"road","part":kind,"p":p,"h":h,"id":n})

func road_actors(out):
 road_add(out,"mill",MILL,188)
 if menu=="intro":return
 if player.distance_to(MILL)<274:
  var action_here=near()
  if action_here!=null and action_here.k=="mill":label_at("Değirmen   •   %d demet"%s.grain,MILL+Vector2(0,-42))
  elif action_here!=null and action_here.k=="wheat":label_at("Biç   •   %d demet"%s.grain,action_here.p-Vector2(0,83))
 if abs(player.x-1440)<1170 and abs(player.y-900)<500:
  var tick=fposmod(clock*54.0,2320.0)
  var x=734+minf(tick,2320-tick)
  var way=1 if tick<1160 else -1
  var p=Vector2(x,900+7*sin(x*0.011))
  road_add(out,"cart",p,52,way)
  road_add(out,"carrier",p+Vector2(way*52,2),40,way)
 for n in 29:
  if not stop_open(n) or player.distance_squared_to(stop_p(n))>790000:continue
  var p=counter_pos(n)
  road_add(out,"market",p,98,n)
  if n<22:road_add(out,"flag",p+Vector2(-86,0),99,n)
  if n>0:
   var a=t*0.85+n
   road_add(out,"keeper",p+Vector2(77*sin(a),62+9*cos(a)),38,n)
   if n in s.shipments:road_add(out,"goods",p+Vector2(172,57),52,n)
  else:road_add(out,"vendor",p+Vector2(-50+sin(t*1.4)*12,13),36,n)

func paint_road(a):
 var p=a.p
 var n=a.id
 match a.part:
  "mill":
   put("roadMill",p,188)
   put("roadSail"+str(int(t*12)%24),p+Vector2(0,-10),188)
  "cart":
   put("roadCart"+str(posmod(int(clock*14)*n,8)),p,52,n<0)
  "goods":put("roadCart0",p,52)
  "keeper","vendor","carrier":
   var walk=a.part!="vendor"
   var face=n<0 if a.part=="carrier" else cos(t*0.85+n)<0
   var k=12 if a.part=="carrier" else 8
   c_actor_put("life"+str(k+(int(t*8)%4 if walk else 0)),p,c_actor_height(a),face)
  "flag":put("roadFlag"+str(int(t*7+n)%6),p,99)
  "market":
   var market_key="roadMarket"+str(biome(p))
   if abs(player.x-p.x)<78 and player.y<p.y and player.y>p.y-113:market_key+="fade"
   if art_manual_v26 and n==0 and p==BAZAAR and market_key in ["roadMarket0","roadMarket0fade"]:
    var normal=baked(market_key,tex(market_key),150,98,true,false)
    var native=v26_native_texture(market_key+"_150x98",normal)
    if art_manual_v27:native=v27_focal_texture(market_key,p,150,98,native)
    put(native,p,98,false,150)
   else:put(market_key,p,98)
   if player.distance_to(p)<184:
    v23_npc_label("Kervan  •  "+stop_name(n),p-Vector2(0,113),p,184.0)

func road_lights():
 if menu=="intro":return
 if night>0.15:
  for n in 29:
   if not stop_open(n) or player.distance_squared_to(stop_p(n))>570000:continue
   var p=counter_pos(n)
   for x in [-62,62]:
    put("env_sun",p+Vector2(x,-17),roundi(72+8*sin(t*5+n)))
   put("env_sun",p+Vector2(-72,-34),82)
 if reduced_fx or night>0.6:return
 if biome(player) in [0,1,3,4]:
  var x=fposmod(clock*98,2140)-370
  if x>1310:return
  for j in 4:
   var p=origin+Vector2(x-47*j,173+cos(t*1.3+j)*11+abs(2-j)*27)
   put("shade",p+Vector2(26,138),10,false,30)
   put("pet"+str(8+int(t*9+j)%4),p,23)

func open_ledger(page):
 clear_aim()
 menu="ledger"
 ledger_page=page
 travel_note=""
 var from=local_stop()
 selected_stop=0 if from!=0 else 1
 if from==0 and s.cleared:selected_stop=s.cleared[0]+1
 if s.cargo>0:selected_stop=s.cargo

func route_reward(n):
 return 25+zone(stop_p(n))*4

func road_action():
 var from=local_stop()
 var n=selected_stop
 if not at_rest():
  travel_note="Savaş bitince kervana dön."
  return
 if from<0:
  travel_note="Önce bir pazarın yanına gel."
  return
 if s.cargo>0:
  if from==s.cargo:
   n=s.cargo
   if n not in s.shipments:
    s.shipments.append(n)
    s.coin+=route_reward(n)
    s.pot+=1
    travel_note="Teslim edildi   +%d altın   +1 iksir"%route_reward(n)
   s.cargo=-1
   map_mark=Vector2.ZERO
   save()
  elif from==0:
   s.cargo=-1
   map_mark=Vector2.ZERO
   travel_note="Yükü pazara bıraktın."
   save()
  else:travel_note="Yükle hızlı yolculuk yapamazsın."
  return
 if from!=0 or n<1 or n>21 or not stop_open(n) or n in s.shipments:
  travel_note="Köyden mal göndermek için yeni bir pazar seç."
  return
 s.cargo=n
 map_mark=stop_p(n)
 goal_name="Yük "+str(n)
 menu=""
 say("Yük sende  •  "+stop_name(n)+" pazarına yürü")
 save()

func route_fee(from,n):
 if from<0 or n==from:return 0
 return 4+ceili(stop_p(from).distance_to(stop_p(n))/900.0)

func road_trip():
 if vault>=0:return
 var n=selected_stop
 if not at_rest() or cast>0 or local_stop()<0:
  travel_note="Savaş dışında bir pazardan yola çık."
  return
 if s.cargo>0:
  travel_note="Yükü önce teslim et veya köye geri bırak."
  return
 if not stop_open(n):
  travel_note="Önce bu durağı aç."
  return
 if local_stop()==n:
  travel_note="Zaten buradasın."
  return
 var fee=route_fee(local_stop(),n)
 if s.coin<fee:
  travel_note="Yol parası %d altın; yeterli altının yok."%fee
  return
 var previous=player
 var previous_clock=clock
 var remembered_last=s.last.duplicate()
 var remembered_clock=s.get("clock",clock)
 player=stop_p(n)
 update_cells()
 if not valid(player):
  player=previous
  update_cells()
  travel_note="Yol şu anda kapalı."
  return
 clock+=8
 s.coin-=fee
 light_time()
 if not save():
  player=previous
  update_cells()
  s.coin+=fee
  clock=previous_clock
  s.last=remembered_last
  s.clock=remembered_clock
  light_time()
  travel_note="Kayıt başarısız; yol parası alınmadı."
  return
 target=Vector2.ZERO
 map_mark=Vector2.ZERO
 focus_raid=-1
 effects.clear()
 _combat.clear_visual()
 camera.position=player-Vector2(0,18)
 inv=1.25
 menu=""
 say("Kervan  •  "+stop_name(n)+"  •  -%d altın"%fee)

func ledger_tap(p):
 if p.distance_to(Vector2(1056,69))<40:
  menu=""
  return
 if abs(p.y-73)<32:
  for i in 3:
   if abs(p.x-234-291*i)<135:
    ledger_page=i
    travel_note=""
    return
 if ledger_page==2 and abs(p.y-547)<31 and abs(p.x-576)<208:
  reduced_fx=not reduced_fx
  s.reduced_fx=reduced_fx
  if game_audio!=null and not offline:game_audio.set_preference("reduce_fx",reduced_fx)
  save()
  return
 if ledger_page!=0:return
 for n in 29:
  if abs(p.x-(143+n%5*113))<=53 and abs(p.y-(158+int(n/5)*64))<=28:
   selected_stop=n
   travel_note=""
   return
 if abs(p.x-868)<186:
  if abs(p.y-333)<30:
   map_mark=stop_p(selected_stop)
   goal_name=stop_name(selected_stop)
   menu=""
  elif abs(p.y-405)<30:road_trip()
  elif abs(p.y-477)<30:road_action()

func ledger_draw():
 return _hud_view.ledger_draw()

func test_roads():
 var q=_qa_driver()
 if q!=null:return q.test_roads()

func film_roads():
 var q=_qa_driver()
 if q!=null:return q.film_roads()

# V15 — Yedi şehir
var realm_test=false
var realm_film=false
var explorer_map=false
var room_wave=0
var room_delay=0.0
const ROOM_NAMES=["Giriş mahzeni","Nöbet galerisi","Mühür salonu"]
const VAULT_KEEPERS=["Kırık Taç","Diken Nöbetçisi","Kırağı Bekçisi","Saz Muhafızı","Kehribar Devri","Kum Yargıcı","Köz Gardiyanı"]
var waiting_foes=[]
var waiting_wild=[]
const ROOM_PACKS=[[29,35,23],[32,29,20],[20,32,35],[23,32,26],[29,23,35],[26,29,32],[35,26,20]]
const OCCUPATIONS=["Nöbetçi","İzci","Kâşif","Kayıkçı","Değirmenci","Baharatçı","Dökümcü"]

func city_inside(i):
 var delta=(player-CITIES[i]).abs()
 return delta.x<623 and delta.y<511

func landmark_point(i,j):
 if j<3:return LANDMARKS[i][j]
 return hydro[6+i]

func guide_to(i,j):
 map_mark=landmark_point(i,j)
 goal_name=[VAULT_NAMES[i],"Kule","Mezarlık",SHORE[i]][j]

func landmark_near():
 for i in 7:
  for j in 3:
   var p=LANDMARKS[i][j]
   if p.distance_squared_to(player)<115*115:
    return {"k":["enter","look","rite"][j],"i":i,"p":p}
 return null

func use_landmark(a):
 var i=a.i
 if not at_rest() or cast>0:
  say("Önce çatışmayı veya balık avını bitir.")
  return
 if a.k=="enter":
  if i in s.vaults:
   say("Bu zindanın muhafızını yendin.")
   return
  enter_room(i)
  return
 if a.k=="rite":
  if i not in s.shrines:
   s.shrines.append(i)
   sound(515)
   save()
  if i not in s.vaults:guide_to(i,0)
  say("Adak ateşi   •   Muhafızın canı %25 azalır")
 elif a.k=="look":
  if i not in s.towers:
   s.towers.append(i)
   sound(760)
   save()
  var next=2 if i not in s.shrines else (0 if i not in s.vaults else 3)
  guide_to(i,next)
  say("Gözetleme kulesi   •   "+goal_name+" işaretlendi")

func realm_actors(actors):
 for i in 7:
  var city=CITIES[i]
  if city.distance_squared_to(player)<1080000:
   for j in 8:
    var angle=t*(0.46+j*0.033)+j*3.47+i
    var f=sin(angle)
    var p=city+Vector2(-310 if j%2==0 else 310,f*282)
    if j<4:p=city+Vector2(f*(478 if j<2 else 212),[-46,45,-286,308][j])
    if j>5:p=city+Vector2((-528 if j==6 else 530),f*210)
    if valid(p):
     actors.append({"k":"citizen","p":p,"h":36+j%3*2,"i":i,"j":j,"left":cos(angle)<0,"walking":abs(f)<0.96})
   if abs(player.y-city.y)<250 and abs(player.x-city.x)<238 and not stop_open(28 if i==0 else PLACES.find(city)+22):
    label_at(CITY_TRADES[i],city-Vector2(0,110))
   for j in [-1,1]:
    actors.append({"k":"roadFlag"+str(int(t*7+i)%6),"h":83,"p":city+Vector2(j*102,-90)})
  for j in 3:
   var p=LANDMARKS[i][j]
   if player.distance_squared_to(p)>380000:continue
   var completed=i in [s.vaults,s.towers,s.shrines][j]
   var caption=[VAULT_NAMES[i],"Gözetleme kulesi","Atalar mezarlığı"][j]
   if player.distance_to(p)<270:label_at(caption+("  •  Tamam" if completed else ""),p+Vector2(0,55))
   if j==0 and not completed:
    put("blue",p-Vector2(0,16),94+int(8*sin(t*4)))
    put("wave",p+Vector2(0,14),33,false,97)
   if j==1:
    actors.append({"k":"roadFlag"+str(int(t*8+i)%6),"h":76,"p":p+Vector2(93,-68)})
   if j==2:
    if completed:actors.append({"k":"camp","p":p-Vector2(0,37),"h":28})
    for r in 10:
     var a=t*0.92+r*TAU/10
     var q=p+Vector2(160*cos(a),82*sin(a)-34+sin(t*3+r)*14)
     put("env_sun" if completed else "env_blue",q,27)
     bar(q-Vector2(0,14),4,4,"ffdfa1" if completed else "9afbfe")

func draw_citizen(a):
 var f=int(t*7+a.j)%4 if a.walking else 0
 var kind=(a.i+a.j)%4
 var key="w"+str(8+kind*4+f) if kind<=1 else "life"+str(8+(kind-2)*4+f)
 c_actor_put(key,a.p,c_actor_height(a),a.left)
 if a.p.distance_to(player)<111 and a.j%2==0:v23_npc_label(OCCUPATIONS[a.i],a.p-Vector2(0,c_actor_height(a)+16),a.p,111.0)

func atlas_discovery():
 ink("Kule %d/7    •    Adak %d/7    •    Zindan %d/7"%[s.towers.size(),s.shrines.size(),s.vaults.size()],649,29,1,497)
 ink("×",968,30)
 for i in 7:
  var p=to_map(CITIES[i])
  put("cityBlock"+str(i*3+1),origin+p+Vector2(0,14),32)
  for j in 4:
   var q=to_map(landmark_point(i,j))
   var icon=["cityVault"+str(i),"cityTower"+str(i),"cityStone"+str(i),"wave"][j]
   put(icon,origin+q+Vector2(0,14),29,false,35 if j==3 else 0)
   if j<3 and i in [s.vaults,s.towers,s.shrines][j]:jewel(q.x+13,q.y-10,"61ffd6")
 # Each name uses the clear space next to its own settlement. Draw after icons
 # so nearby landmarks never cover letters; their positions and hit areas stay fixed.
 var title_offsets=[Vector2(0,-34),Vector2(0,-34),Vector2(-31,-32),Vector2(-10,-42),Vector2(-18,29),Vector2(-17,-44),Vector2(-13,-34)]
 for i in 7:
  var p=to_map(CITIES[i])+title_offsets[i]
  ink(CITY_NAMES[i],p.x,p.y,1,106)
 var spot=to_map(player)
 if ui_motion:put("blue",origin+spot+Vector2(0,13+menu_bob(2)),26+menu_bob(4))
 jewel(spot.x,spot.y,"54ffff")
 if map_mark!=Vector2.ZERO:put("target",origin+to_map(map_mark)+Vector2(0,12),24)
 for j in 4:
  var x=262+187*j
  put(["cityVault1","cityTower0","cityStone3","wave"][j],origin+Vector2(x-24,626),28)
  ink(SPOTS[j],x+41,613,0,107)

func reset_room_fx():
 return _combat.reset_room_fx()

func enter_room(i):
 if vault>=0 or i in s.vaults:return
 reset_room_fx()
 vault=i
 room_center=LANDMARKS[i][0]
 room_wave=0
 room_stage=0
 room_delay=0.75
 waiting_foes=foes
 waiting_wild=wild
 wild=[]
 foes=[]
 player=room_center+Vector2(0,144)
 camera.position=room_center
 map_mark=Vector2.ZERO
 say("Üç oda   •   Güney geçidinden çıkabilirsin")

func leave_room():
 if vault<0:return
 var done=room_wave==3
 reset_room_fx()
 foes=waiting_foes
 wild=waiting_wild
 waiting_foes=[]
 waiting_wild=[]
 player=room_center
 vault=-1
 camera.position=player-Vector2(0,18)
 inv=1.3
 update_cells()
 say("Zindan temizlendi" if done else "Zindandan ayrıldın.")
 save()

func advance_room():
 if vault<0 or room_wave<=room_stage or room_wave>=3:return
 if player.distance_to(room_center+Vector2(0,-185))>=105:return
 reset_room_fx()
 room_stage=room_wave
 room_delay=0.65
 player=room_center+Vector2(0,144)
 camera.position=room_center
 inv=0.70
 say(ROOM_NAMES[room_stage]+"   •   Hazırlan")
 sound(515)

func room_step(dt):
 return _combat.room_step(dt)

func wave_defeated():
 return _combat.wave_defeated()

func room_floor():
 if frame_size.x>1280 or frame_size.y>704:full_bar(0,frame_size.y,"110d14")
 var hall_key="vaultHall%d_%d"%[vault,room_stage]
 if art_manual_v25 and vault==1 and room_stage in [0,1,2]:
  var candidate="v25VaultHall1_%d"%room_stage
  if ResourceLoader.exists("res://art/"+candidate+".png"):
   var hall=tex(candidate)
   if hall!=null and hall.get_size()==Vector2(640,352):hall_key=candidate
 put(hall_key,room_center+Vector2(0,352),704,false,1280)
 var opened=room_wave>room_stage
 put("vaultGate%d_%d"%[vault,int(opened)],room_center+Vector2(0,-154),124)
 put("vaultGate%d_1"%vault,room_center+Vector2(0,260),124)
 for side in [-1,1]:
  for direction in [-1,1]:
   var p=room_center+Vector2(side*452,direction*206)
   if vault==1:
    put("vaultTorch1_"+str(posmod(int(t*7)+side,3)),p+Vector2(0,28),70)
   else:
    put("env_sun",p,82+int(5*sin(6*t+side)))
    put("pet"+str(12+int(t*10)%4),p-Vector2(0,15),24)
 if opened:
  put("blue",room_center+Vector2(0,-145),84)
  label_at("Çıkış" if room_wave==3 else "Sonraki oda ↑",room_center+Vector2(0,-115))
 if room_wave==3:
  put("blue",room_center+Vector2(0,90),132)
  put("war5",room_center+Vector2(0,24),64)

func check_realms():
 var q=_qa_driver()
 if q!=null:return q.check_realms()

func film_realms():
 var q=_qa_driver()
 if q!=null:return q.film_realms()

# V16 • One discipline per new character. Legacy mixed paths keep their own rules.
var origin_test=false
var origin_film=false
var preview=0
const RELICS=["Kor Kılıcı","Çelik Zırh","Aslan Mührü","Koru Yayı","İzci Derisi","Şahin Gözü","Ayaz Asası","Buz Cübbesi","Ay Taşı"]
const TREE=[Vector2(134,270),Vector2(258,164),Vector2(258,358),Vector2(405,164),Vector2(405,358),Vector2(519,270),Vector2(626,270),Vector2(231,487),Vector2(395,487),Vector2(559,487)]
const DEEP_NAMES=[["Ağır bitiriş","Çelik yürek","İnfaz"],["Uzun menzil","Seri atış","Son ok"],["Buz çatlağı","Ebedî kış","Ayaz darbesi"]]
const DEEP_DESC=[["Üçüncü vuruşa +3 hasar","Azami can +8"],["180 birim ötesine +2 hasar","Atış beklemesi %2,5 kısalır"],["Sersemleyen hedefe +3 hasar","Nihai beklemesi 0,5 sn kısalır"]]
const MAX_RANK=[4,4,5]
func specialized():
 return s.has("discipline")

func gear_name(a):
 if a.has("heirloom"):return HEIRLOOM[a.heirloom]
 return RELICS[a.school*3+a.slot] if a.has("school") else SLOT[a.slot]

func gear_key(a):
 if a.has("heirloom"):return "oathLoot"+str(a.heirloom)
 return "relic"+str(a.school*3+a.slot) if a.has("school") else "war"+str(6+a.slot)

func deep(j):
 return s.deep[j] if specialized() else 0

func extra_spent():
 return deep(0)+deep(1)+deep(2)

func deep_gate(j):
 if deep(j)>=MAX_RANK[j]:return "En yüksek rütbe."
 if not has_path(role*7+6):return "Önce zirve yeteneğini aç."
 if level()<8+j*2:return "Seviye "+str(8+j*2)+" gerekli."
 if remaining()<=0:return "Yeni puan için seviye kazan."
 return ""

func deepen(j):
 explanation=deep_gate(j)
 if explanation!="":return
 var old=cap()
 s.deep[j]+=1
 hp+=cap()-old
 sound(856)
 save()

func choose_origin():
 if menu!="origin" or specialized():return
 role=preview
 s.role=role
 s.discipline=role
 s.onboarding=0
 if not s.has("difficulty"):s.difficulty=1
 onboarding_distance=0.0
 s.deep=[0,0,0]
 s.paths=[role*7]
 s.loadout=[role,role,role]
 s.trained=[role*3]
 learn_skill(role,0)
 if role*7 not in s.known_paths:s.known_paths.append(role*7)
 for j in 3:
  var a={"slot":j,"power":[2,1,6][j],"school":role,"grade":0,"lv":1}
  if s.equipped[j]==null:s.equipped[j]=a
  else:s.pack.append(a)
 hp=cap()
 menu=""
 save()
 if not s.intro_done:begin_intro()

func draw_origin():
 return _hud_view.draw_origin()

func draw_discipline():
 return _hud_view.draw_discipline()

func snap_class(tag):
 var q=_qa_driver()
 if q!=null:return q.snap_class(tag)

func check_origin():
 var q=_qa_driver()
 if q!=null:return q.check_origin()

func check_persistence():
 var q=_qa_driver()
 if q!=null:return q.check_persistence()

func rare_count():
 if not specialized():return 0
 var result=0
 for a in s.equipped:
  if a!=null and a.get("school",-1)==role and a.grade>=1:result+=1
 return result

func set_rank():
 return maxi(0,rare_count()-1)

# Keep the silhouette, skin and metal intact. Change cloth highlights per armor.
func dressed(key):
 if not specialized() or s.equipped[1]==null:return key
 var armor=s.equipped[1]
 if armor.grade==0 or armor.get("school",-1)!=role:return key
 var name_key="heroFabric"+str(armor.grade)+"_"+key
 if cache.has(name_key):return name_key
 var im=tex(key).get_image().duplicate()
 im.convert(Image.FORMAT_RGBA8)
 var data=im.get_data()
 var accent=Color(["ffffff","5ccfff","c47aff","ffbb42"][armor.grade])
 for k in range(0,data.size(),4):
  if data[k+3]<50:continue
  var r=int(data[k])
  var g=int(data[k+1])
  var b=int(data[k+2])
  var cloth=[r>g*1.7 and r>b*1.28 and b>=g*0.81,g>r*1.22 and g>b*1.15,b>r*1.33 and b>g*1.31][role]
  if not cloth:continue
  var lum=maxi(r,maxi(g,b))
  data[k]=roundi(lum*accent.r)
  data[k+1]=roundi(lum*accent.g)
  data[k+2]=roundi(lum*accent.b)
 cache[name_key]=ImageTexture.create_from_image(Image.create_from_data(im.get_width(),im.get_height(),false,Image.FORMAT_RGBA8,data))
 return name_key

var film_initial={}
func film_origin():
 var q=_qa_driver()
 if q!=null:return q.film_origin()

# V17 • The three travelling teachers
var oath_test=false
var oath_film=false
var oath_local=false
var oath_city=false
var oath_token=-1
var specialization_pending=0
var arrow_cycle=0
const COURT=Vector2(1100,1118)
const MASTERS=["Kılıç ustası Turgan","İzci Suna","Ayaz bilgesi İlya"]
const EXAMS=["Üçüncü darbe","Sessiz menzil","Donuk yankı"]
const HEIRLOOM=["Kor Yüreği","Rüzgâr Gözü","Kış Mührü"]
const REQUIRED=[3,5,4]
const OATH_TITLES=[["Can özü","Çelik adım"],["İkiz ok","Delici kiriş"],["Kırağı bağı","Buz akışı"]]
const OATH_TEXT=[
 [["Üçüncü kılıç darben","isabet ederse 8 can kazan."],["Atılmadan sonra 1,4 sn","yarı hasar al."]],
 [["Her üç temel atışta bir","ikinci, daha zayıf bir ok at."],["Oklar deler. Sonraki","hedeflere +%25 ok hasarı."]],
 [["Aynı hedefe tekrar vur,","dondur. Bekleme 3 sn."],["Her temel isabetle özel","beklemeyi 0,4 sn azalt."]]]
const TASK_TEXT=[["Üçlü Kesik ile üç kez son darbeyi isabet ettir.","Saldırıyı basılı tut. Her komboda bir isabet sayılır."],["En az 150 birim uzaktan beş temel ok isabet ettir.","Hedef yaklaşmadan geri çekil. Mesafe isabette ölçülür."],["Aynı düşmana 2 saniye içinde tekrar Buz Oku isabet ettir.","İlk ok hedefi işaretler. Dört takip isabeti gerekir."]]
const MENTOR_LINE=["Kılıcı kaldırmak kolay. Son darbeyi boşa savurma.","İyi bir avcı, avıyla arasındaki boşluğu korur.","Bir kar tanesi erir. İkincisi yere tutunur."]

func oath_active(i,choice):
 return role==i and s.oaths[i]==choice

func school_site():
 return CITIES[role]+Vector2(0,126)

func master_position(city):
 var p=school_site() if city else COURT
 return p+Vector2(sin(t*0.81)*32,cos(t*1.62)*5)

func mentor_near():
 for city in [false,true]:
  var p=master_position(city)
  if player.distance_to(p)<86:return {"k":"mentor","p":p,"city":city}
 return null

func oath_actors(out):
 for city in [false,true]:
  var p=master_position(city)
  if p.distance_to(camera.position)>820+(view_size.x-DESIGN_SIZE.x)*0.5:continue
  var anchor=school_site() if city else COURT
  var stone=anchor+Vector2(76,-9)
  put("oathRug"+str(role),anchor+Vector2(2,36),80,false,188)
  out.append({"k":"roadFlag"+str(int(t*6+role)%6),"h":83,"p":anchor+Vector2(-75,-8)})
  out.append({"k":"oathStone"+str(role*4+int(t*6)%4),"p":stone,"h":108})
  out.append({"k":"mentor","city":city,"p":p,"h":48})
  if not reduced_fx:
   for j in 8:
    var a=t*1.6+j*PI/4
    bar(anchor+Vector2(56*cos(a),14*sin(a)-10),4,4,PATH_COLOR[role])

func paint_master(a):
 var f=int(t*6)%4 if abs(cos(t*0.81))>0.23 else 0
 c_actor_put("guideMaster"+str(role*4+f),a.p,c_actor_height(a),cos(t*0.81)<0)
 if a.p.distance_to(player)<318:
  var ready=s.trials[role]>=REQUIRED[role]
  var symbol="!" if (s.trials[role]<0 or ready and a.city and s.oaths[role]==0) else ""
  v23_npc_label(MASTERS[role]+" "+symbol,a.p-Vector2(0,c_actor_height(a)+26),a.p,188.0)
  if symbol!="":put("sun",a.p-Vector2(0,42),28)

func oath_hit(e,token):
 return _combat.oath_hit(e, token)

func exam_count():
 return "%d / %d"%[maxi(0,s.trials[role]),REQUIRED[role]]

func can_bind():
 return oath_local and oath_city and s.trials[role]>=REQUIRED[role]

# Late, permanent character choice. Older records keep none until confirmed.
const SPECIALIZATION_NAMES=["Atılım","Direnç"]
const SPECIALIZATION_TEXT=[["Atılma hızı ve mesafesi +%6.","Bekleme ve dokunulmazlık değişmez."],["Alınan son hasar en çok %8 azalır.","Küçük hasarlarda yuvarlama uygulanır."]]

func specialization_eligible()->bool:
 return level()>=10 and s.trials[role]>=REQUIRED[role]

func active_specialization()->int:
 var choice=int(s.get("specialization",0))
 return choice if choice>0 and specialization_eligible() else 0

func can_choose_specialization()->bool:
 return specialization_eligible() and s.get("specialization",0)==0 and oath_local and oath_city and vault<0 and player.distance_to(master_position(true))<86 and at_rest() and cast<=0 and not save_unavailable and not save_warning

func open_specialization():
 if not specialization_eligible():return
 specialization_pending=0
 menu="specialization"

func close_specialization():
 specialization_pending=0
 menu="oath"

func specialization_tap(pos):
 if pos.distance_to(Vector2(990,98))<39 or (abs(pos.x-576)<210 and abs(pos.y-565)<25):
  close_specialization()
  return
 if not can_choose_specialization():return
 if abs(pos.y-340)<74:
  for j in 2:
   if abs(pos.x-387-j*378)<175:specialization_pending=j+1
  return
 if specialization_pending==0 or abs(pos.x-576)>210 or abs(pos.y-514)>27:return
 var had=s.has("specialization")
 s.specialization=specialization_pending
 if not save():
  if had:s.specialization=0
  else:s.erase("specialization")
  return
 specialization_pending=0
 menu=""
 sound(795)
 say(SPECIALIZATION_NAMES[s.specialization-1]+"   •   Kalıcı uzmanlık")

func oath_tap(pos):
 if specialization_eligible() and abs(pos.x-576)<210 and abs(pos.y-562)<24:
  open_specialization()
  return
 if pos.distance_to(Vector2(990,98))<39:
  menu="" if oath_local else "journal"
  return
 if can_bind() and abs(pos.y-378)<74:
  for j in 2:
   if abs(pos.x-387-j*378)>174:continue
   var first=s.oaths[role]==0
   s.oaths[role]=j+1
   arrow_cycle=0
   if first:
    var seal=roll_item(maxi(5,level()),2,2,false)
    seal.heirloom=role
    seal.locked=true
    reward_item(seal)
    award_xp(85)
   menu=""
   sound(795)
   say(OATH_TITLES[role][j]+"   •   Yemin etkin")
   save()
   return
 if abs(pos.x-576)>220 or abs(pos.y-514)>32:return
 menu=""
 if oath_local and s.trials[role]<0:
  s.trials[role]=0
  say("Sınav başladı   •   "+MASTERS[role])
  sound(525)
  save()
 elif not can_bind():
  if vault>=0:
   say("Yol tarifi için önce zindandan çık.")
   return
  var ready=s.trials[role]>=REQUIRED[role]
  if s.trials[role]>=0 and not ready:
   say(EXAMS[role]+"   •   "+exam_count())
   return
  map_mark=school_site() if ready else COURT
  goal_name=CITY_NAMES[role] if ready else MASTERS[role]

func draw_oath():
 return _hud_view.draw_oath()

func start_teacher_test(i):
 var q=_qa_driver()
 if q!=null:return q.start_teacher_test(i)

func check_oaths():
 var q=_qa_driver()
 if q!=null:return q.check_oaths()

func oath_reload():
 var q=_qa_driver()
 if q!=null:return q.oath_reload()

func exam_hud():
 return _hud_view.exam_hud()

func film_oaths():
 var q=_qa_driver()
 if q!=null:return q.film_oaths()

