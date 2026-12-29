extends SceneTree
var w
var vp
var out
var checks=0
var failures=0
var ticks=0
func _initialize():call_deferred("run")
func check(ok,name):
 checks+=1
 if not ok:failures+=1
 print(("PASS " if ok else "FAIL ")+name)
func capture(name):
 w.offline=true
 w.frame.fill(Color(0,0,0,0))
 w.display()
 check(w.frame.save_png(out+"/"+name+".png")==OK,"capture "+name)
func click(at,id=8):
 var e=InputEventScreenTouch.new();e.index=id;e.position=at;e.pressed=true;w._input(e)
 e.pressed=false;w._input(e)
func touch_move(dir,id=7):
 var e=InputEventScreenTouch.new();e.index=id;e.position=w.joy_screen();e.pressed=true;w._input(e)
 var drag=InputEventScreenDrag.new();drag.index=id;drag.position=e.position+dir*60*w.ui_scale;w._input(drag)
 return e
func release(e):
 e.pressed=false;w._input(e)
func position():
 return w._inn.position if w._inn.active else w.player
func move_to(target,limit=240):
 for i in limit:
  var p=position()
  if p.distance_to(target)<4:return true
  var e=touch_move(p.direction_to(target))
  var moving=w._inn.stick if w._inn.active else w.stick_pos
  if moving.length()<0.9:release(e);return false
  w.game(1.0/60,moving,false)
  ticks+=1
  release(e)
 return position().distance_to(target)<4
func stable_snapshot():
 return {"q":w.s.q,"coin":w.s.coin,"xp":w.s.xp,"ore":w.s.ore,"leaf":w.s.leaf,"pot":w.s.pot,"hp":w.hp,"clock":w.clock,"round":w.s.round,"rescue":w.s.rescued,"used":w.s.used.duplicate(true),"pack":w.s.pack.duplicate(true),"encounters":w.s.encounters.duplicate(true)}
func setup():
 w=load("res://World.tscn").instantiate();vp.add_child(w);w.set_process(false)
 w.offline=true;w.menu="";w.s.role=0;w.role=0;w.s.intro_done=true;w.s.q=2;w.s.round=1;w.s.rescued=false;w.s.tips=false;w.s.onboarding=4
 w.s.coin=37;w.s.ore=2;w.s.leaf=3;w.s.pot=2;w.s.xp=w.threshold(4);w.hp=w.cap()-31
 w.sprint=false;w.inv=0;w.cast=0;w.pose=0;w.swing=0;w.dash=0;w.combat_time=0
 w.position_test(Vector2(1104,920));w.foes.clear();w.wild.clear();w.shots.clear();w.bolts.clear();w.delayed.clear()
 w.clock=303;w.light_time();w.t=4
func run():
 out=OS.get_environment("OUT")
 vp=SubViewport.new();vp.size=Vector2i(1440,648) if OS.get_environment("WIDE")=="yes" else Vector2i(1152,648);vp.world_2d=World2D.new();root.add_child(vp)
 setup()
 capture("01_square")
 # Exterior route from approved read-only geometry; actual joystick.
 for p in [Vector2(1016,1008),Vector2(1016,1136),Vector2(952,1200),Vector2(808,1208),Vector2(800,1216)]:
  check(move_to(p),"walk from square to "+str(p))
 check(w.player.distance_to(w._inn.DOOR)<5,"arrived exterior threshold via touch")
 w.camera.position=w._inn.DOOR-Vector2(0,18);capture("02_exterior")
 check(w.near()!=null and w.near().k=="inn","action context entry")
 var before=stable_snapshot()
 # Verify current save while inside, no use of a real personal record.
 w.offline=false
 click(w.button_screen(4));w.offline=true
 check(w._inn.active and w.vault==-1 and w.player==w._inn.DOOR,"action enters independent room, outdoor anchor kept")
 check(stable_snapshot()==before,"entry no resource/story/clock mutation")
 capture("03_inside")
 var keeper=w.tex("innKeeper0").get_image()
 check(keeper.get_height()==128 and keeper.get_used_rect().size.y>=124,"adult keeper source full alpha height")
 var baked_keeper=w.baked("innKeeper0",w.tex("innKeeper0"),w.grid_size(roundi(50.0*keeper.get_width()/keeper.get_height())),50).get_image()
 check(baked_keeper.get_used_rect().size.y>=24,"adult keeper displayed opaque height at least 48")
 var e=touch_move(Vector2.UP)
 check(w._inn.stick.length()>0.9,"interior joystick claims touch")
 w.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
 check(w._inn.touch_id==-1 and w._inn.stick==Vector2.ZERO,"focus loss clears interior touch")
 release(e)
 for p in [Vector2(0,34),Vector2(-140,34),Vector2(-238,4)]:
  check(move_to(p),"walk room to counter "+str(p))
 check(w._inn.action_name()=="Konuş","innkeeper reachable across counter")
 capture("04_keeper")
 click(w.button_screen(4))
 check(w._inn.dialog,"innkeeper dialogue")
 capture("05_dialog")
 w.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
 check(w._inn.active and not w._inn.dialog,"Android back closes dialog not room")
 for p in [Vector2(-140,34),Vector2(140,34),Vector2(246,-32)]:
  check(move_to(p),"walk to bench "+str(p))
 check(w._inn.action_name()=="Dinlen","bench reachable")
 click(w.button_screen(4))
 check(w._inn.resting>0,"rest has actual temporary action state")
 capture("06_rest")
 for i in 110:w.game(1.0/60,Vector2.ZERO,false)
 check(w._inn.resting==0 and stable_snapshot()==before,"rest grants no health, time, currency, loot or quest mutation")
 # Objects block movement and local room boundaries are real.
 check(not w._inn.valid(Vector2(-268,95)) and not w._inn.valid(Vector2(246,-74)) and not w._inn.valid(Vector2(-500,0)),"furniture and boundary solids")
 # Save while inside at local coordinates; old record schema only, outdoor anchor.
 w.offline=false;check(w.save(),"save while inside")
 w.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
 w.notification(Node.NOTIFICATION_APPLICATION_RESUMED)
 check(w._inn.active and w._inn.touch_id==-1 and w._inn.stick==Vector2.ZERO,"Android pause keeps safe room + clears controls")
 w.offline=true
 var saved=w.SaveStore.read_record(w.SaveStore.CURRENT,true)
 check(saved!=null and saved.last==[800.0,1216.0] and saved.player_hp==before.hp and saved.q==before.q and saved.coin==before.coin,"saved outdoor threshold, HP and q")
 check(not saved.has("inn") and not saved.has("room") and not saved.has("interior"),"no extra save schema")
 for p in [Vector2(140,34),Vector2(0,34),Vector2(0,193)]:
  check(move_to(p),"walk interior toward exit "+str(p))
 check(w._inn.action_name()=="Çık","physical door action")
 click(w.button_screen(4))
 check(not w._inn.active and w.player==w._inn.DOOR and w.valid(w.player) and w.vault==-1,"physical exit restores exterior")
 check(stable_snapshot()==before,"exit no game state mutation")
 capture("07_exit")
 click(w.button_screen(4))
 check(w._inn.active,"repeat entry")
 w.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
 check(not w._inn.active and w.player==w._inn.DOOR,"Android back exits to verified anchor")
 # Close/reload disposable file created above.
 if w.game_audio!=null:w.game_audio.shutdown()
 w.free()
 w=load("res://World.tscn").instantiate();vp.add_child(w);w.set_process(false)
 check(not w._inn.active and w.player==Vector2(800,1216) and w.vault==-1,"reload exterior, not interior or vault")
 check(w.hp==before.hp and w.s.q==before.q and w.s.coin==before.coin and w.s.ore==before.ore,"reload preserves HP, quest and economy")
 capture("08_reload")
 print("INN_RESULT ",checks-failures,"/",checks," ticks=",ticks," failures=",failures)
 if w.game_audio!=null:w.game_audio.shutdown()
 vp.free();await process_frame;quit(1 if failures else 0)
