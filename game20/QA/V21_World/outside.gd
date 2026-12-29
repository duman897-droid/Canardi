extends SceneTree
var w
var view:SubViewport
func _initialize():call_deferred("run")
func run():
 view=SubViewport.new()
 view.size=Vector2i(1440,648) if OS.get_environment("WIDE")=="yes" else Vector2i(1152,648)
 view.world_2d=World2D.new()
 root.add_child(view)
 w=load("res://World.tscn").instantiate()
 w.set_script(load("res://QA/V20_Aspect/safe_fixture.gd"))
 view.add_child(w)
 w.offline=true
 w.menu=""
 w.s.intro_done=true
 w.s.tips=false
 w.s.q=5
 w.s.rescued=true
 w.s.role=0
 w.s.discipline=0
 w.s.deep=[0,0,0]
 w.s.paths=[0]
 w.s.loadout=[0,0,0]
 w.s.trained=[0,1,2]
 w.s.training_stage=3
 w.s.mastery=[1,1,1,0,0,0,0,0,0]
 w.s.blade=2
 w.s.pot=3
 w.s.equipped=[{"slot":0,"school":0,"lv":9,"power":12,"grade":1},{"slot":1,"school":0,"lv":9,"power":8,"grade":1},{"slot":2,"school":0,"lv":9,"power":46,"grade":1}]
 w.s.xp=w.threshold(9)
 w.hp=w.cap()
 w.t=4.0
 for sample in [["remote_biome_forrest_city",Vector2(6300,500)],["remote_snow_city",w.CITIES[2]]]:
  w.position_test(sample[1])
  for entry in [["day",303.0],["night",660.0]]:
   w.clock=entry[1]
   w.light_time()
   w.routines()
   w.display()
   assert(w.frame.save_png(OS.get_environment("FILM")+"/"+sample[0]+"_"+entry[0]+".png")==OK)
   print("CAPTURE ", sample[0]," ",entry[0]," ",w.frame.get_size()," biome=",w.biome(w.player)," actors=",w.max_visible)
 view.free()
 quit(0)
