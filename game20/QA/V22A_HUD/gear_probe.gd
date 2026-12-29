extends SceneTree
func _initialize():call_deferred("run")
func run():
 var vp=SubViewport.new();vp.size=Vector2i(1440,648) if OS.get_environment("WIDE")=="yes" else Vector2i(1152,648);vp.world_2d=World2D.new();root.add_child(vp)
 var w=load("res://World.tscn").instantiate();vp.add_child(w);w.set_process(false);w.offline=true
 w.preview=2;w.choose_origin();w.finish_intro();w.menu=""
 w.s.pack.append({"slot":0,"power":99,"grade":3,"lv":20,"school":2})
 w.open_pack();w.display()
 print("SCREEN ",w.frame.save_png(OS.get_environment("OUT")+"/gear_final.png"))
 w.pack_tap(Vector2(609,481));w.display()
 print("SCREEN ",w.frame.save_png(OS.get_environment("OUT")+"/equipped_final.png"))
 if w.game_audio!=null:w.game_audio.shutdown()
 vp.free();quit()
