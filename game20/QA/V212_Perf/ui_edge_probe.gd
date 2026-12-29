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
 var failed=0
 var expected=0
 for handed in [false,true]:
  w.game_audio.prefs.left_handed=handed
  for offset in [-34.0,0.0,34.0,38.0,45.0]:
   w.menu=""
   w.clear_controls()
   var point=w.button_screen(5)+Vector2(offset*w.ui_scale,0)
   var inside_circle=point.distance_to(w.button_screen(5))<=(w.button_size(5)*0.5+3)*w.ui_scale
   touch(w,point)
   if inside_circle:
    expected+=1
    if w.menu!="bag":failed+=1
   print("OFFSET ",offset," wide ",viewport.size," handed ",handed," point ",point," inside_bag_hit ",inside_circle," result ",w.menu)
 print("BAG_HIT_FAIL ",failed,"/",expected)
 viewport.free()
 quit()
