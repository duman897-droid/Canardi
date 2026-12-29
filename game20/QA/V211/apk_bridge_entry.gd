extends SceneTree
var w
var checks=0
var failures=0
func _initialize():call_deferred("run")
func check(ok,label):
 checks+=1
 if not ok:
  failures+=1
  push_error("FAIL "+label)
 else:print("PASS ",label)
func touch(p,down,id=3):
 var e=InputEventScreenTouch.new()
 e.index=id;e.position=p;e.pressed=down
 w._input(e)
func click(p,id=3):
 touch(p,true,id)
 touch(p,false,id)
func walk_axis(v,goal,axis):
 var joy=w.joy_screen()
 touch(joy,true,5)
 var drag=InputEventScreenDrag.new()
 drag.index=5;drag.position=joy+v*60
 w._input(drag)
 var steps=0
 var sizes=[]
 while steps<600 and absf((w.player.x if axis==0 else w.player.y)-goal)>6:
  w.game(1.0/60,w.stick_pos,false)
  sizes.append(w.c_hero_height())
  steps+=1
  if (v.x>0 and axis==0 and w.player.x>=goal) or (v.x<0 and axis==0 and w.player.x<=goal):break
  if (v.y>0 and axis==1 and w.player.y>=goal) or (v.y<0 and axis==1 and w.player.y<=goal):break
 touch(joy,false,5)
 print("WALK ",v," goal=",goal," position=",w.player," ticks=",steps," size=",sizes.min() if not sizes.is_empty() else -1,"..",sizes.max() if not sizes.is_empty() else -1)
 return sizes
func run():
 var vp=SubViewport.new()
 vp.size=Vector2i(1440,648);vp.world_2d=World2D.new();root.add_child(vp)
 w=load("res://World.tscn").instantiate();vp.add_child(w);w.set_process(false)
 var is_exact=OS.get_environment("EXACT")=="yes"
 if is_exact:
  check(not ResourceLoader.exists("res://QA/WorldQA.gd") and w._qa==null,"QA runtime absent in exact APK")
 if OS.get_environment("MODE")=="restart":
  check(w.menu=="" and w.role==2 and w.s.intro_done,"reload normal mage run")
  check(w.player.x>2150 and absf(w.player.y-900)<9,"crossed bridge position retained")
  if w.game_audio!=null:w.game_audio.shutdown()
  await process_frame
  await create_timer(0.2).timeout
  vp.free()
  await process_frame
  print("APK_BRIDGE_RESTART ",checks-failures,"/",checks," failures=",failures)
  quit(1 if failures else 0)
  return
 check(w.menu=="origin","new normal run")
 click(w.ui_screen(Vector2(934,231)));click(w.ui_screen(Vector2(918,557)))
 check(w.menu=="intro" and w.role==2,"mage class selected by touch")
 click(w.ui_screen(Vector2(1034,34)))
 check(w.menu=="" and w.s.intro_done,"intro skipped")
 walk_axis(Vector2.UP,900,1)
 check(absf(w.player.y-900)<8,"real approach route y900")
 click(w.button_screen(6))
 check(w.sprint,"real sprint toggle")
 var sizes=walk_axis(Vector2.RIGHT,1778,0)
 check(w.player.x>1768 and w.player.x<1790 and w.valid(w.player),"mage sprint normal input reaches bridge")
 check(not sizes.is_empty() and sizes.all(func(h):return h==52),"consistent world scale all the way across approach")
 var at_bridge=w.player
 var old=w.c_hero_height()
 touch(w.button_screen(0),true,7)
 w.game(1.0/60,Vector2.ZERO,true)
 touch(w.button_screen(0),false,7)
 check(w.swing>0 and w.c_hero_height()==old and old==52,"mage normal touch attack stable height on bridge")
 w.offline=true
 w.display()
 var dir=OS.get_environment("OUT")
 if not dir.is_empty():check(w.frame.save_png(dir+"/apk_mage_bridge.png")==OK,"compiled engine frame")
 w.offline=false
 # normal recovery, then move past bridge toward forest
 for i in 25:w.game(1.0/60,Vector2.ZERO,false)
 sizes=walk_axis(Vector2.RIGHT,2160,0)
 check(w.player.x>2150 and sizes.all(func(h):return h==52),"actual bridge-to-forest normal walk and scale stable")
 check(w.valid(w.player),"route end valid")
 check(w.save(),"normal current save after journey")
 if w.game_audio!=null:w.game_audio.shutdown()
 w.set_process(false)
 await process_frame
 await process_frame
 await create_timer(0.2).timeout
 vp.free()
 await process_frame
 print("APK_BRIDGE_RESULT ",checks-failures,"/",checks," failures=",failures)
 quit(1 if failures else 0)
