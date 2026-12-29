extends SceneTree
# Source-only matched camera capture from disposable real completed save.
# Before frame uses a deliberately prepared stage-2 visual-only state; does not claim a playthrough.
func _initialize():call_deferred("run")
func run():
 var vp=SubViewport.new();vp.size=Vector2i(1440,648) if OS.get_environment("WIDE")=="yes" else Vector2i(1152,648)
 vp.world_2d=World2D.new();root.add_child(vp)
 var w=load("res://World.tscn").instantiate();vp.add_child(w);w.set_process(false)
 w.offline=true;w.menu="";w.life=0;w.clock=344.0;w.light_time();w.t=4.0
 var branch=w.s.get("root_debt",-1);assert(branch in [9,10])
 for mode in ["before","after"]:
  w.s.root_debt=2 if mode=="before" else branch
  var p=w._root_debt.SLUICE+Vector2(75,30)
  w.position_test(p);w.camera.position=p-Vector2(0,18);w.life=0
  w.display()
  assert(w.frame.save_png(OS.get_environment("CAPTURES")+"/"+mode+".png")==OK)
  print("CAPTURE ",mode," stage=",w.s.root_debt," camera=",w.camera.position," clock=",w.clock)
 w.s.root_debt=branch
 var p=w.MILL+Vector2(120,178)
 w.position_test(p);w.camera.position=p-Vector2(0,18);w.life=0;w.display()
 assert(w.frame.save_png(OS.get_environment("CAPTURES")+"/village.png")==OK)
 w.game_audio.shutdown()
 await process_frame;await process_frame
 vp.queue_free();await process_frame;await process_frame;quit()
