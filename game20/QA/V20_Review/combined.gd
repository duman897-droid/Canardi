extends SceneTree
var world
var viewport_wrap
var out
func _initialize():call_deferred("run")
func click(pos, id=1):
 for press in [true,false]:
  var ev=InputEventScreenTouch.new()
  ev.index=id
  ev.position=pos
  ev.pressed=press
  world._input(ev)
func capture(name):
 world.offline=true
 world.frame.fill(Color(0,0,0,0))
 world.display()
 assert(world.frame.get_size()==Vector2i(1440,648))
 assert(world.frame.save_png(out+"/"+name+".png")==OK)
 world.offline=false
func run():
 out=OS.get_environment("OUT")
 viewport_wrap=SubViewport.new()
 viewport_wrap.size=Vector2i(1440,648)
 viewport_wrap.world_2d=World2D.new()
 root.add_child(viewport_wrap)
 world=load("res://World.tscn").instantiate()
 viewport_wrap.add_child(world)
 assert(not quit_on_go_back and not auto_accept_quit)
 assert(world.menu=="origin")
 capture("01_origin")
 click(world.ui_screen(Vector2(560,200)))
 click(world.ui_screen(Vector2(918,557)))
 assert(world.menu=="intro")
 capture("02_intro")
 click(world.ui_screen(Vector2(1050,52)))
 assert(world.menu=="" and world.s.intro_done and world.s.role==1)
 capture("03_field")
 var before=world.player
 var before_t=world.t
 var before_clock=world.clock
 world.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
 assert(world.menu=="pause")
 world.game(.04,Vector2.RIGHT,true)
 assert(world.player==before and world.clock==before_clock and world.t==before_t)
 capture("04_pause")
 click(world.ui_screen(Vector2(402,413)))
 assert(world.menu=="")
 click(world.button_screen(5))
 assert(world.menu=="bag")
 world.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
 assert(world.menu=="")
 world.hurt(21)
 var after=world.hp
 assert(after<world.cap())
 world.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
 var store=load("res://SaveStore.gd")
 var state=store.read_record("user://canardi_20.save",true)
 assert(state.player_hp==after and state.pot==world.s.pot and state.role==1)
 world.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
 assert(world.menu=="pause")
 capture("05_hurt_paused")
 # Reported OS safe area unavailable headless; use safe_rect mapping only for input roundtrip.
 world.set_safe_rect(Rect2(66,12,1330,613))
 click(world.ui_screen(Vector2(402,413)))
 assert(world.menu=="")
 capture("06_hurt_resumed")
 print("INDEPENDENT_COMBINED_PASS 20:9 actual SubViewport, class1 chosen by touch, introductory tap, back pauses, movement frozen, centered resume, bag back, HP and pot saved after application-pause notification, safe rect centered resume")
 quit()
