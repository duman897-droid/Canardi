extends "res://QA/V23_pilot_capture.gd"
func run():
 dir=OS.get_environment("OUT")
 vp=SubViewport.new();vp.size=Vector2i(1440,648) if OS.get_environment("WIDE")=="yes" else Vector2i(1152,648)
 vp.world_2d=World2D.new();root.add_child(vp);setup()
 for role in 3:
  reset_fixture(Vector2(3820,1100))
  w.role=role;w.s.role=role;w.s.discipline=role;w.hp=w.cap();w.facing=Vector2.DOWN;w.moving=false
  capture("role%d_front"%role)
  w.facing=Vector2.RIGHT
  capture("role%d_side"%role)
  w.facing=Vector2.UP;w.moving=true;w.gait_phase=0.25;w.sprint=true
  capture("role%d_run"%role)
  w.moving=false;w.sprint=false;w.swing=0.15;w.facing=Vector2.DOWN
  capture("role%d_attack"%role)
  w.swing=0.;w.clock=630.;w.light_time();w.facing=Vector2.DOWN
  capture("role%d_night"%role)
 print("HERO_RESULT ",checks-failures,"/",checks," failures=",failures)
 w.game_audio.shutdown();await process_frame;await process_frame;vp.queue_free();await process_frame;quit(int(failures>0))
