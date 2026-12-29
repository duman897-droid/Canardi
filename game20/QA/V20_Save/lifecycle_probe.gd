extends SceneTree
func _initialize():call_deferred("run")

func capture(w, name):
 var target=OS.get_environment("CAPTURES")
 if target.is_empty():return
 w.offline=true
 w.display()
 assert(w.frame.save_png(target+"/"+name+".png")==OK)
 w.offline=false

func fixture(w):
 w.menu="origin"
 w.preview=2
 w.choose_origin()
 w.menu=""
 w.s.intro_done=true
 w.s.q=5
 w.s.rescued=true
 w.s.xp=w.threshold(8)
 w.hp=w.cap()
 w.s.coin=347
 w.s.oaths=[0,0,2]
 w.s.trials=[-1,-1,4]
 w.s.vaults=[0,1]
 w.s.reduced_fx=true
 w.reduced_fx=true
 w.s.pot=4
 w.s.pack.append(w.roll_item(7,2,1))
 w.s.shipments=[1]
 w.s.towns=[0,2]
 w.position_test(Vector2(1100,948))
 w.save()

func assert_fixture(w):
 assert(w.s.role==2 and w.s.discipline==2 and w.level()==8)
 assert(w.s.q==5 and w.s.intro_done and w.s.rescued)
 assert(w.s.coin==347 and w.s.oaths==[0,0,2] and w.s.trials==[-1,-1,4])
 assert(w.s.vaults==[0,1] and w.s.equipped[0].school==2 and w.s.pack.size()==1)
 assert(w.s.shipments==[1] and w.s.towns==[0,2] and w.s.pot==4 and w.reduced_fx)

func run():
 var w=load("res://World.tscn").instantiate()
 root.add_child(w)
 var mode=OS.get_environment("MODE")
 if mode=="old_seed":
  fixture(w)
  w.hurt(37)
  w.save()
  print("OLD_SEED_HP ",w.hp,"/",w.cap())
 elif mode=="old_restart":
  assert_fixture(w)
  assert(w.hp==w.cap())
  capture(w,"v19_before")
  print("V19_RESET_REPRO ",w.hp,"/",w.cap())
 elif mode=="migrate":
  assert_fixture(w)
  assert(w.hp==w.cap())
  assert(w.save())
  assert(FileAccess.file_exists("user://canardi_20.save") and FileAccess.file_exists("user://canardi_20.save.bak"))
  assert(w.s.save_version==20)
  print("V20_LEGACY_MIGRATION_OK ",w.save_source," HP=",w.hp,"/",w.cap())
 elif mode=="fresh":
  assert(ProjectSettings.get_setting("application/config/quit_on_go_back")==false)
  assert(ProjectSettings.get_setting("application/config/auto_accept_quit")==false)
  fixture(w)
  # Damage, Android notification via the same node path, pause, then touch Resume.
  w.hurt(37)
  var damaged=w.hp
  assert(damaged==w.cap()-36)
  w.menu="bag"
  w.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
  assert(w.menu=="")
  w.held=1
  w.stick=2
  w.stick_pos=Vector2(1,1)
  w.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
  assert(w.menu=="pause" and w.held==-1 and w.stick==-1 and w.stick_pos==Vector2.ZERO)
  var pos=w.player
  var clock=w.clock
  w.game(.04,Vector2.RIGHT,true)
  assert(w.player==pos and w.clock==clock and w.hp==damaged)
  capture(w,"v20_pause")
  w.press_test(7,Vector2(402,413),true)
  w.press_test(7,Vector2(402,413),false)
  assert(w.menu=="")
  w.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
  var store=load("res://SaveStore.gd")
  var state=store.read_record("user://canardi_20.save",true)
  assert(state.player_hp==damaged and state.pot==4)
  # Potion remains the V19 behavior (no cooldown was implemented there).
  w.action(3)
  assert(w.hp==w.cap() and w.s.pot==3)
  w.inv=0
  w.hurt(55)
  assert(w.hp==w.cap()-54)
  capture(w,"v20_before_exit")
  w.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
  assert(w.menu=="pause")
  w.press_test(3,Vector2(750,413),true)
  w.press_test(3,Vector2(750,413),false)
  assert(store.read_record("user://canardi_20.save",true).player_hp==w.cap()-54)
  assert(store.read_record("user://canardi_20.save",true).pot==3)
  assert(store.read_record("user://canardi_20.save.bak",true).player_hp==w.cap())
  print("BACK_PAUSE_TOUCH_SAVE_EXIT_OK HP=",w.hp,"/",w.cap())
 elif mode=="restart":
  assert(w.s.role==2 and w.level()==8 and w.hp==w.cap()-54 and w.s.pot==3)
  assert(w.s.vaults==[0,1] and w.s.coin==347 and w.s.shipments==[1])
  assert(w.menu=="" and not w.save_warning)
  capture(w,"v20_after_restart")
  print("V20_RESTART_HP_OK ",w.hp,"/",w.cap()," POT=",w.s.pot)
 elif mode=="recover":
  assert(w.menu=="save_warning" and w.save_warning and not w.save_unavailable)
  assert(w.save_source=="user://canardi_20.save.bak")
  assert(w.hp==w.cap() and w.s.pot==3 and w.s.coin==347)
  assert(not w.save())
  capture(w,"v20_warning")
  w.press_test(1,Vector2(402,413),true)
  w.press_test(1,Vector2(402,413),false)
  assert(w.menu=="" and not w.save_warning)
  var store=load("res://SaveStore.gd")
  assert(store.read_record("user://canardi_20.save",true).player_hp==w.cap())
  assert(store.read_record("user://canardi_20.save.bak",true).player_hp==w.cap())
  print("V20_BACKUP_REPAIR_OK")
 elif mode=="legacy_recover":
  assert_fixture(w)
  assert(w.menu=="save_warning" and w.save_warning and not w.save_unavailable)
  assert(w.save_source=="user://canardi_18.save")
  w.press_test(1,Vector2(402,413),true)
  w.press_test(1,Vector2(402,413),false)
  assert(FileAccess.file_exists("user://canardi_20.save"))
  print("V20_LEGACY_FALLBACK_OK")
 elif mode=="blocked":
  assert(w.menu=="save_warning" and w.save_warning and w.save_unavailable)
  capture(w,"v20_unavailable")
  w.press_test(1,Vector2(402,413),true)
  w.press_test(1,Vector2(402,413),false)
  assert(w.save_unavailable and not w.save())
  print("V20_NO_VALID_SOURCE_READ_ONLY_OK")
 else:
  assert(false)
 quit()
