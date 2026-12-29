# Scoped software-render motion fixture. Isolated XDG, never a phone FPS claim.
extends "res://QA/V23_pilot_capture.gd"
func run():
 dir=OS.get_environment("OUT")
 vp=SubViewport.new();vp.size=Vector2i(1440,648) if OS.get_environment("WIDE")=="yes" else Vector2i(1152,648)
 vp.world_2d=World2D.new();root.add_child(vp)
 setup()
 reset_fixture(Vector2(3820,1100))
 check(w.valid(w.player),"forest player anchored")
 var start:Vector2=w.player
 var old_wallet=w.s.coin
 var old_xp=w.s.xp
 # Same fixed camera and player at each actual engine-rendered pose; arbitrary phase times, not human gameplay.
 for i in 12:
  w.t=4.0+i*0.18
  capture("wind_%02d"%i)
 check(w.player==start and w.s.coin==old_wallet and w.s.xp==old_xp,"wind is visual only")
 print("WIND_RESULT ",checks-failures,"/",checks," failures=",failures)
 w.game_audio.shutdown()
 await process_frame;await process_frame
 vp.queue_free();await process_frame;await process_frame;quit(int(failures>0))
