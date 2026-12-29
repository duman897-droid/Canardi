extends SceneTree
const Store=preload("res://SaveStore.gd")
var checks=0
var fails=0
func _initialize():call_deferred("run")
func check(ok,label):
 checks+=1
 print(("PASS " if ok else "FAIL ")+label)
 if not ok:fails+=1
func fixture(xp):
 return {"marks":[],"used":{},"skill":[0,0,0],"last":[1100,948],"q":0,"xp":xp,"coin":0,"ore":0,"leaf":0,"pot":3,"blade":0,"round":1,"player_hp":100,"save_version":20}
func put(path,state):
 var f=FileAccess.open(path,FileAccess.WRITE)
 check(f!=null,"fixture file "+path)
 f.store_var(state)
 f.close()
func run():
 var mode=OS.get_environment("MODE")
 if mode=="seed_legacy":
  put(Store.BACKUP,fixture(11))
  put(Store.MANUAL_BACKUP,fixture(23))
  check(Store.generation(Store.read_record(Store.BACKUP,true))==0,"old auto lacks generation but validates")
  check(Store.generation(Store.read_record(Store.MANUAL_BACKUP,true))==0,"old manual lacks generation but validates")
 elif mode in ["legacy_auto","legacy_manual","legacy_tie"]:
  var found=Store.load_latest()
  print("MTIME auto ",FileAccess.get_modified_time(Store.BACKUP)," manual ",FileAccess.get_modified_time(Store.MANUAL_BACKUP)," SOURCE ",found.source)
  var expect=Store.BACKUP if mode=="legacy_auto" else Store.MANUAL_BACKUP
  check(found.source==expect and found.data.xp==(11 if mode=="legacy_auto" else 23),"legacy timestamp/tie selects expected valid backup")
 elif mode=="generation_seed":
  var s=fixture(1)
  check(Store.write_record(s) and s.save_generation==1,"initial save stamped generation1")
  check(Store.copy_manual_backup(),"manual snapshot generation1")
  s.xp=2
  check(Store.write_record(s) and s.save_generation==2,"second save stamped generation2")
  s.xp=3
  check(Store.write_record(s) and s.save_generation==3,"third save stamped generation3")
  check(Store.read_record(Store.BACKUP,true).save_generation==2 and Store.read_record(Store.MANUAL_BACKUP,true).save_generation==1,"auto newer than manual by generation")
  check(Store.load_latest().source==Store.CURRENT,"valid primary always selected")
 elif mode=="generation_reload":
  var found=Store.load_latest()
  var auto=Store.read_record(Store.BACKUP,true)
  var manual=Store.read_record(Store.MANUAL_BACKUP,true)
  print("GENS auto ",auto.save_generation," manual ",manual.save_generation," MTIME auto ",FileAccess.get_modified_time(Store.BACKUP)," manual ",FileAccess.get_modified_time(Store.MANUAL_BACKUP)," SOURCE ",found.source)
  check(found.source==Store.BACKUP and found.data.xp==2,"newer generated auto wins against older manual with future mtime")
  check(Store.write_record(found.data) and found.data.save_generation==3,"restore retains increasing generation")
  check(Store.read_record(Store.MANUAL_BACKUP,true).save_generation==1,"manual stays untouched")
  check(Store.read_record(Store.CURRENT,true).save_generation==3 and Store.read_record(Store.CURRENT,true).xp==2,"restored primary valid")
 elif mode=="primary_precedence":
  var p=fixture(10)
  p.save_generation=1
  var a=fixture(20)
  a.save_generation=12
  var m=fixture(30)
  m.save_generation=21
  put(Store.CURRENT,p);put(Store.BACKUP,a);put(Store.MANUAL_BACKUP,m)
  check(Store.load_latest().source==Store.CURRENT,"valid primary preferred regardless of fallback generations")
  check(Store.write_record(p) and p.save_generation==22,"commit advances past all known fallback generations")
  check(Store.read_record(Store.MANUAL_BACKUP,true).save_generation==21,"manual original retained")
  var tmp=Store.CURRENT+".tmp"
  check(DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(tmp))==OK,"synthetic temp path blocker")
  p.xp=99
  check(not Store.write_record(p),"failed write returns failure")
  check(p.save_generation==22 and Store.read_record(Store.CURRENT,true).save_generation==22 and Store.read_record(Store.CURRENT,true).xp==10,"failed write did not stamp state or replace primary")
 else:check(false,"unknown mode")
 print("GENERATION_CONTRACT ",mode," ",checks-fails,"/",checks)
 quit(fails)
