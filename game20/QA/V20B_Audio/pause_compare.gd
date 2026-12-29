extends SceneTree
var world
func _initialize():call_deferred("run")
func tap(p):
 for b in [true,false]:
  var e=InputEventScreenTouch.new()
  e.index=0
  e.position=world.ui_screen(p)
  e.pressed=b
  world._input(e)
func frame(name):
 var orig=world.offline
 world.offline=true
 world.display()
 assert(world.frame.save_png(OS.get_environment("OUT")+"/"+name+".png")==OK)
 world.offline=orig
func run():
 var v=SubViewport.new()
 v.size=Vector2i(1152,648)
 v.world_2d=World2D.new()
 root.add_child(v)
 world=load("res://World.tscn").instantiate()
 v.add_child(world)
 assert(world.menu=="origin")
 frame("origin")
 tap(Vector2(218,232))
 tap(Vector2(918,557))
 assert(world.menu=="intro")
 tap(Vector2(1050,52))
 assert(world.menu=="")
 world.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
 assert(world.menu=="pause")
 frame("pause")
 if world.has_method("settings_panel"):
  tap(Vector2(576,476))
  assert(world.menu=="settings")
  frame("settings")
  world.game_audio.shutdown()
 print("MATCHED_PAUSE_CAPTURE_PASS ",v.size)
 quit(0)
