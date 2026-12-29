extends SceneTree
var w
var viewport
var out=""
var checks=0
func _initialize():call_deferred("run")
func check(ok,desc):
 assert(ok,desc)
 checks+=1
 print("PASS ",desc)
func click(p,id=1):
 for down in [true,false]:
  var ev=InputEventScreenTouch.new()
  ev.position=p
  ev.index=id
  ev.pressed=down
  w._input(ev)
func drag(p,id=1):
 var e=InputEventScreenDrag.new()
 e.position=p
 e.index=id
 w._input(e)
func capture(name):
 var was=w.offline
 w.offline=true
 w.display()
 if out!="":assert(w.frame.save_png(out+"/"+name+".png")==OK)
 w.offline=was
func run():
 out=OS.get_environment("FILM")
 viewport=SubViewport.new()
 viewport.size=Vector2i(1440,648) if OS.get_environment("WIDE")=="yes" else Vector2i(1152,648)
 viewport.world_2d=World2D.new()
 root.add_child(viewport)
 w=load("res://World.tscn").instantiate()
 viewport.add_child(w)
 check(w.menu=="origin","new character")
 click(w.ui_screen(Vector2(218,232)))
 click(w.ui_screen(Vector2(918,557)))
 check(w.menu=="intro","class touch")
 click(w.ui_screen(Vector2(1050,52)))
 check(w.menu=="","intro skip")
 w.s.tips=false
 w.life=0
 check(is_equal_approx(w.control_scale(),0.8),"pilot auto size")
 check(is_equal_approx(w.control_fade(),0.65),"pilot auto opacity")
 check(w.button_screen(0).x>w.ui_screen(Vector2(1049,540),"right").x,"pilot controls moved outward")
 capture("01_default")
 w.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
 click(w.ui_screen(Vector2(576,476)))
 check(w.menu=="settings","settings")
 click(w.ui_screen(Vector2(910,94)))
 check(w.menu=="controls","controls screen")
 capture("02_controls")
 click(w.ui_screen(Vector2(765,203)))
 click(w.ui_screen(Vector2(765,282)))
 click(w.ui_screen(Vector2(765,361)))
 click(w.ui_screen(Vector2(765,425)))
 check(w.control_preference("performance_overlay",false),"performance overlay enabled")
 check(w.control_preference("control_size",0)==80 and w.control_preference("control_opacity",0)==65 and w.left_handed(),"size opacity left-hand")
 capture("03_controls_chosen")
 click(w.ui_screen(Vector2(576,516)))
 check(w.menu=="settings","controls back")
 click(w.ui_screen(Vector2(382,545)))
 check(w.menu=="pause","settings back")
 click(w.ui_screen(Vector2(402,413)))
 check(w.menu=="","resume")
 check(w.joy_screen().x>viewport.size.x*0.8 and w.button_screen(0).x<viewport.size.x*0.2,"mirrored action/joy")
 capture("04_mirrored")
 await create_timer(0.8).timeout
 check(w.perf_ms>0 and (w.perf_mem>0 or w.perf_mem_kind=="N/A"),"metric sample from actual _process; unknown not false zero")
 print("MEMORY_MONITOR ",w.perf_mem_kind," ",w.perf_mem)
 capture("05_metrics")
 # Press and drag with actual touchscreen events; movement axis not reversed.
 var joy=w.joy_screen()
 var e=InputEventScreenTouch.new()
 e.index=7;e.position=joy;e.pressed=true
 w._input(e)
 drag(joy+Vector2(40,0),7)
 check(w.stick==7 and w.stick_pos.x>0.6 and w.stick_pos.x<0.7,"rightward stick drag")
 e.position=joy+Vector2(40,0);e.pressed=false;w._input(e)
 check(w.stick==-1,"joy release")
 e=InputEventScreenTouch.new();e.index=6;e.position=w.button_screen(0);e.pressed=true;w._input(e)
 check(w.held==6,"left attack press")
 e.pressed=false;w._input(e)
 check(w.held==-1,"attack release")
 click(w.button_screen(5))
 check(w.menu=="bag","inventory stays top-right")
 click(w.ui_screen(Vector2(1051,75)))
 check(w.menu=="","inventory closes")
 # Existing skill targeting, granted in actual disposable fixture.
 w.s.xp=w.threshold(5);w.s.training_stage=3;w.s.trained=[0,1,2];w.s.loadout=[0,0,0]
 var pre_cancel_cooldown=w.ultimate
 var pre_cancel_bolts=w.bolts.size()
 var pre_cancel_delayed=w.delayed.size()
 var aim=w.button_screen(7)
 e=InputEventScreenTouch.new();e.index=8;e.position=aim;e.pressed=true;w._input(e)
 check(w.aim_id==8,"mirrored aim start")
 var cancel=w.ui_screen(w.mirrored_control(w.CANCEL_SPOT),w.combat_anchor())
 drag(cancel,8)
 check(w.aim_cancel,"mirrored cancel zone")
 e.position=cancel;e.pressed=false;w._input(e)
 check(w.aim_id==-1 and w.ultimate==pre_cancel_cooldown and w.bolts.size()==pre_cancel_bolts and w.delayed.size()==pre_cancel_delayed,"aim cancel no cast or cooldown/projectile change")
 var p=load("res://GameAudio.gd").new()
 p.load_preferences()
 check(p.prefs.control_size==80 and p.prefs.control_opacity==65 and p.prefs.left_handed and p.prefs.performance_overlay,"device preferences reload")
 p.free()
 w.game_audio.shutdown()
 await process_frame
 await process_frame
 print("V21_CONTROLS_PASS ",checks)
 quit()
