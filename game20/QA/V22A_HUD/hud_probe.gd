extends SceneTree
var w
var d=""
var n=0
var bad=0
func _initialize():call_deferred("run")
func check(ok,name):
 n+=1
 if not ok:bad+=1
 print("PASS " if ok else "FAIL ",name)
func touch(p,id=1,pressed=true):
 var e=InputEventScreenTouch.new();e.position=p;e.index=id;e.pressed=pressed;w._input(e)
func click(p,anchor="center"):
 var q=w.ui_screen(p,anchor);touch(q,3,true);touch(q,3,false)
func drag(p,id=1):
 var e=InputEventScreenDrag.new();e.position=p;e.index=id;w._input(e)
func shot(name):
 w.display();check(w.frame.save_png(d+"/"+name+".png")==OK,"actual "+name)
func ticks(count):
 for i in count:
  w.game(1.0/60.0,Vector2.ZERO,false)
  w.t+=1.0/60.0
func run():
 d=OS.get_environment("OUT")
 var vp=SubViewport.new();vp.size=Vector2i(1440,648) if OS.get_environment("WIDE")=="yes" else Vector2i(1152,648);vp.world_2d=World2D.new();root.add_child(vp)
 w=load("res://World.tscn").instantiate();vp.add_child(w);w.set_process(false);w.offline=true
 check(w.menu=="origin","fresh origin")
 click(Vector2(936,300));click(Vector2(918,557));check(w.menu=="intro" and w.role==2,"mage origin")
 click(Vector2(1060,40));check(w.menu=="" and w.s.q==0,"skip to q0")
 shot("chapter_notice")
 ticks(170);check(w.life<=0,"notice expires before tutorial")
 shot("right_hand_move")
 w.handle_back();check(w.menu=="pause","Android back handler")
 click(Vector2(576,476));click(Vector2(910,94));check(w.menu=="controls","controls menu")
 click(Vector2(765,361));check(w.left_handed(),"left-handed touch preference")
 click(Vector2(576,516));click(Vector2(382,545));click(Vector2(402,413));check(w.menu=="","close settings")
 shot("left_hand_move")
 var joy=w.joy_screen()
 check(joy.x>vp.size.x*0.5,"joystick mirrored")
 touch(joy,1,true)
 for j in 300:
  var target=w.town[0].p
  if w.player.distance_to(target)<71:break
  drag(joy+w.player.direction_to(target)*70*w.ui_scale,1)
  w.game(1.0/60.0,w.stick_pos,false);w.t+=1.0/60
 touch(joy,1,false)
 w.camera.position=w.player-Vector2(0,18)
 check(w.player.distance_to(w.town[0].p)<98 and w.s.onboarding==1,"normal mirrored joystick to Mina")
 # Visualize the role-neutral quest guidance (tutorial complete fixture only).
 var old_step=w.s.onboarding;w.s.onboarding=4;w.life=0
 shot("left_hand_talk")
 w.s.onboarding=old_step
 touch(w.button_screen(4),2,true);touch(w.button_screen(4),2,false)
 check(w.menu=="mina","mirrored interaction")
 shot("mina_dialogue")
 click(Vector2(424,556));check(w.s.q==1 and w.menu=="","quest accepts")
 shot("quest_notice")
 ticks(170);shot("attack_tutorial")
 # Synthetic item fixture; item level is informational. Verify equip affordance unchanged.
 w.s.pack.append({"slot":0,"power":99,"grade":3,"lv":20,"school":2})
 touch(w.button_screen(5),2,true);touch(w.button_screen(5),2,false)
 check(w.menu=="bag","bag open")
 shot("high_level_item")
 click(Vector2(609,481));check(w.s.equipped[0].lv==20 and w.level()==1,"item level not character requirement")
 shot("equipped_item")
 var vendor=w.vendor_item(0)
 check(vendor.lv==w.level() and vendor.school==2,"vendor item level and class unchanged")
 # Display only merchant panel to read semantic label; real merchant data source unchanged.
 w.menu="vendor";w.economy_slot=0
 shot("vendor")
 print("SUMMARY ",n-bad,"/",n," failures=",bad)
 if w.game_audio!=null:w.game_audio.shutdown()
 vp.free();quit(1 if bad else 0)
