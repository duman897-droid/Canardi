extends SceneTree
var checks=0
var failures=0
func _initialize():call_deferred("run")
func check(v:bool):
 if not v:
  printerr("VAULT_C_COLLISION_FAILED at ",checks);failures+=1
 checks+=1
func run():
 var w=load("res://World.tscn").instantiate()
 root.add_child(w)
 w.offline=true
 w.menu=""
 w.s.vaults=[]
 w.s.q=5
 w.s.intro_done=true
 w.position_test(w.LANDMARKS[1][0])
 w.enter_room(1)
 var center=w.room_center
 for stage in 3:
  w.room_stage=stage
  w.room_wave=stage
  w.room_delay=0
  w.wild.clear()
  w.room_step(1.0)
  check(w.wild.size()==[2,3,1][stage])
  for e in w.wild:check(w.valid(e.p))
  # 3 lane columns, including 100-world-wide clearance through all stages.
  for x in [-50,0,50]:
   for y in range(-210,211,5):check(w.valid(center+Vector2(x,y)))
   check(w.projectile_barrier(center+Vector2(x,190),center+Vector2(x,-190))>1)
  for off in w.room_pillars():
   var p=center+off
   check(not w.valid(p))
   check(w.valid(p+Vector2(-42,0)))
   check(w.valid(p+Vector2(42,0)))
   check(w.valid(p+Vector2(0,-15)))
   check(w.valid(p+Vector2(0,18)))
   check(w.projectile_barrier(p-Vector2(70,0),p+Vector2(70,0))<1)
   check(w.projectile_barrier(p-Vector2(70,16),p+Vector2(70,16))<1)
   check(w.projectile_barrier(p-Vector2(70,19),p+Vector2(70,19))<1)
   check(w.projectile_barrier(p+Vector2(-70,23),p+Vector2(70,23))>1)
   check(w.projectile_barrier(p+Vector2(-70,-20),p+Vector2(70,-20))>1)
  for x in [-483,483]:
   check(w.valid(center+Vector2(x,0)))
   check(w.projectile_barrier(center,center+Vector2(x*2,0))<=1)
  print("VAULT_C_ROOM ",stage," columns ",w.room_pillars()," checks ",checks)
 print("VAULT_C_RESULT ",checks-failures,"/",checks)
 w.queue_free()
 await process_frame
 quit(1 if failures else 0)
