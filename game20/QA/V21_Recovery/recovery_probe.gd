extends SceneTree

const SaveStore=preload("res://SaveStore.gd")
const NAMES=["canardi_20.save","canardi_20.save.bak","canardi_20.manual.bak","canardi_19.save","canardi_18.save"]
var checks=0
func _initialize():call_deferred("run")

func check(value,message):
 if not value:
  push_error("FAIL "+message)
  quit(1)
  assert(value,message)
 checks+=1
 print("PASS ",message)

func touch(w,p):
 w.press_test(7,w.ui_screen(p),true)
 w.press_test(7,w.ui_screen(p),false)

func capture(w,name):
 var target=OS.get_environment("CAPTURES")
 if target.is_empty():return
 var old=w.offline
 w.offline=true
 w.display()
 check(w.frame.save_png(target+"/"+name+".png")==OK,"engine capture "+name)
 w.offline=old

func original_bytes(name):
 return ("bad-record-"+name+"\n").to_utf8_buffer()

func archives():
 var d=DirAccess.open("user://")
 var out=[]
 for name in d.get_directories():
  if name.begins_with("canardi_recovery_"):out.append(name)
 return out

func check_originals():
 for n in NAMES:
  check(FileAccess.get_file_as_bytes("user://"+n)==original_bytes(n),"unmodified "+n)

func check_archive():
 var folders=archives()
 check(folders.size()==1,"exactly one verified archive folder")
 for n in NAMES:
  check(FileAccess.get_file_as_bytes("user://"+folders[0]+"/"+n)==original_bytes(n),"archive byte equality "+n)
 for n in ["canardi_20.manual.bak","canardi_19.save","canardi_18.save"]:
  check(FileAccess.get_file_as_bytes("user://"+n)==original_bytes(n),"legacy/manual original intact "+n)

func normal_progress(w):
 check(w.menu=="origin","ordinary new-run origin screen")
 touch(w,Vector2(218,280))
 touch(w,Vector2(918,557))
 check(w.menu=="intro" and w.role==0,"class selection by touch")
 touch(w,Vector2(1034,34))
 check(w.menu=="" and w.s.intro_done,"story intro skipped by touch")
 for destination in [Vector2(940,948),Vector2(940,830)]:
  for i in 200:
   if w.player.distance_to(destination)<8:break
   w.game(1.0/60,w.player.direction_to(destination),false)
 check(w.player.distance_to(w.town[0].p)<98,"normal walk to Mina")
 var b=w.button_screen(4)
 w.press_test(7,b,true)
 w.press_test(7,b,false)
 check(w.menu=="mina","normal interaction with Mina")
 touch(w,Vector2(424,556))
 check(w.s.q==1 and w.s.training_stage==1,"actual first quest accepted with touch")

func run():
 var w=load("res://World.tscn").instantiate()
 var vp=SubViewport.new()
 vp.world_2d=World2D.new()
 vp.size=Vector2i(1440,648) if OS.get_environment("WIDE")=="yes" else Vector2i(1152,648)
 root.add_child(vp)
 vp.add_child(w)
 var mode=OS.get_environment("MODE")
 if mode=="restart":
  check(not w.save_warning and not w.save_unavailable and w.menu=="","restart loads without warnings")
  check(w.s.q==1 and w.s.training_stage==1 and w.s.role==0 and w.s.intro_done,"real first quest/class/intro restored")
  check(w.player.distance_to(Vector2(940,830))<15,"real walked position restored")
  check(SaveStore.read_record(SaveStore.CURRENT,true).q==1,"valid current persisted")
  check(SaveStore.read_record(SaveStore.BACKUP,true).q==1,"valid automatic backup persisted")
  check_archive()
  capture(w,"after_restart")
 elif mode=="valid_backup":
  check(w.menu=="save_warning" and not w.save_unavailable and w.save_source==SaveStore.BACKUP,"valid automatic backup preferred")
  touch(w,Vector2(402,413))
  check(w.menu=="" and w.s.q==1 and w.s.training_stage==1,"acknowledgment restores existing run")
  check(SaveStore.read_record(SaveStore.CURRENT,true).q==1,"primary repaired from valid backup")
  check(archives().is_empty(),"no reset archive on valid fallback")
 elif mode=="valid_legacy":
  check(w.menu=="save_warning" and not w.save_unavailable and w.save_source=="user://canardi_18.save","valid legacy fallback preferred over broken current and V19")
  touch(w,Vector2(402,413))
  check(w.menu=="" and w.s.q==1 and w.s.training_stage==1,"legacy progress recovered")
  check(SaveStore.read_record(SaveStore.CURRENT,true).q==1,"legacy copied into current format")
  check(SaveStore.read_record(SaveStore.BACKUP,true).q==1,"legacy recovery creates valid current backup")
  check(archives().is_empty(),"no new-run archive on valid legacy")
 elif mode in ["baseline","readonly","reset","pause_reset"]:
  check(w.menu=="save_warning" and w.save_warning and w.save_unavailable,"no readable save boot warning")
  check_originals()
  capture(w,"warning")
  if mode in ["baseline","readonly","pause_reset"]:
   touch(w,Vector2(402,413))
   normal_progress(w)
   check(w.save_unavailable and not w.save(),"read-only route cannot persist")
   check_originals()
   check(archives().is_empty(),"read-only leaves all original bytes and no archive")
   capture(w,"readonly_progress")
   if mode=="pause_reset":
    w.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
    check(w.menu=="pause","back opens pause on read-only run")
    capture(w,"pause_reset_option")
    touch(w,Vector2(576,532))
    check(w.menu=="save_warning" and w.save_reset_confirm,"pause can reopen confirmed reset")
    touch(w,Vector2(402,413))
    check(w.menu=="" and not w.save_unavailable and not w.save_warning,"new recording enabled after readonly progress")
    check(SaveStore.read_record(SaveStore.CURRENT,true).q==1,"existing read-only run stored on confirmed reset")
    check_archive()
  else:
   touch(w,Vector2(576,337))
   check(w.save_reset_confirm and w.save_warning and w.save_unavailable,"first tap only opens confirmation")
   check_originals()
   check(archives().is_empty(),"no archive before explicit confirmation")
   capture(w,"confirmation")
   touch(w,Vector2(750,413))
   check(not w.save_reset_confirm and w.save_warning and w.save_unavailable,"cancel keeps safe state")
   check_originals()
   touch(w,Vector2(576,337))
   touch(w,Vector2(402,413))
   check(w.menu=="origin" and not w.save_unavailable and not w.save_warning,"explicit confirmation unlocks normal run")
   check_archive()
   check_originals()
   normal_progress(w)
   check(not w.save_unavailable and w.save(),"ordinary save works again")
   check(SaveStore.read_record(SaveStore.CURRENT,true).q==1,"primary saved quest")
   check(SaveStore.read_record(SaveStore.BACKUP,true).q==1,"backup saved quest")
   check_archive()
   capture(w,"after_progress")
  if mode in ["reset","pause_reset"]:
   w.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
   check(w.menu=="pause","back opens normal pause")
   touch(w,Vector2(750,413))
   check(SaveStore.read_record(SaveStore.CURRENT,true).q==1,"normal exit saves first quest")
   check(SaveStore.read_record(SaveStore.BACKUP,true).q==1,"normal exit retains valid backup")
 else:
  check(false,"unknown probe mode")
 if w.game_audio!=null:w.game_audio.shutdown()
 print("V21_RECOVERY ",mode," checks=",checks)
 quit()
