extends SceneTree
var w
var checks=0
var failures=0
var frames=0
func _initialize():call_deferred("run")
func check(ok:bool,message:String):
 checks+=1
 print(("PASS " if ok else "FAIL ")+message)
 if not ok:failures+=1
func tick(v=Vector2.ZERO,attack=false):
 w.t+=1.0/60.0
 w.routines()
 w.game(1.0/60.0,v,attack)
func capture(name):
 w.display()
 check(w.frame.save_png(OS.get_environment("FILM")+"/"+name+".png")==OK,"actual engine frame "+name)
 frames+=1
func run():
 var wide=OS.get_environment("WIDE")=="1"
 var vp=SubViewport.new()
 vp.size=Vector2i(1440,648) if wide else Vector2i(1152,648)
 root.add_child(vp)
 w=load("res://World.tscn").instantiate()
 vp.add_child(w)
 w.offline=true
 w.menu=""
 w.s.intro_done=true
 w.s.tips=false
 w.s.q=5
 w.s.rescued=true
 w.role=0
 w.s.role=0
 w.s.discipline=0
 w.s.deep=[0,0,0]
 w.s.paths=[0]
 w.s.loadout=[0,0,0]
 w.s.trained=[0,1,2]
 w.s.mastery=[0,0,0,0,0,0,0,0,0]
 w.s.blade=2
 w.s.pot=5
 w.s.xp=w.threshold(14)
 w.s.equipped=[null,null,null]
 w.s.difficulty=0
 w.s.shrines=[]
 w.s.vaults=[]
 w.hp=w.cap()
 w.roll.seed=851
 w.position_test(w.LANDMARKS[1][0])
 w.foes.clear()
 w.wild.clear()
 w.enter_room(1)
 # Synthetic stage focus only. The independent traverse test walks all rooms through gates.
 w.room_stage=2
 w.room_wave=2
 w.room_delay=0
 w.t=3.5
 w.inv=0
 w.facing=Vector2.UP
 w.room_step(2)
 w.life=0
 w.note_left=0
 w.rank_notice_left=0
 w.hp=w.cap()
 var e=w.wild[0]
 check(w.root_keeper(e),"only ID1 elite in room2 is keeper")
 check(e.id==20 and e.h==81 and e.hp==e.max,"baseline species, height, HP state retained")
 var c=w.room_center
 w.player=e.p+Vector2(0,58)
 w.camera.position=c
 capture("01_idle")
 var old_hp=w.hp
 for i in 240:
  tick()
  if e.warn>0:break
 check(e.turn==1 and e.warn>0 and not e.fire and e.radius==68,"first pattern is marked radial root eruption")
 var locked=e.aim
 capture("02_slam_warning")
 check(w.root_sprite(e)=="rootKeeper0_slam","windup uses front slam silhouette")
 # Stationary target remains in marked area, receives ordinary damage.
 for i in 100:
  tick()
  if e.warn<=0:break
 check(w.hp<old_hp and e.root_burst>0,"first eruption dealt damage and spawned true release visual")
 check(e.root_burst_at==locked and e.root_burst_radius==68,"release matches locked warning center and radius")
 check(w.shots.is_empty(),"root eruption is area damage, not a projectile")
 capture("03_slam_release")
 for i in 240:
  tick()
  if e.turn==2 and e.warn>0:break
 check(e.turn==2 and e.warn>0 and e.fire and e.root_shot_count==5,"second pattern is five-thorn fan")
 locked=e.aim
 var boss_origin=e.p
 var heading=boss_origin.direction_to(locked)
 capture("04_fan_warning")
 check(w.root_sprite(e).ends_with("_fan"),"aimed fan uses distinct windup silhouette")
 # Side step during actual windup. Boss must not follow or retarget.
 for i in 120:
  tick(Vector2.RIGHT)
  if e.warn<=0:break
 check(e.aim==locked and e.p==boss_origin,"fan remained aimed at original locked position")
 check(w.shots.size()==5,"five real moving thorn projectiles released")
 var angles=[]
 for sh in w.shots:
  check(sh.size()==5 and sh[4]=="root" and sh[1].length()>0,"root projectile uses real existing shot system")
  angles.append(heading.angle_to(sh[1]))
 for i in range(angles.size()):
  check(absf(angles[i]-w.root_fan_angle(i,5))<0.0001,"projectile %d actual heading matches visible fan"%i)
 capture("05_fan_release")
 for i in 10:tick()
 capture("06_fan_flight")
 # Verify a normal aimed fan does not include a backward radial shot.
 var rear=false
 for sh in w.shots:
  if heading.dot(sh[1].normalized())<0:rear=true
 check(not rear,"aimed fan differs mechanically from generic 360-degree radial attack")
 # Ordinary movement in four directions uses direction-specific sprites, no new collision.
 for i in 4:
  w.player=e.p+[Vector2.DOWN,Vector2.RIGHT,Vector2.UP,Vector2.LEFT][i]*60
  check(w.root_sprite(e).begins_with("rootKeeper"+str(i)+"_"),"directional silhouette "+str(i))
 # Verify no helper classifies a non-keeper.
 check(not w.root_keeper({"vault":0,"elite":true}),"other vault unchanged")
 check(not w.root_keeper({"vault":1,"elite":false}),"ordinary root room enemies unchanged")
 print("KEEPER_RESULT ",checks-failures,"/",checks," frames ",frames," wide ",wide)
 vp.queue_free()
 await process_frame
 quit(1 if failures else 0)
