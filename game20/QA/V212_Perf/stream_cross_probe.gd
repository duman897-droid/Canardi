extends SceneTree
func _initialize():call_deferred("run")
func run():
 var w=load("res://QA/V212_Perf/audit_world.gd").new()
 var camera=Camera2D.new()
 camera.name="Camera2D"
 w.add_child(camera)
 root.add_child(w)
 w.set_process(false)
 w.menu=""
 w.s.q=5
 w.s.towns=[0,1,2,3,4,5,6]
 w.s.visited=[0,1,2,3,4,5,6]
 w.s.intro_done=true
 w.s.tips=false
 w.player=Vector2(1192,900)
 w.camera.position=w.player-Vector2(0,18)
 w.update_cells()
 w.wild.clear()
 w.inv=10.0
 var samples=[]
 for i in 14:
  w.t+=1.0/60.0
  var before=w.player
  var visits=w.visits
  var update=w.update_us
  var begin=Time.get_ticks_usec()
  w.game(1.0/60.0,Vector2.RIGHT,false)
  var game_time=Time.get_ticks_usec()-begin
  var row=[i,before,w.player,w.visits-visits,w.update_us-update,game_time]
  samples.append(row)
  print("CROSS ",row)
 assert(w.player.x>1200)
 var crossings=0
 for a in samples:
  if a[3]>0:crossings+=1
 print("COLD_ONE_COLUMN_CROSSINGS ",crossings)
 w.queue_free()
 await process_frame
 quit()
