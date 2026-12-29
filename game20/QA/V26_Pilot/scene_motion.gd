extends "res://QA/V23_pilot_capture.gd"
func run():
 dir=OS.get_environment("OUT")
 vp=SubViewport.new();vp.size=Vector2i(1152,648);vp.world_2d=World2D.new();root.add_child(vp);setup()
 for row in [["square",Vector2(1104,920)],["bridge",Vector2(1780,900)],["forest",Vector2(3820,1100)]]:
  reset_fixture(row[1]);check(w.valid(w.player),"valid "+row[0])
  w.clock=546.;w.light_time();check(is_equal_approx(w.hour,18.2) and w.amber>0.95,"actual dusk light "+row[0])
  capture(row[0]+"_dusk")
  if row[0]!="forest":
   w.clock=303.;w.light_time()
   for i in 4:
    w.t=4.0+i*0.18
    capture(row[0]+"_motion_"+str(i))
 print("SCENE_MOTION_RESULT ",checks-failures,"/",checks," failures=",failures)
 w.game_audio.shutdown();await process_frame;await process_frame;vp.queue_free();await process_frame;quit(int(failures>0))
