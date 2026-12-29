extends "res://QA/V23_pilot_capture.gd"
func run():
 vp=SubViewport.new();vp.size=Vector2i(1152,648);vp.world_2d=World2D.new();root.add_child(vp)
 setup()
 var base=w.baked("tree6",w.tex("tree6"),66,32,true,true).get_image()
 var out=OS.get_environment("OUT")
 check(base.save_png(out+"/tree6_66x32_v25_native.png")==OK,"actual V25 baked fence native")
 w.game_audio.shutdown()
 await process_frame;await process_frame;vp.queue_free();await process_frame;quit(int(failures>0))
