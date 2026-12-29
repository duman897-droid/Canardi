extends SceneTree
const SaveStore=preload("res://SaveStore.gd")
var w
var checks=0
var fails=0
var herb_pos=Vector2(2030,962)
func _initialize():call_deferred("run")
func check(c,txt):
 checks+=1
 print(("PASS " if c else "FAIL ")+txt)
 if not c:fails+=1
func touch(p):
 w.press_test(1,w.ui_screen(p),true)
 w.press_test(1,w.ui_screen(p),false)
func action_touch():
 var b=w.button_screen(4)
 w.press_test(7,b,true)
 w.press_test(7,b,false)
func walk(dests):
 for dest in dests:
  for j in 980:
   if w.player.distance_to(dest)<8:break
   w.t+=1.0/60
   w.routines()
   w.game(1.0/60,w.player.direction_to(dest),false)
  check(w.player.distance_to(dest)<11,"walk reached "+str(dest))
func herb_count():
 return w.loot.filter(func(a):return a.k=="herb" and a.p==herb_pos).size()
func collect():
 var obj=w.near()
 print("NEAR ",obj," PLAYER ",w.player," HERB_COUNT ",herb_count())
 check(obj!=null and obj.k=="herb" and obj.p==herb_pos,"normal nearby target is quest herb")
 var leaf_before=w.s.leaf
 action_touch()
 check(w.s.leaf==leaf_before+1 and herb_count()==0,"actual interact yields +1 leaf and removes herb")
 check(SaveStore.read_record(SaveStore.CURRENT,true).leaf==w.s.leaf,"leaf persisted")
 print("LEAF ",w.s.leaf," Q ",w.s.q," USED ",w.s.used.size()," HERB_COUNT ",herb_count())
func capture(name):
 var dir=OS.get_environment("CAPTURES")
 if dir.is_empty():return
 w.offline=true
 w.display()
 check(w.frame.save_png(dir+"/"+name+".png")==OK,"capture "+name)
 w.offline=false
func run():
 w=load("res://World.tscn").instantiate()
 root.add_child(w)
 w.set_process(false)
 var mode=OS.get_environment("MODE")
 if mode=="seed":
  check(w.menu=="origin","fresh origin")
  touch(Vector2(218,280)); touch(Vector2(918,557)); touch(Vector2(1034,34))
  check(w.menu=="" and w.s.intro_done,"class + intro")
  walk([Vector2(940,948),Vector2(940,830)])
  action_touch()
  check(w.menu=="mina","Mina menu")
  touch(Vector2(424,556))
  check(w.s.q==1,"quest active")
  walk([Vector2(960,900),Vector2(2025,900),Vector2(2030,945)])
  check(w.s.leaf==0,"leaf before collect zero")
  capture("first_herb")
  collect()
  capture("first_collected")
  w.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
  check(w.menu=="pause","normal back")
  touch(Vector2(750,413))
  check(SaveStore.read_record(SaveStore.CURRENT,true).leaf==1,"normal quit persistent")
 else:
  check(w.menu=="" and w.s.q==1 and w.s.leaf==1,"relaunch original quest and leaf")
  check(w.player.distance_to(herb_pos)<40,"relaunch same exact place")
  check(herb_count()==0,"same-stage herb remains collected after reopening")
  check(w.s.used.has("quest_herb:1:1:0"),"persisted unique key")
  capture("relaunch_no_respawn")
  var old_leaf=w.s.leaf
  var nearby=w.near()
  if nearby==null:action_touch()
  check(w.s.leaf==old_leaf,"no duplicate reward")
  # Scoped positive contract, synthetic stage state only; normal first reward/relaunch above.
  w.reset_enemies()
  check(herb_count()==0,"same-stage reset/death spawn excludes consumed herb")
  w.s.q=3
  w.reset_enemies()
  check(herb_count()==1,"stage three legitimate refresh")
  w.s.q=1
  w.s.round=2
  w.reset_enemies()
  check(herb_count()==1,"next hunt round legitimate refresh")
  w.s.round=1
  w.s.used.erase("quest_herb:1:1:0")
  w.reset_enemies()
  check(herb_count()==1,"old unmarked save is not locked out")
 w.game_audio.shutdown()
 await process_frame
 await process_frame
 print("HERB_AUDIT checks=",checks," fails=",fails)
 quit(fails)
