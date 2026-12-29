extends SceneTree
func _initialize():call_deferred("run")
func touch(w,p):
 var e=InputEventScreenTouch.new()
 e.index=7
 e.position=p
 e.pressed=true
 w._input(e)
 e=InputEventScreenTouch.new()
 e.index=7
 e.position=p
 e.pressed=false
 w._input(e)
func run():
 var viewport=SubViewport.new()
 viewport.size=Vector2i(1440,648) if OS.get_environment("WIDE")=="yes" else Vector2i(1152,648)
 viewport.world_2d=World2D.new()
 root.add_child(viewport)
 var w=load("res://World.tscn").instantiate()
 viewport.add_child(w)
 w.set_process(false)
 w.offline=true
 w.s.q=5
 w.s.intro_done=true
 w.menu=""
 w.refresh_layout()
 var checks=0
 var failed=0
 for location in [Vector2(1100,948),Vector2(6300,500)]:
  w.player=location
  for handed in [false,true]:
   w.game_audio.prefs.left_handed=handed
   for offset in [-34.0,0.0,34.0,38.0,45.0]:
    w.menu=""
    w.clear_controls()
    var point=w.button_screen(5)+Vector2(offset*w.ui_scale,0)
    var expected="bag" if point.distance_to(w.button_screen(5))<=(w.button_size(5)*0.5+3)*w.ui_scale else "map"
    touch(w,point)
    checks+=1
    var ok=w.menu==expected
    if not ok:failed+=1
    print("OFFSET ",offset," wide ",viewport.size," p ",location," handed ",handed," expected ",expected," result ",w.menu," pass ",ok)
   w.menu=""
   touch(w,w.ui_screen(w.RADAR,"right"))
   checks+=1
   if w.menu!="map":failed+=1
   print("RADAR_CENTER ",location," handed ",handed," result ",w.menu)
 print("BAG_AND_RADAR_FIXED ",checks-failed,"/",checks)
 viewport.free()
 quit(1 if failed else 0)
