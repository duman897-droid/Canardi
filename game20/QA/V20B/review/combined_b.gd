extends SceneTree
var world
var viewport_wrap
var out
var checks=0
func _initialize():call_deferred("run")
func ensure(condition,label):
 assert(condition,label)
 print("PASS ",label)
 checks+=1
func touch(pos, id, down):
 var ev=InputEventScreenTouch.new()
 ev.index=id
 ev.position=pos
 ev.pressed=down
 world._input(ev)
func click(pos,id=1):
 touch(pos,id,true)
 touch(pos,id,false)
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
 ensure(not quit_on_go_back and not auto_accept_quit,"A back configuration")
 ensure(world.menu=="origin" and world.game_audio.enabled,"fresh normal scene/audio enabled")
 capture("01_origin")
 click(world.ui_screen(Vector2(560,200)))
 click(world.ui_screen(Vector2(918,557)))
 ensure(world.menu=="intro" and world.s.role==1 and world.s.difficulty==1,"touch class Archer / new default difficulty Macera")
 click(world.ui_screen(Vector2(1050,52)))
 ensure(world.menu=="" and world.s.intro_done and world.s.onboarding==0,"touch skip intro / movement tutorial")
 capture("02_field")
 for i in range(8):world.tick_audio(.1)
 ensure(world.game_audio.layers.music.key=="music_town" and world.game_audio.layers.ambient.key=="amb_valley","town music and valley ambience set")
 var before=world.player
 var before_t=world.t
 var before_clock=world.clock
 world.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
 ensure(world.menu=="pause","back pauses")
 world.tick_audio(.1)
 ensure(world.game_audio.suspended,"pause audio suspended")
 capture("03_pause")
 click(world.ui_screen(Vector2(576,476)))
 ensure(world.menu=="settings","touch settings")
 capture("04_settings")
 click(world.ui_screen(Vector2(720,447)))
 ensure(world.s.difficulty==2,"touch difficulty cycles Macera→Zorlu")
 click(world.ui_screen(Vector2(535,140)))
 ensure(world.game_audio.prefs.master==75,"touch master minus / persisted preference")
 click(world.ui_screen(Vector2(720,395)))
 ensure(world.reduced_fx and world.s.reduced_fx,"touch reduced effects setting")
 click(world.ui_screen(Vector2(765,545)))
 var store=load("res://SaveStore.gd")
 var manual=store.read_record(store.MANUAL_BACKUP,true)
 ensure(manual!=null and manual.difficulty==2 and manual.reduced_fx,"manual backup normal current record")
 capture("05_settings_changed")
 world.game(.04,Vector2.RIGHT,true)
 ensure(world.player==before and world.clock==before_clock and world.t==before_t,"paused game frozen")
 click(world.ui_screen(Vector2(382,545)))
 ensure(world.menu=="pause","settings back touch")
 world.set_safe_rect(Rect2(66,12,1330,613))
 click(world.ui_screen(Vector2(402,413)))
 ensure(world.menu=="","asymmetric simulated safe-area touch resume")
 for i in range(5):world.tick_audio(.1)
 ensure(not world.game_audio.suspended,"audio resumes normally")
 capture("06_field_resumed")
 var cu=world.game_audio.sfx_played
 var j=world.ui_screen(world.JOY,"left")
 touch(j,4,true)
 var drag=InputEventScreenDrag.new()
 drag.index=4
 drag.position=j+Vector2(40,8)
 world._input(drag)
 for i in range(30):
  world.game(.04,world.stick_pos,false)
 touch(drag.position,4,false)
 ensure(world.stick==-1 and world.player.distance_to(before)>=72 and world.s.onboarding==1,"actual joystick touch movement completes tutorial")
 ensure(world.game_audio.sfx_played>cu,"footstep cue triggered by movement")
 capture("07_movement")
 cu=world.game_audio.sfx_played
 touch(world.button_screen(0),5,true)
 world.game(.04,Vector2.ZERO,world.held>=0)
 touch(world.button_screen(0),5,false)
 ensure(world.s.onboarding==2 and world.swing>0,"actual held attack advances tutorial")
 ensure(world.game_audio.sfx_played>cu and world.game_audio.last_cue.has("bow"),"normal attack triggers bow cue")
 capture("08_attack")
 for i in range(12):world.game(.04,Vector2.ZERO,false)
 click(world.button_screen(1))
 ensure(world.s.onboarding==3 and world.dash>0,"touch dash advances tutorial")
 capture("09_dash")
 world.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
 var state=store.read_record(store.CURRENT,true)
 ensure(state!=null and state.difficulty==2 and state.onboarding==3 and state.reduced_fx,"application pause saves B progression/settings with A store validation")
 world.notification(Node.NOTIFICATION_APPLICATION_RESUMED)
 world.game_audio.shutdown()
 print("INDEPENDENT_B_PASS checks=",checks)
 quit()
