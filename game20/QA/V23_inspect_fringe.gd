extends SceneTree
func _initialize():call_deferred("run")
func run():
 var vp=SubViewport.new();vp.size=Vector2i(1152,648);vp.world_2d=World2D.new();root.add_child(vp)
 var w=load("res://World.tscn").instantiate();vp.add_child(w);w.set_process(false);w.offline=true
 w.menu="";w.s.intro_done=true;w.s.q=5;w.s.tips=false
 for center in [Vector2(1104,920),Vector2(800,1216),Vector2(1780,900)]:
  w.position_test(center);w.camera.position=center-Vector2(0,18)
  print("CENTER ",center)
  for a in w.props:
   if not a.k.begins_with("crown") or w.art_v23_at(a.p):continue
   if absf(a.p.x-center.x)>576+a.h*.65 or a.p.y<center.y-350 or a.p.y-a.h>center.y+306:continue
   print("FRINGE ",a.k," p=",a.p," h=",a.h," biome=",w.biome(a.p))
 w.game_audio.shutdown();await process_frame;vp.queue_free();await process_frame;quit()
