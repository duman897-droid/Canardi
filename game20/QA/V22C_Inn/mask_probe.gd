extends SceneTree
func _initialize():call_deferred("run")
func run():
 var w=load("res://World.tscn").instantiate();root.add_child(w);w.set_process(false);w.offline=true
 w.position_test(Vector2(915,1100))
 var im=w.tex("innApproach").get_image()
 var count=0;var failures=0
 for y in im.get_height():
  for x in im.get_width():
   if im.get_pixel(x,y).a<0.5:continue
   count+=1
   for off in [Vector2.ZERO,Vector2.ONE]:
    if not w.valid(Vector2(755+2*x,970+2*y)+off):failures+=1
 print("INN_PAVERS ",count," opaque pixels, ",count*2," actual valid samples, ",failures," conflicts")
 if w.game_audio!=null:w.game_audio.shutdown()
 w.free();quit(1 if failures else 0)
