extends SceneTree
var w
var assertions=0
func _initialize():call_deferred("run")
func check(ok, label):
 assertions+=1
 if not ok:
  push_error("FAIL "+label)
  quit(1)
  assert(ok,label)
 print("PASS ",label)
func click(p,id=3):
 for down in [true,false]:
  var e=InputEventScreenTouch.new()
  e.position=p
  e.index=id
  e.pressed=down
  w._input(e)
func run():
 var vp=SubViewport.new()
 vp.size=Vector2i(1440,648)
 vp.world_2d=World2D.new()
 root.add_child(vp)
 w=load("res://World.tscn").instantiate()
 vp.add_child(w)
 w.set_process(false)
 check(not ResourceLoader.exists("res://QA/WorldQA.gd"),"QA driver absent from packaged resources")
 check(w._qa==null,"normal gameplay does not instantiate QA")
 var mode=OS.get_environment("MODE")
 if mode=="restart":
  check(w.s.q==1 and w.s.intro_done and w.role==0 and not w.save_warning and not w.save_unavailable,"new process reloads normal quest and class")
  check(w.player.distance_to(Vector2(940,830))<15,"walked player position retained")
  check(w.s.pot==3,"potion count retained")
 else:
  check(w.menu=="save_warning" and w.save_unavailable,"all test records unreadable warning")
  click(w.ui_screen(Vector2(576,337)))
  check(w.save_reset_confirm,"explicit recovery confirmation")
  click(w.ui_screen(Vector2(402,413)))
  check(w.menu=="origin" and not w.save_unavailable,"confirmed reset enables recording")
  click(w.ui_screen(Vector2(218,280)))
  click(w.ui_screen(Vector2(918,557)))
  check(w.menu=="intro" and w.role==0,"normal class selection")
  click(w.ui_screen(Vector2(1034,34)))
  check(w.menu=="" and w.s.intro_done,"normal intro skip")
  for dest in [Vector2(940,948),Vector2(940,830)]:
   for i in 200:
    if w.player.distance_to(dest)<8:break
    w.game(1.0/60,w.player.direction_to(dest),false)
  check(w.player.distance_to(w.town[0].p)<98,"walked to Mina")
  click(w.button_screen(4))
  check(w.menu=="mina","actual touch interaction")
  click(w.ui_screen(Vector2(424,556)))
  check(w.s.q==1 and w.s.training_stage==1,"actual quest acceptance")
  w.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
  check(w.menu=="pause","back notification opens pause")
  click(w.ui_screen(Vector2(576,476)))
  check(w.menu=="settings","normal settings touch")
  click(w.ui_screen(Vector2(910,94)))
  check(w.menu=="controls","control settings touch")
  click(w.ui_screen(Vector2(765,425)))
  check(w.control_preference("performance_overlay",false),"telemetry enabled")
  click(w.ui_screen(Vector2(576,516)))
  click(w.ui_screen(Vector2(382,545)))
  click(w.ui_screen(Vector2(402,413)))
  check(w.menu=="","controls→settings→pause→resume")
  w.set_process(true)
  await create_timer(0.7).timeout
  w.set_process(false)
  check(w.perf_ms>0 and (w.perf_mem>0 or w.perf_mem_kind=="N/A"),"actual runtime timing and honest memory")
  print("APK_METRIC_HOST_ONLY ",w.perf_fps," ",w.perf_ms," ",w.perf_mem_kind," ",w.perf_mem)
  w.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
  check(w.menu=="pause","back pauses after playing")
  click(w.ui_screen(Vector2(750,413)))
  check(w.s.q==1 and not w.save_unavailable,"normal leave path stores progress")
 if w.game_audio!=null:w.game_audio.shutdown()
 vp.free()
 await process_frame
 print("EXACT_APK_ENTRY ",mode," checks=",assertions)
 quit()
