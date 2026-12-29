extends SceneTree
const SaveStore=preload("res://SaveStore.gd")
var w
var checks=0
var fails=0
func _initialize():call_deferred("run")
func check(c,txt):
 checks+=1
 print(("PASS " if c else "FAIL ")+txt)
 if not c:fails+=1
func touch(p):
 w.press_test(1,w.ui_screen(p),true)
 w.press_test(1,w.ui_screen(p),false)
func close():
 w.game_audio.shutdown()
 await process_frame
 await process_frame
 print("CHECKS ",checks," FAIL ",fails)
 quit(fails)
func capture(name):
 var dir=OS.get_environment("CAPTURES")
 if dir.is_empty():return
 var was=w.offline
 w.offline=true
 w.display()
 check(w.frame.save_png(dir+"/"+name+".png")==OK,"capture "+name)
 w.offline=was
func run():
 w=load("res://World.tscn").instantiate()
 root.add_child(w)
 w.set_process(false)
 var mode=OS.get_environment("MODE")
 if mode=="seed":
  check(w.menu=="origin","fresh origin")
  touch(Vector2(218,280)); touch(Vector2(918,557)); touch(Vector2(1034,34))
  check(w.menu=="" and w.s.intro_done,"class + intro")
  # Ordinary actual movement, no direct player position mutation.
  for dest in [Vector2(940,948),Vector2(940,830)]:
   for i in 200:
    if w.player.distance_to(dest)<8:break
    w.game(1.0/60,w.player.direction_to(dest),false)
  w.press_test(7,w.button_screen(4),true);w.press_test(7,w.button_screen(4),false)
  check(w.menu=="mina","Mina interaction")
  touch(Vector2(424,556))
  check(w.s.q==1,"first quest persisted")
  var prior=SaveStore.read_record(SaveStore.CURRENT,true)
  w.game(1.0/60,Vector2.DOWN,false)
  # Player can walk a little between saves.
  for i in 22:w.game(1.0/60,Vector2.DOWN,false)
  check(Vector2(prior.last[0],prior.last[1]).distance_to(w.player)>50,"position moved after last normal save")
  w.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
  check(w.menu=="pause","pause opened")
  touch(Vector2(576,476))
  check(w.menu=="settings","settings opened")
  touch(Vector2(765,545))
  check(w.settings_note=="Doğrulanmış manuel yedek oluşturuldu.","manual backup confirmed via touch")
  var current=SaveStore.read_record(SaveStore.CURRENT,true)
  var automatic=SaveStore.read_record(SaveStore.BACKUP,true)
  var manual=SaveStore.read_record(SaveStore.MANUAL_BACKUP,true)
  check(current==manual,"manual equals latest actual save")
  check(automatic.last==prior.last and current.last!=automatic.last,"manual newer than auto")
  check(SaveStore.generation(current)>SaveStore.generation(automatic),"latest save carries greater generation")
  print("PRECORRUPTION AUTO ",automatic.last," GENERATION ",SaveStore.generation(automatic)," MANUAL ",manual.last," GEN ",SaveStore.generation(manual)," CURRENT ",current.last)
  capture("manual_created")
 else:
  check(w.menu=="save_warning" and not w.save_unavailable,"broken primary fallback warning")
  var automatic=SaveStore.read_record(SaveStore.BACKUP,true)
  var manual=SaveStore.read_record(SaveStore.MANUAL_BACKUP,true)
  check(automatic!=null and manual!=null,"both backup records valid")
  print("RECOVERY SOURCE ",w.save_source," PLAYER ",w.player," AUTO ",automatic.last," MANUAL ",manual.last)
  check(w.save_source==SaveStore.MANUAL_BACKUP,"generation selects newer manual despite auto mtime")
  check(w.player.distance_to(Vector2(manual.last[0],manual.last[1]))<0.01,"latest manual position restored")
  capture("fallback_warning")
  touch(Vector2(402,413))
  check(w.menu=="" and not w.save_warning,"acknowledged fallback")
  var repaired=SaveStore.read_record(SaveStore.CURRENT,true)
  check(repaired.last==manual.last and repaired.last!=automatic.last,"latest manual restored to primary")
  check(SaveStore.generation(repaired)>SaveStore.generation(manual),"new write generation increments beyond both")
  capture("fallback_repaired")
 await close()
