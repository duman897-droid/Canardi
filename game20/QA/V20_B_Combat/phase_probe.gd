extends SceneTree
var w
var out=""
var is_new=false
var assertions=0
var frames=0
func _initialize():call_deferred("run")
func check(v, description):
 if not v:
  printerr("FAILED ",description)
  quit(1)
  assert(v)
 assertions+=1
func touch(down):
 var e=InputEventScreenTouch.new()
 e.index=3
 e.position=w.button_screen(0)
 e.pressed=down
 w._input(e)
func tick(n=1):
 for i in n:
  if w.menu=="":
   w.t+=1.0/60.0
   w.routines()
  w.game(1.0/60.0,Vector2.ZERO,w.held>=0)
func capture(name):
 if out=="" or name=="":return
 w.display()
 check(w.frame.save_png(out+"/"+name+".png")==OK,"PNG "+name)
func fixture(role,blade,mastery,offsets,lethal=false):
 w.menu=""
 w.s.intro_done=true
 w.s.tips=false
 w.s.q=5
 w.s.rescued=true
 w.s.xp=w.threshold(5)
 w.s.role=role
 w.role=role
 w.s.discipline=role
 w.s.deep=[0,0,0]
 w.s.paths=[role*7]
 w.s.loadout=[role,role,role]
 w.s.trained=[role*3,role*3+1,role*3+2]
 w.s.training_stage=3
 w.s.mastery=[0,0,0,0,0,0,0,0,0]
 w.s.mastery[role*3]=mastery
 w.s.blade=blade
 w.s.equipped=[null,null,null]
 w.s.oaths=[0,0,0]
 w.s.trials=[-1,-1,-1]
 w.s.practice=[0,0,0]
 w.hp=40
 w.hitstop=0
 w.swing=0
 w.chain=0
 w.combo=0
 w.held=-1
 w.cooldown=0
 w.dash=0
 w.evade=0
 w.pose=0
 w.inv=0
 w.combat_time=0
 w.particles.clear()
 w.effects.clear()
 w.bolts.clear()
 w.shots.clear()
 w.delayed.clear()
 w.facing=Vector2.RIGHT
 w.wild.clear()
 w.foes.clear()
 w.t=4.0
 w.clock=303.0
 w.life=0
 w.note_left=0
 w.rank_notice_left=0
 w.reduced_fx=false
 # Test combat in a clear area using an ordinary field map, not modified terrain.
 var chosen=Vector2.ZERO
 for y in range(850,1100,30):
  for x in range(2060,2600,30):
   var p=Vector2(x,y)
   w.position_test(p)
   if not w.valid(p):continue
   var clear=true
   for off in offsets:
    if not w.valid(p+off) or w.projectile_barrier(p,p+off)<=1.0:
     clear=false
   if clear:
    chosen=p
    break
  if chosen!=Vector2.ZERO:break
 check(chosen!=Vector2.ZERO,"legal ordinary field combat spot")
 w.position_test(chosen)
 w.camera.position=chosen-Vector2(0,18)
 w.light_time()
 w.wild.clear()
 w.foes.clear()
 for i in offsets.size():
  var p=chosen+offsets[i]
  w.spawn(8,p.x,p.y,1 if lethal and i==0 else 900)
  # Deliberate stationary QA foes; isolates only healing and feedback per attack.
  w.foes.back().stun=60
  w.foes.back().lv=5
 w.hp=40
 check(w.learned(0)==mastery,"actual selected mastery")
func attack(hits,prefix=""):
 var initial=w.strikes
 var before_hp=w.hp
 touch(true)
 var steps=0
 var first=true
 while w.strikes<initial+hits and steps<90:
  tick()
  steps+=1
  if first and w.strikes>initial:
   capture(prefix+"_impact" if prefix!="" else "")
   if prefix!="":
    print("IMPACT ",prefix," hold=",w.hitstop," effects=",w.particles.size())
   first=false
  # Hold for exactly one trigger; the repeated combo is exercised by separate press after cooldown.
  if steps==1:touch(false)
 check(w.strikes==initial+hits,"normal action reached expected hit count")
 touch(false)
 var healed=w.hp-before_hp
 var stop=w.hitstop
 if prefix!="":capture(prefix+"_complete")
 while w.cooldown>0 or w.hitstop>0 or w.swing>0:
  tick()
  steps+=1
  if steps>160:
   check(false,"cooldown finished")
   break
 return [healed,stop,steps]

func run():
 out=OS.get_environment("FILM")
 w=load("res://World.tscn").instantiate()
 if OS.get_environment("WIDE")=="yes":
  var viewport=SubViewport.new()
  viewport.size=Vector2i(1440,648)
  viewport.world_2d=World2D.new()
  root.add_child(viewport)
  viewport.add_child(w)
 else:root.add_child(w)
 w.offline=true
 fixture(0,0,0,[Vector2(66,0)])
 # Previously valid legacy hybrid can still cast archer special while the hero is sword.
 w.s.erase("discipline")
 w.s.loadout=[0,1,2]
 w.s.paths=[0,7,14]
 w.s.trained=[0,1,2,3,4,5,6,7,8]
 w.vortex=0
 var e=InputEventScreenTouch.new()
 e.index=6
 e.position=w.button_screen(2)
 e.pressed=true
 w._input(e)
 check(w.aim_id==6,"hybrid archer special can aim")
 e.pressed=false
 w._input(e)
 check(w.bolts.size()==5,"real volley release")
 var n=0
 while w.particles.is_empty() and n<50:
  tick()
  n+=1
 check(not w.particles.is_empty(),"hybrid special registered contacts")
 var p=w.particles[0]
 if w.has_method("impact_feedback"):
  check(p[5][0]==1 and p[0].begins_with("hit1"),"contact matches true archer skill, not sword avatar")
  print("HYBRID_ACTUAL_SCHOOL_OK ",p[5])
 else:
  check(p[0].begins_with("hit0"),"baseline contact uses avatar sword school")
  print("HYBRID_BASELINE_WRONG_SCHOOL ",p[0])
 capture("hybrid")
 # Empty attack: no recorded impact and no contact FX.
 fixture(0,0,0,[Vector2(210,0)])
 var strike=w.strikes
 touch(true)
 tick()
 touch(false)
 tick(30)
 check(w.strikes==strike and w.particles.is_empty(),"empty attack creates no contact")
 print("EMPTY_ATTACK_NO_CONTACT_OK")
 fixture(0,1,2,[Vector2(24,0)])
 # One actual impact and captured subsequent recovery phases.
 touch(true)
 tick()
 touch(false)
 var initial=w.strikes
 n=0
 while w.strikes==initial and n<30:
  tick()
  n+=1
 check(w.strikes==initial+1,"single actual contact for temporal probe")
 var p0=w.particles[0]
 var values=[]
 for i in range(24):
  if i in [0,3,7,11,15,19,23]:
   capture("phase_%02d"%i)
   values.append(p0[3])
  tick()
 check(values[0]>values[2] and values[2]>values[4] and w.particles.is_empty(),"contact decays and clears")
 print("CONTACT_PHASE_LIFETIME_OK ",values)
 print("PHASE_PROBE_OK assertions=",assertions)
 quit()
