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
 w.s.oaths=[0,0,0]
 w.s.practice=[0,0,0]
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
 w.vortex=0
 w.ultimate=0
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
   assert(near.hp<180 and far.hp==180)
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
  assert(e.hp==180)
  found=true
  break
 if not found:print("MELEE fixture not found")
func test_pierce_and_reward():
 for rev in [false,true]:
  setup(Vector2(2400,1000),1)
  w.s.mastery[3]=1
  w.s.oaths=[0,2,0]
  w.s.practice=[0,0,0]
  var near=foe(w.player+Vector2(22,0))
  var far=foe(w.player+Vector2(36,0))
  w.foes=[near,far] if rev else [far,near]
  press(0)
  for _i in 22:w.game(1.0/60.0,Vector2.ZERO,false)
  print("PIERCE near_first=",rev," near=",near.hp," far=",far.hp," practice=",w.s.practice)
  assert(near.hp==151 and far.hp==144 and w.s.practice[1]==1)
 # Actual aimed fan skill. All bolts retain the same token and pierce flag.
 setup(Vector2(2400,1000),1)
 w.s.trained=[3,4]
 w.s.practice=[0,0,0]
 w.s.oaths=[0,0,0]
 w.vortex=0
 var near=foe(w.player+Vector2(22,0));near.hp=1000;near.max=1000
 var far=foe(w.player+Vector2(36,0));far.hp=1000;far.max=1000
 w.foes=[far,near]
 press(2)
 assert(w.bolts.size()==5 and w.vortex>0)
 for b in w.bolts:assert(b.pierce)
 for _i in 28:w.game(1.0/60.0,Vector2.ZERO,false)
 print("FAN_SKILL near=",near.hp," far=",far.hp," practice per token=",w.s.practice)
 assert(near.hp<1000 and far.hp<1000 and w.s.practice[1]==1)
 # Once-only quest payout from a normal lethal touch attack, plus player HP contract.
 setup(Vector2(2400,1000),0)
 w.s.q=1
 w.s.hunt_done=[]
 w.s.coin=0
 var starting_xp=w.s.xp
 var victim=foe(w.player+Vector2(35,0));victim.hp=1;victim.max=1;victim.hunt_slot=0
 var far_other=foe(w.player+Vector2(300,0));far_other.hunt_slot=1
 w.foes=[victim,far_other]
 press(0)
 for _i in 40:w.game(1.0/60.0,Vector2.ZERO,false)
 assert(w.s.hunt_done==[0] and w.s.coin==8 and w.s.xp==starting_xp+25)
 for _i in 90:w.game(1.0/60.0,Vector2.ZERO,false)
 assert(w.s.hunt_done==[0] and w.s.coin==8 and w.s.xp==starting_xp+25)
 print("QUEST_REWARD_ONCE coin=",w.s.coin," xp_delta=",w.s.xp-starting_xp)
func test_wall_water_friendly():
 # A real house/tree solid footing, not a made-up wall; all basic roles must respect cover.
 for role in [1,2]:
  setup(Vector2(2400,1000),role)
  var found=false
  for rect in w.walls:
   if rect.get_center().distance_to(Vector2(2400,1000))>393 or rect.size.x>48:continue
   var player=Vector2(rect.position.x-4,rect.get_center().y)
   var target=Vector2(rect.end.x+4,rect.get_center().y)
   if not w.valid(player) or not w.valid(target) or player.distance_to(target)>62:continue
   if w.projectile_barrier(player,target)>1.0:continue
   setup(player,role)
   if not w.valid(target):continue
   var e=foe(target)
   w.foes=[e]
   press(0)
   for _i in 25:w.game(1.0/60.0,Vector2.ZERO,false)
   print("RANGED_SOLID role=",role," hp=",e.hp," barrier=",w.projectile_barrier(player,target))
   assert(e.hp==180)
   found=true
   break
  assert(found)
 # Non-solid water: walkable bridge, valid centers both in water. Neither ranged nor melee cover
 # check may reject water solely because of its ground type.
 for role in 3:
  setup(w.bridges[3]-Vector2(20,0),role)
  var target=w.bridges[3]+Vector2(20,0)
  assert(w.valid(w.player) and w.valid(target) and w.water(w.player) and w.water(target))
  assert(w.projectile_barrier(w.player,target)>1.0)
  var e=foe(target)
  w.foes=[e]
  press(0)
  for _i in 27:w.game(1.0/60.0,Vector2.ZERO,false)
  print("BRIDGE role=",role," hp=",e.hp," barrier=",w.projectile_barrier(w.player,target))
  assert(e.hp<180)
 # Existing real friendly actor is not a damage target or projectile barrier.
 setup(Vector2(1100,948),1)
 var friend=w.town[0]
 var origin=friend.p-Vector2(34,0)
 var enemy=friend.p+Vector2(24,0)
 setup(origin,1)
 if not w.valid(origin) or not w.valid(enemy) or w.projectile_barrier(origin,enemy)<=1.0:
  origin=friend.p-Vector2(0,34)
  enemy=friend.p+Vector2(0,24)
  setup(origin,1)
 assert(w.valid(origin) and w.valid(enemy) and w.projectile_barrier(origin,enemy)>1.0)
 var snap=friend.duplicate(true)
 var e=foe(enemy)
 w.foes=[e]
 press(0)
 for _i in 28:w.game(1.0/60.0,Vector2.ZERO,false)
 print("FRIENDLY actual NPC unmodified=",friend==snap," target_hp=",e.hp)
 assert(friend==snap and e.hp<180)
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
 test_pierce_and_reward()
 test_wall_water_friendly()
 print("AUDIT_FINDINGS ",failures)
 vp.queue_free()
 await process_frame
 quit()
