extends SceneTree
var w
var vp:SubViewport
var failures=[]
func _initialize():call_deferred("run")
func setup(p,role):
 w.menu=""
 w.s.intro_done=true
 w.s.q=5
 w.s.rescued=true
 w.s.tips=false
 w.s.role=role
 w.s.discipline=0
 w.s.deep=[0,0,0]
 w.s.paths=[role*7]
 w.s.loadout=[role,role,role]
 w.s.trained=[role*3]
 w.s.training_stage=3
 w.s.mastery=[0,0,0,0,0,0,0,0,0]
 w.s.blade=0
 w.s.pot=3
 w.s.xp=w.threshold(7)
 w.s.equipped=[null,null,null]
 w.s.pack=[]
 w.role=role
 w.hp=w.cap()
 w.position_test(p)
 w.camera.position=p-Vector2(0,18)
 w.t=4
 w.hour=12
 w.night=0
 w.foes.clear()
 w.wild.clear()
 w.bolts.clear()
 w.delayed.clear()
 w.shots.clear()
 w.swing=0
 w.pose=0
 w.dash=0
 w.inv=0
 w.hitstop=0
 w.cooldown=0
 w.chain=0
 w.combo=0
 w.target=Vector2.ZERO
 w.aim_id=-1
 w.sprint=false
 w.held=-1
 w.stick=-1
 w.stick_pos=Vector2.ZERO
 w.facing=Vector2.RIGHT
 w.step_time=0.0
 w.gait_phase=0.0
func foe(pos):
 return {"p":pos,"k":"enemy","id":8,"h":34,"hp":180,"max":180,"wait":0.65,"warn":0.0,"hit":0.0,"turn":0,"fire":false,"aim":Vector2.ZERO,"lv":7,"stun":10.0}
func press(i):
 w.press_test(12,w.button_screen(i),true)
 w.press_test(12,w.button_screen(i),false)
func check_range_order():
 for role in [1,2]:
  for rev in [false,true]:
   setup(Vector2(2400,1000),role)
   var near=foe(w.player+Vector2(22,0))
   var far=foe(w.player+Vector2(36,0))
   assert(w.valid(near.p) and w.valid(far.p))
   assert(w.projectile_barrier(w.player,far.p)>1)
   w.foes=[near,far] if rev else [far,near]
   press(0)
   assert(w.swing>0)
   for _i in 22:w.game(1.0/60.0,Vector2.ZERO,false)
   print("ORDER role=",role," near_first_dictionary=",rev," near_hp=",near.hp," far_hp=",far.hp," melee=false")
   if near.hp==180 and far.hp<180:
    failures.append("NONPIERCING_ORDER role="+str(role))
func test_skill_gating():
 for role in 3:
  setup(Vector2(2400,1000),role)
  var old_bolts=w.bolts.size()
  press(2)
  assert(w.bolts.size()==old_bolts and w.delayed.is_empty() and w.aim_id<0)
  press(7)
  assert(w.bolts.size()==old_bolts and w.delayed.is_empty() and w.aim_id<0)
  assert(w.vortex<=0 and w.ultimate<=0)
  print("LOCKED_UNTRAINED role=",role," PASS")
func test_melee_cover():
 setup(Vector2(2400,1000),0)
 var found=false
 for rect in w.walls:
  if rect.get_center().distance_to(Vector2(2400,1000))>393 or rect.size.x>48:continue
  var player=Vector2(rect.position.x-4,rect.get_center().y)
  var target=Vector2(rect.end.x+4,rect.get_center().y)
  if not w.valid(player) or not w.valid(target) or player.distance_to(target)>62:continue
  if w.projectile_barrier(player,target)>1.0:continue
  setup(player,0)
  if not w.valid(target):continue
  var e=foe(target)
  w.foes=[e]
  press(0)
  for _i in 22:w.game(1.0/60.0,Vector2.ZERO,false)
  print("MELEE_SOLID rect=",rect," player=",player," enemy=",target," distance=",player.distance_to(target)," solid_t=",w.projectile_barrier(player,target)," hp=",e.hp)
  if e.hp<180:failures.append("MELEE_COVER")
  found=true
  break
 if not found:print("MELEE fixture not found")
func den_scan():
 # Scan deterministic generator; no test state writes, no guard bypass.
 var hits=[]
 var legal=0
 for y in range(-15,16):
  for x in range(-19,27):
   var cell=Vector2i(x,y)
   var data=w.sector(cell)
   for d in data[3]:
    if d.k!="den":continue
    legal+=1
    for block in data[1]:
     if block.has_point(d.p):
      hits.append([cell,d.p,d.uid,block])
      break
 print("DEN_SCAN generated=",legal," invalid_same_cell=",hits.size())
 for i in mini(5,hits.size()):print("DEN ",hits[i])
 if hits.is_empty():return
 var sample=hits[0]
 var p=sample[1]+Vector2(0,68)
 setup(p,0)
 if not w.valid(p):setup(sample[1]+Vector2(0,92),0)
 w.explore(1.0/60)
 for e in w.wild:
  if e.get("roam","")==sample[2]:
   var legal_spawn=w.valid(e.p)
   print("DEN_ACTUAL uid=",sample[2]," spawn=",e.p," legal=",legal_spawn)
   if not legal_spawn:failures.append("DEN_IN_SOLID "+str(sample[2]))
   break
func run():
 vp=SubViewport.new()
 vp.size=Vector2i(1440,648) if OS.get_environment("WIDE")=="yes" else Vector2i(1152,648)
 root.add_child(vp)
 w=load("res://World.tscn").instantiate()
 vp.add_child(w)
 w.set_process(false)
 w.offline=true
 check_range_order()
 test_skill_gating()
 test_melee_cover()
 den_scan()
 print("AUDIT_FINDINGS ",failures)
 vp.queue_free()
 await process_frame
 quit()
