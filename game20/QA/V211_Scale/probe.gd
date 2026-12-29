extends SceneTree
var w
var out=""
var expected=false
var checks=0
var failures=0
var heights=[]
func _initialize():call_deferred("run")
func check(ok,name):
 checks+=1
 if not ok:failures+=1
 print(("PASS " if ok else "FAIL ")+name)
func click(p,id=3):
 for down in [true,false]:
  var ev=InputEventScreenTouch.new()
  ev.position=p
  ev.index=id
  ev.pressed=down
  w._input(ev)
func capture(name):
 w.drawn_height=0
 w.drawn_pose=""
 w.display()
 if not out.is_empty():check(w.frame.save_png(out+"/"+name+".png")==OK,"frame "+name)
 print("DRAW ",name," key=",w.drawn_pose," height=",w.drawn_height," pivot=",w.drawn_pivot)
func setup(p):
 w.menu=""
 w.s.intro_done=true
 w.s.tips=false
 w.s.q=5
 w.s.rescued=true
 w.role=2
 w.s.role=2
 w.s.discipline=2
 w.s.deep=[0,0,0]
 w.s.paths=[0]
 w.s.loadout=[0,0,0]
 w.s.trained=[0,1,2]
 w.s.training_stage=3
 w.s.mastery=[1,1,1,0,0,0,0,0,0]
 w.s.xp=w.threshold(9)
 w.s.equipped=[null,null,null]
 w.hp=w.cap()
 w.inv=0
 w.cooldown=0
 w.swing=0
 w.pose=0
 w.facing=Vector2.RIGHT
 w.moving=false
 w.position_test(p)
 w.camera.position=Vector2(1780,882)
 w.t=4
 w.clock=303
 w.light_time()
 w.foes.clear()
 w.wild.clear()
 w.life=0
 w.note_left=0
 w.rank_notice_left=0
func run():
 out=OS.get_environment("OUT")
 expected=OS.get_environment("EXPECT_FIX")=="yes"
 var vp=SubViewport.new()
 vp.size=Vector2i(1440,648) if OS.get_environment("WIDE")=="yes" else Vector2i(1152,648)
 vp.world_2d=World2D.new()
 root.add_child(vp)
 w=load("res://World.tscn").instantiate()
 w.set_script(load(OS.get_environment("FIXTURE_SCRIPT")))
 vp.add_child(w)
 w.set_process(false)
 w.offline=true
 for n in [1620,1688,1720,1780,1860,1940,2052,2160]:
  setup(Vector2(n,900))
  check(w.valid(w.player),"valid route x="+str(n))
  heights.append(w.c_hero_height())
  if n in [1620,1780,2160]:
   capture("idle_"+str(n))
   var idle=w.drawn_height
   var attack=w.button_screen(0)
   var event=InputEventScreenTouch.new()
   event.position=attack;event.index=4;event.pressed=true
   w._input(event)
   w.game(1.0/60,Vector2.ZERO,true)
   check(w.swing>0,"normal attack via touch x="+str(n))
   event.pressed=false
   w._input(event)
   w.camera.position=Vector2(1780,882)
   capture("attack_"+str(n))
   var cast_h=w.drawn_height
   check(cast_h==idle and w.drawn_pivot.distance_to(w.player)<0.01,"mage idle/cast same body scale and foot pivot")
   if expected:check(cast_h==52,"mage body 52 on approach/bridge")
   else:check(cast_h in [36,52],"valid original scale observed")
 print("HEIGHTS ",heights)
 if expected:check(heights.all(func(v):return v==52),"constant hero size across three pilot/bridge areas")
 else:check(heights.has(36) and heights.has(52),"baseline bridge scale discontinuity reproduced")
 setup(Vector2(1620,900))
 var start=w.player
 var traveled=[]
 for tick in 400:
  if w.player.x>=2160:break
  w.game(1.0/60,Vector2.RIGHT,false)
  traveled.append(w.c_hero_height())
 check(w.player.x>=2160,"actual movement crossed main bridge")
 print("TRAVEL ",start," -> ",w.player," samples=",traveled.size()," min=",traveled.min()," max=",traveled.max())
 if expected:check(traveled.all(func(v):return v==52),"no size reduction during continuous crossing")
 else:check(traveled.min()==36 and traveled.max()==52,"actual continuous crossing reproduces 52 to 36")
 setup(Vector2(6300,500))
 check(w.c_hero_height()==36,"far region original hero scale untouched")
 print("SCALE_RESULT ",checks-failures,"/",checks," failures=",failures)
 if w.game_audio!=null:w.game_audio.shutdown()
 vp.free()
 await process_frame
 quit(1 if failures else 0)
