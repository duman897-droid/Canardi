extends SceneTree
func _initialize():call_deferred("run")
func run():
 var vp=SubViewport.new();vp.size=Vector2i(1152,648);root.add_child(vp)
 var w=load("res://World.tscn").instantiate();vp.add_child(w);w.set_process(false)
 for p in [Vector2(2025,900),Vector2(3440,980),Vector2(9010,-742),Vector2(9010,-910),Vector2(8960,-742),Vector2(9060,-742),Vector2(9010,-692),Vector2(9010,-792),Vector2(8910,-742),Vector2(8880,-742),Vector2(8925,-710),Vector2(8950,-742),Vector2(8945,-693),Vector2(8950,-805)]:
  w.position_test(p)
  print("POSITION ",p," valid=",w.valid(p)," lane=",w.generation_lanes(p))
 w.queue_free();await process_frame;quit()
