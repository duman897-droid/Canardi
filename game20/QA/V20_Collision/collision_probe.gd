extends SceneTree

var w
var out:String
var expect_fix:bool
var result:Array[String]=[]
func _initialize():call_deferred("run")

func fixture(p:Vector2):
 w.s.intro_done=true
 w.s.tips=false
 w.s.role=1
 w.s.discipline=1
 w.s.paths=[7]
 w.s.loadout=[1,1,1]
 w.s.trained=[3,4,5]
 w.s.training_stage=3
 w.s.deep=[0,0,0]
 w.role=1
 w.menu=""
 w.s.q=1
 w.hp=w.cap()
 w.t=5.5
 w.clock=303.0
 w.player=p
 w.camera.position=p-Vector2(0,18)
 w.facing=Vector2.RIGHT
 w.position_test(p)
 w.light_time()
 w.foes.clear()
 w.wild.clear()
 w.shots.clear()
 w.bolts.clear()
 w.particles.clear()
 w.effects.clear()
 w.life=0.0
 w.note_left=0.0
 w.hitstop=0.0
 w.inv=0.0
 w.s.hunt_done=[]
 w.s.blade=0

func capture(name:String):
 w.display()
 if out!="":assert(w.frame.save_png(out+"/"+name+".png")==OK)

func check(condition:bool,name:String):
 result.append(name+" "+str(condition))
 print(name," ",condition)

func no_wall_on_segment(from:Vector2,to:Vector2)->bool:
 for i in 201:
  var p=from.lerp(to,float(i)/200.0)
  for r in w.walls:
   if r.has_point(p):return false
 return true

func run():
 out=OS.get_environment("FILM")
 expect_fix=OS.get_environment("EXPECT_FIX")=="yes"
 w=load("res://World.tscn").instantiate()
 root.add_child(w)
 w.offline=true
 var a=Vector2(2279,690)
 var b=Vector2(2501,690)
 var cover=Vector2(2390,690)
 fixture(b)
 print("WORLD_POSITIONS ",a," ",w.valid(a)," ",b," ",w.valid(b)," ",cover," ",w.valid(cover))
 for r in w.walls:
  if r.has_point(cover):print("COVER_RECT ",r)
 assert(w.valid(a) and w.valid(b) and not w.valid(cover))
 w.spawn(8,a.x,a.y,400,0)
 capture("quest_start")
 var entered=false
 for k in 100:
  w.fight(1.0/60.0)
  if not w.valid(w.foes[0].p):entered=true
  if k==57:capture("quest_chase")
 print("CHASE_END ",w.foes[0].p)
 capture("quest_end")
 check(not entered,"QUEST_SOLID_NEVER_ENTERED")

 # Same pursuit through a thin trunk, not only the large portal footprint.
 var ta=Vector2(1975,745)
 var tb=Vector2(2114,745)
 fixture(tb)
 assert(w.valid(ta) and w.valid(tb) and not w.valid(Vector2(2022,745)))
 w.spawn(8,ta.x,ta.y,400,0)
 entered=false
 for k in 70:
  w.fight(1.0/60.0)
  if not w.valid(w.foes[0].p):entered=true
 print("TREE_CHASE_END ",w.foes[0].p)
 capture("tree_chase")
 check(not entered,"QUEST_TREE_NEVER_ENTERED")

 # Ordinary bow cast and a normal rate shot simulation at the real obstacle.
 fixture(a)
 w.spawn(8,b.x,b.y,400,0)
 var hp=w.foes[0].hp
 w.action(0)
 # Normal attack produces the bolt as its swing crosses the windup threshold.
 for k in 6:w.game(1.0/60.0,Vector2.ZERO,false)
 assert(w.bolts.size()>0)
 var crossed=false
 for k in 30:
  w.update_fx(1.0/60.0)
  if not w.bolts.is_empty() and w.bolts[0].p.x>cover.x:crossed=true
  if k==12:capture("bow_cover")
 check(w.foes[0].hp==hp,"BOW_COVER_TARGET_UNHARMED")
 check(not crossed,"BOW_COVER_NO_PASS")
 # Large advance: the entire footprint lies between the two frame positions.
 fixture(a)
 w.spawn(8,b.x,b.y,400,0)
 hp=w.foes[0].hp
 w.fire(Vector2.RIGHT,17,false,1)
 w.update_fx(0.38)
 check(w.foes[0].hp==hp and w.bolts.is_empty(),"BOW_SWEEP_RECT")

 # Independent ordinary art locations: village stone building and the tree trunk.
 # Neither scenario changes the real collision footprints or adds new debug geometry.
 for case in [["HOUSE",Vector2(704,737),Vector2(904,737),Vector2(804,737)],["TREE",Vector2(1975,745),Vector2(2070,745),Vector2(2022,745)]]:
  fixture(case[1])
  print("SOLID_TEST ",case[0]," ",w.valid(case[1])," ",w.valid(case[2])," ",w.valid(case[3]))
  assert(w.valid(case[1]) and w.valid(case[2]) and not w.valid(case[3]))
  w.spawn(8,case[2].x,case[2].y,400,0)
  hp=w.foes[0].hp
  w.fire(Vector2.RIGHT,17,false,1)
  for k in 30:w.update_fx(1.0/60.0)
  check(w.foes[0].hp==hp,case[0]+"_BOW_BLOCK")
  fixture(case[2])
  hp=w.hp
  w.shots.append([case[1],Vector2.RIGHT*204,2.4,12])
  for k in 75:w.fight(1.0/60.0)
  check(w.hp==hp,case[0]+"_ENEMY_BLOCK")
  capture(case[0].to_lower()+"_cover")

 # Range spell uses same path and should stop at trees/buildings.
 fixture(a)
 w.spawn(8,b.x,b.y,400,0)
 hp=w.foes[0].hp
 w.fire(Vector2.RIGHT,19,false,2)
 w.update_fx(0.48)
 check(w.foes[0].hp==hp and w.bolts.is_empty(),"MAGIC_SWEEP_RECT")

 # Ranged quest foe attack through the same cover, normal warn/fire route.
 fixture(b)
 w.spawn(10,a.x,a.y,400,0)
 hp=w.hp
 w.foes[0].wait=0
 w.fight(1.0/60.0)
 assert(w.foes[0].warn>0 and w.foes[0].fire)
 crossed=false
 for k in 125:
  w.fight(1.0/60.0)
  if not w.shots.is_empty() and w.shots[0][0].x>cover.x:crossed=true
  if k==78:capture("enemy_cover")
 check(w.hp==hp,"ENEMY_COVER_TARGET_UNHARMED")
 check(not crossed,"ENEMY_COVER_NO_PASS")
 # Enemy bolt's ordinary shape; one intentionally long tick across obstacle.
 fixture(b)
 hp=w.hp
 w.shots.append([a,Vector2.RIGHT*204,2.4,12])
 w.fight(a.distance_to(b)/204.0)
 check(w.hp==hp and w.shots.is_empty(),"ENEMY_SWEEP_RECT")

 # Clear routes preserve both damage paths.
 var c=Vector2(2280,900)
 var d=Vector2(2400,900)
 fixture(c)
 assert(w.valid(c) and w.valid(d) and no_wall_on_segment(c,d))
 w.spawn(8,d.x,d.y,400,0)
 hp=w.foes[0].hp
 w.fire(Vector2.RIGHT,17,false,1)
 for k in 17:w.update_fx(1.0/60.0)
 check(w.foes[0].hp<hp,"BOW_CLEAR_HIT")
 fixture(d)
 hp=w.hp
 w.shots.append([c,Vector2.RIGHT*204,2.4,12])
 for k in 43:w.fight(1.0/60.0)
 check(w.hp<hp,"ENEMY_CLEAR_HIT")

 # Water, unlike a solid wall, doesn't obstruct the projectile.
 var y=780.0
 var rw=w.river_x(y)
 c=Vector2(rw-125,y)
 d=Vector2(rw+125,y)
 fixture(c)
 print("WATER_TEST ",c," ",w.valid(c)," ",d," ",w.valid(d)," ",no_wall_on_segment(c,d))
 assert(w.water(Vector2(rw,y)) and w.valid(c) and w.valid(d) and no_wall_on_segment(c,d))
 w.spawn(8,d.x,d.y,400,0)
 hp=w.foes[0].hp
 w.fire(Vector2.RIGHT,17,false,1)
 for k in 31:w.update_fx(1.0/60.0)
 check(w.foes[0].hp<hp,"BOW_WATER_HIT")
 fixture(d)
 hp=w.hp
 w.shots.append([c,Vector2.RIGHT*204,2.4,12])
 for k in 80:w.fight(1.0/60.0)
 check(w.hp<hp,"ENEMY_WATER_HIT")

 # Dungeon original pillar/bounds predicate still blocks projectile.
 fixture(Vector2(0,0))
 w.vault=0
 w.room_center=Vector2(0,0)
 w.room_stage=0
 var p=w.room_pillars()[0]
 w.player=p+Vector2(-70,0)
 w.camera.position=w.room_center
 w.s.q=5
 w.foes.clear()
 w.wild=[]
 assert(w.valid(w.player) and not w.valid(p))
 w.fire(Vector2.RIGHT,17,false,1)
 for k in 8:w.update_fx(1.0/60.0)
 check(w.bolts.is_empty(),"DUNGEON_PILLAR_BLOCK")
 w.bolts.clear()
 w.fire(Vector2.RIGHT,17,false,1)
 w.update_fx(0.3)
 check(w.bolts.is_empty(),"DUNGEON_PILLAR_SWEEP")
 w.bolts.clear()
 w.player=w.room_center+Vector2(450,0)
 w.fire(Vector2.RIGHT,17,false,1)
 for k in 8:w.update_fx(1.0/60.0)
 check(w.bolts.is_empty(),"DUNGEON_BOUNDARY_BLOCK")

 var failures=0
 for item in result:
  if item.ends_with("false"):failures+=1
 print("COLLISION_RESULT ",result.size()-failures,"/",result.size()," failed=",failures)
 quit(1 if expect_fix and failures>0 else 0)
