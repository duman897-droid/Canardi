extends SceneTree
# Test only. Real game draw, simulation & input; matched deterministic screenshot fixture.
# No production render changes, QA guards bypass or real user file writes.
var w
var vp: SubViewport
var out = ""
var mode = ""
var suite = ""
var failures = 0
var checks = 0
var records = {}

func _initialize():
 call_deferred("run")

func check(name: String, ok: bool):
 checks += 1
 if not ok: failures += 1
 print(("PASS " if ok else "FAIL ")+name)

func touch(button: int):
 var e = InputEventScreenTouch.new()
 e.index = 9
 e.position = w.button_screen(button)
 e.pressed = true
 w._input(e)
 e.pressed = false
 w._input(e)

func setup():
 w = load("res://World.tscn").instantiate()
 vp.add_child(w)
 w.set_process(false)
 w.offline = true
 w.menu = ""
 w.s.role = 0
 w.role = 0
 w.s.intro_done = true
 w.s.q = 2
 w.s.round = 1
 w.s.rescued = false
 w.s.tips = false
 w.s.onboarding = 4
 w.s.coin = 37
 w.s.ore = 2
 w.s.leaf = 3
 w.s.pot = 2
 w.s.xp = w.threshold(4)
 w.s.equipped = [null,null,null]
 w.sprint = false
 w.roll.seed = 851
 w.hp = w.cap()

func reset_scene(p: Vector2, clock: float = 303.0, time: float = 4.0):
 if w.vault >= 0:
  w.leave_room()
 w.reset_room_fx()
 w.menu = ""
 w.t = time
 w.clock = clock
 w.light_time()
 w.life = 0
 w.note_left = 0
 w.rank_notice_left = 0
 w.inv = 0
 w.cast = 0
 w.pose = 0
 w.cooldown = 0
 w.chain = 0
 w.evade = 0
 w.vortex = 0
 w.ultimate = 0
 w.facing = Vector2.DOWN
 w.moving = false
 w.sprint = false
 w.hp = w.cap()
 w.s.pot = 2
 w.position_test(p)
 w.foes.clear()
 w.wild.clear()
 w.shots.clear()
 w.bolts.clear()
 w.delayed.clear()
 w.camera.position = p-Vector2(0,18)
 # Record actual logical state again after fixture materialization.
 w.clock = clock
 w.light_time()
 w.t = time

func hero_alpha(name: String):
 # Standing hero has physical w0 source at role0 / down facing. Obtain exact
 # pose alpha from the real renderer cache, not a hand-chosen image rectangle.
 var candidates = []
 for key in w.pixel_art:
  if str(key).begins_with("v21_actor_w0_") and str(key).contains("_false"):
   candidates.append(key)
 # Prefer current flag-specific cache, so crossing from pilot to other region
 # cannot hide contamination by accidentally sampling the wrong mask.
 var selected = ""
 var wants_pilot = mode=="on" and w.has_method("art_v23_at") and w.art_v23_at(w.player)
 for key in candidates:
  if (str(key).ends_with("_v23n"+str(w.art_v23_night_tier(w.player))) if wants_pilot else not str(key).contains("_v23n")):
   selected = key
   break
 if selected=="":
  print("ALPHA_MASK_UNAVAILABLE ",name," ",candidates)
  return {}
 var tex = w.pixel_art[selected]
 var im: Image = tex.get_image()
 var size = im.get_size()*w.GRID
 var top = (w.player-Vector2(size.x*0.5,size.y)).round().snapped(Vector2(w.GRID,w.GRID))
 var screen = Vector2i(top-w.frame_origin)
 var rgba = Image.create_empty(im.get_width(),im.get_height(),false,Image.FORMAT_RGBA8)
 for y in im.get_height():
  for x in im.get_width():
   if im.get_pixel(x,y).a>0.05:
    rgba.set_pixel(x,y,Color.WHITE)
 rgba.resize(size.x,size.y,Image.INTERPOLATE_NEAREST)
 check("actual hero alpha "+name,rgba.save_png(out+"/"+name+"_alpha.png")==OK)
 return {"mask_file":name+"_alpha.png","x":screen.x,"y":screen.y,"w":size.x,"h":size.y,"cache_key":selected}

func health_rect():
 return Rect2i(Vector2i((w.hero_health_anchor-Vector2(22,69 if w.c_character_pilot(w.hero_health_anchor) else 53)).snapped(Vector2(w.GRID,w.GRID))-w.frame_origin),Vector2i(44,8))

func count_health_border(r:Rect2i):
 # Full 44×8 border shape, not a single matching background pixel.
 # First and final horizontal rows are the original opaque #101522.
 if r.position.x<0 or r.position.y<0 or r.end.x>w.frame.get_width() or r.end.y>w.frame.get_height():
  return -1
 var hits = 0
 for y in [r.position.y,r.position.y+1,r.end.y-2,r.end.y-1]:
  for x in range(r.position.x,r.end.x):
   var c:Color=w.frame.get_pixel(x,y)
   if c.r8==16 and c.g8==21 and c.b8==34:hits += 1
 return hits

func capture(name: String, expected_bar: int = -1, mask: bool = false):
 w.frame.fill(Color(0,0,0,0))
 w.display()
 check("actual engine PNG "+name,w.frame.save_png(out+"/"+name+".png")==OK)
 var r = health_rect()
 var hits = count_health_border(r)
 if expected_bar==1:
  check("visible HP bar "+name,hits>=160)
 elif expected_bar==0:
  check("hidden HP bar "+name,hits<40)
 var rec = {"player":[w.player.x,w.player.y],"origin":[w.frame_origin.x,w.frame_origin.y],"viewport":[w.frame_size.x,w.frame_size.y],"hour":w.hour,"clock":w.clock,"t":w.t,"hp":w.hp,"cap":w.cap(),"bar_border":hits,"bar_rect":[r.position.x,r.position.y,r.size.x,r.size.y],"at_rest":w.at_rest(),"swing":w.swing,"combat_time":w.combat_time,"vault":w.vault}
 if mask:
  var info = hero_alpha(name)
  check("alpha sampling available "+name,not info.is_empty())
  rec["actor"]=info
 records[name]=rec
 print("VISUAL ",name," ",JSON.stringify(rec))

func verify_inn_sign():
 var use_new=mode=="on"
 var key="innSignV23" if use_new else "innSign"
 var source:Image=w.tex(key).get_image().duplicate()
 var size=Vector2i(40,40) if use_new else Vector2i(32,36)
 source.resize(size.x,size.y,Image.INTERPOLATE_NEAREST)
 var anchor=w._inn.DOOR-Vector2(44,96) if use_new else w._inn.DOOR-Vector2(53,48)
 var top=Vector2i((anchor-Vector2(size.x*0.5,size.y)).round().snapped(Vector2(w.GRID,w.GRID))-w.frame_origin)
 var opaque=0
 var mismatches=0
 var colors={}
 for y in size.y:
  for x in size.x:
   var a=source.get_pixel(x,y)
   if a.a8!=255:continue
   var c=w.frame.get_pixel(top.x+x,top.y+y)
   opaque+=1
   if c!=a: mismatches+=1
   colors[c.to_rgba32()]=true
 check("actual sign sprite opaque source pixels "+key,opaque>900 and mismatches==0)
 print("SIGN_PROOF ",key," ",JSON.stringify({"rect":[top.x,top.y,size.x,size.y],"opaque":opaque,"mismatches":mismatches,"unique":colors.size()}))

func verify_actual_cover():
 if mode!="on":return
 var found=0
 for a in w.props:
  var k=str(a.k)
  if not k.begins_with("crown") or not w.art_v23_at(a.p):continue
  var h=int(a.h)
  var gust=roundi(2.6*sin(w.t*2.5-a.p.x*0.012)+1.4*sin(w.t*4-a.p.y*0.015))
  if not w.pilot_cover_hit(k,a.p,h,gust,w.player,true):continue
  var cover_key=k+"cover"+str(gust)
  var normal_key=k+"_"+str(gust)
  if not w.cache.has(cover_key):continue
  # Actual renderer cache: the covered variant must have traversed baked().
  var covered_count=0
  for cache_key in w.pixel_art.keys():
   if str(cache_key).begins_with(cover_key+"@") and str(cache_key).contains("@v23"):covered_count+=1
  if covered_count==0:continue
  var normal:Image=w.tex(normal_key).get_image()
  var faded:Image=w.tex(cover_key).get_image()
  var lower_changed=0
  var upper_faded=0
  var lower_nonzero=0
  for y in normal.get_height():
   for x in normal.get_width():
    var c=normal.get_pixel(x,y)
    var f=faded.get_pixel(x,y)
    if float(y)/normal.get_height()>0.83:
     if c.a8>0:lower_nonzero+=1
     if c!=f:lower_changed+=1
    elif c.a8-f.a8>16:upper_faded+=1
  found+=1
  check("actual sampled crown alpha only, roots untouched "+cover_key,upper_faded>0 and lower_nonzero>0 and lower_changed==0)
  print("COVER_PROOF ",JSON.stringify({"key":cover_key,"anchor":[a.p.x,a.p.y],"hero":[w.player.x,w.player.y],"raw_lower_nonzero":lower_nonzero,"raw_lower_changed":lower_changed,"upper_faded":upper_faded,"cached_v23_variants":covered_count}))
 check("actual existing tree cover path selected",found>0)

func local():
 # Exact V22-D previous square anchor/t and known scarf overlay. Full life is
 # intentionally a fixture; actual input/attack/damage paths below also tested.
 reset_scene(Vector2(1104,920))
 check("square legal",w.valid(w.player))
 check("square full at rest",w.hp==w.cap() and w.at_rest())
 capture("square_full",0 if mode=="on" else 1,true)
 # Existing V22-D reference 01_square had 31hp missing; capture matched HP.
 w.hp=w.cap()-31
 capture("square_hurt",1,true)
 # Normal potion button restores 31HP (no simulated setter for recovery).
 var old_pot=w.s.pot
 touch(3)
 check("normal potion restores full HP",w.hp==w.cap() and w.s.pot==old_pot-1)
 capture("square_healed",0 if mode=="on" else 1)
 # Actual input attack while fullHP, before any contact damage.
 touch(0)
 check("normal touch attack started at full HP",w.hp==w.cap() and w.swing>0 and not w.at_rest())
 capture("square_attack_full",1)
 # The known t4 defect is a 16:9 screen-particle phase. At 20:9 t4 does
 # not overlap the same alpha silhouette; additional source-formula-selected
 # t=464/120 (j24 at x734,y324) is the positive control, never replacing t4.
 if vp.size.x==1440:
  reset_scene(Vector2(1104,920),303.0,464.0/120.0)
  capture("square_wide_overlap",0 if mode=="on" else 1,true)
 # Existing forest fixture, no gameplay assertions for forced picture coordinates.
 reset_scene(Vector2(3820,1100))
 check("forest center legal",w.valid(w.player))
 capture("forest_day",0 if mode=="on" else 1,true)
 w.clock=630.0
 w.light_time()
 capture("forest_night",0 if mode=="on" else 1,true)
 w.clock=303.0
 w.light_time()
 # Create an ordinary existing enemy and let actual AI issue / resolve a legal
 # attack; verify genuine HP decrement (not manual assignment).
 var pos=Vector2.ZERO
 for v in [Vector2(40,0),Vector2(0,40),Vector2(-40,0),Vector2(0,-40),Vector2(24,24),Vector2(-24,-24)]:
  var q=w.player+v
  if w.valid(q) and w.projectile_barrier(q,w.player)>1.0:
   pos=q
   break
 check("near enemy legal fixture",pos!=Vector2.ZERO)
 if pos!=Vector2.ZERO:
  w.spawn(8,pos.x,pos.y,100)
  var enemy=w.foes.back()
  var hp_before=w.hp
  # No movement, preserve normal controller simulation path at 60Hz.
  var n=0
  while n<180 and w.hp==hp_before:
   w.t+=1.0/60
   w.game(1.0/60,Vector2.ZERO,false)
   n+=1
  check("enemy executed actual windup & dropped HP",w.hp<hp_before and enemy.turn>0 and w.combat_time>0)
  print("REAL_DAMAGE ",hp_before," -> ",w.hp," ticks=",n," enemy_turn=",enemy.turn)
  capture("forest_real_damage",1)
 # Bridge and tavern exterior ensure scoped rendering; use known valid points.
 reset_scene(Vector2(1780,900))
 check("bridge legal",w.valid(w.player))
 capture("bridge_day",0 if mode=="on" else 1,true)
 reset_scene(Vector2(800,1216))
 check("inn exterior legal",w.valid(w.player))
 capture("inn_portrait",0 if mode=="on" else 1,true)
 verify_inn_sign()
 verify_actual_cover()
 w.hp=w.cap()-31
 capture("inn_hurt",1)
 # Indoor entry is actual action, and captures independent draw pipeline.
 check("inn actual near context",w.near()!=null and w.near().k=="inn")
 touch(4)
 # If hp repair sign affects gate, existing fixture still allows entry at damaged hp.
 check("normal inn button enters",w._inn.active and w.vault==-1)
 if w._inn.active:
  w.frame.fill(Color(0,0,0,0))
  w.display()
  check("actual engine PNG inn_inside",w.frame.save_png(out+"/inn_inside.png")==OK)
  records["inn_inside"]={"viewport":[w.frame_size.x,w.frame_size.y],"hp":w.hp,"cap":w.cap(),"outside_player":[w.player.x,w.player.y],"inn_position":[w._inn.position.x,w._inn.position.y]}
  w.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
  check("normal back exits inn",not w._inn.active and w.valid(w.player))
 
func choose_valid_center(c:Vector2)->Vector2:
 # Deterministic ordinary walkability sample, no change of map or terrain.
 w.position_test(c)
 for radius in [0,48,96,160,232]:
  for i in 8:
   var p=(c+Vector2.from_angle(i*TAU/8)*radius).snapped(Vector2(2,2))
   if w.valid(p) and not w.pilot_world_area(p):
    return p
 return Vector2.INF

func remote():
 # All seven capital centers are distant from local pilot rectangle; sample
 # every regional palette and all vault rooms except Kök Labirenti. These are
 # matched disjoint render fixtures, NOT claims of traversing all world tiles.
 for i in w.CITIES.size():
  var p=choose_valid_center(w.CITIES[i])
  check("remote city legal & outside pilot "+str(i),p!=Vector2.INF)
  if p==Vector2.INF:continue
  reset_scene(p)
  if mode=="on":
   check("art scope off at city "+str(i),not w.art_v23_at(w.player))
  capture("city_%d_day"%i,1)
  w.clock=630;w.light_time()
  capture("city_%d_night"%i,1)
  # Attack and damage HUD scope in same remote city not silently inherited.
  w.hp=w.cap()-31
  capture("city_%d_hurt"%i,1)
  if i==6:break
 for i in range(7):
  if i==1:continue
  reset_scene(w.LANDMARKS[i][0])
  w.s.vaults.erase(i)
  w.enter_room(i)
  check("remote vault entered "+str(i),w.vault==i)
  if mode=="on":
   check("art scope off at vault "+str(i),not w.art_v23_at(w.player))
  # Direct room-stage fixture only (actual progression QA belongs to old
  # realmtest). The exact same unchanged source assets render each room.
  for stage in [0,1,2]:
   w.room_stage=stage
   w.room_wave=stage
   w.room_delay=60
   w.player=w.room_center+Vector2(0,144)
   w.camera.position=w.room_center
   w.t=4.0
   w.inv=0
   w.wild.clear()
   w.foes.clear()
   capture("vault_%d_room%d"%[i,stage],1)
  w.leave_room()

func run():
 out=OS.get_environment("OUT")
 mode=OS.get_environment("MODE")
 suite=OS.get_environment("SUITE")
 vp=SubViewport.new()
 vp.size=Vector2i(1440,648) if OS.get_environment("WIDE")=="yes" else Vector2i(1152,648)
 vp.world_2d=World2D.new()
 root.add_child(vp)
 setup()
 var has_flag=false
 for prop in w.get_property_list():
  if prop.name=="art_pipeline_v23":has_flag=true
 check("correct flag availability",has_flag==(mode!="baseline"))
 if has_flag:
  check("correct startup flag",w.art_pipeline_v23==(mode=="on"))
 if suite=="scope":remote()
 else:local()
 var f=FileAccess.open(out+"/records.json",FileAccess.WRITE)
 if f!=null:
  f.store_string(JSON.stringify(records))
  f.close()
 print("LIGHT_HUD_RESULT ",mode," ",suite," ",checks-failures,"/",checks," failures=",failures)
 if w.game_audio!=null:w.game_audio.shutdown()
 vp.free()
 await process_frame
 quit(1 if failures else 0)
