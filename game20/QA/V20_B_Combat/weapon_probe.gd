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
 is_new=w.has_method("impact_feedback")
 fixture(0,0,2,[Vector2(20,0)])
 var single=[]
 for i in 3:
  var r=attack(1,"sword_%d"%(i+1))
  single.append(r[0])
  check(r[0]==3,"Kan Bagi single hit")
  check(w.combo==i,"ordinary 3-hit combo order")
 print("KAN_BAGI_SINGLE_COMBO heals=",single)
 fixture(0,1,2,[Vector2(24,-14),Vector2(22,0),Vector2(24,14)])
 var multi=[]
 for i in 3:
  var r=attack(3,"sword_multi_%d"%(i+1))
  multi.append(r[0])
  check(r[0]==21,"three targets Kan Bagi + Pinar")
 print("KAN_BAGI_PINAR_3_TARGETS combo_heals=",multi," total=",w.hp-40," maxhp=",w.cap())
 fixture(1,1,1,[Vector2(66,0),Vector2(132,0),Vector2(198,0)])
 var r=attack(3,"bow_pierce")
 check(r[0]==12,"one piercing arrow three Pinar hits")
 print("PINAR_PIERCING_ARROW heal=",r[0]," maxhp=",w.cap())
 fixture(1,1,0,[Vector2(66,0),Vector2(132,0),Vector2(198,0)])
 r=attack(1,"bow_single")
 check(r[0]==4,"non-piercing Pinar arrow hits one")
 print("PINAR_NORMAL_ARROW heal=",r[0])
 fixture(2,0,0,[Vector2(78,0)])
 r=attack(1,"ice_single")
 check(r[0]==0,"ice baseline no Pinar")
 var before=w.hp
 w.hurt(30)
 check(w.hp<before,"ordinary player damage")
 capture("player_hurt")
 fixture(2,0,0,[Vector2(78,0),Vector2(35,160)],true)
 var cash=w.s.coin
 var xp=w.s.xp
 # Kill one target with a normal shot, preserving the integer reward path.
 r=attack(1,"ice_final")
 check(w.foes.size()==1,"normal lethal contact")
 check(w.s.coin==cash+8 and w.s.xp==xp+25,"kill award unchanged")
 print("LETHAL_REWARD ",w.s.coin-cash," gold, ",w.s.xp-xp," XP")
 if is_new:
  fixture(0,0,2,[Vector2(20,0)])
  w.reduced_fx=true
  r=attack(1,"reduced_sword")
  check(r[0]==3,"reduced FX keeps attack and healing")
 print("COMBAT_FOCUSED_OK assertions=",assertions)
 quit()
