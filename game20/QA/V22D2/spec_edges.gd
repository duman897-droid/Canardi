extends SceneTree
const SaveStore=preload("res://SaveStore.gd")
var failed=0
var count=0
func _initialize():call_deferred("run")
func check(ok,label):
 count+=1
 print("PASS " if ok else "FAIL ",label)
 if not ok:failed+=1
func touch(w,p):
 var e=InputEventScreenTouch.new();e.index=9;e.position=p;e.pressed=true;w._input(e)
 e.pressed=false;w._input(e)
func local(w,p):touch(w,w.ui_screen(p))
func run():
 var vp=SubViewport.new();vp.size=Vector2i(1440,648) if OS.get_environment("WIDE")=="yes" else Vector2i(1152,648);vp.world_2d=World2D.new();root.add_child(vp)
 var w=load("res://World.tscn").instantiate();vp.add_child(w);w.set_process(false)
 check(w.level()==10 and w.specialization_eligible(),"loaded completed test fixture")
 w.s.erase("specialization");w.menu="";check(w.save(),"write unset fixture")
 w.position_test(w.school_site()+Vector2(0,38));w.reset_room_fx();w.foes.clear();w.wild.clear()
 touch(w,w.button_screen(4));local(w,Vector2(576,562));local(w,Vector2(387,340))
 check(w.menu=="specialization" and w.specialization_pending==1,"selected but uncommitted")
 var before=FileAccess.get_file_as_bytes(SaveStore.CURRENT)
 # Android back routes through production handler, no choice or save mutation.
 w.handle_back()
 check(w.menu=="oath" and w.specialization_pending==0 and before==FileAccess.get_file_as_bytes(SaveStore.CURRENT),"back cancels without save writes")
 local(w,Vector2(576,562));local(w,Vector2(387,340))
 var temp=ProjectSettings.globalize_path(SaveStore.CURRENT+".tmp")
 check(DirAccess.make_dir_absolute(temp)==OK,"create disposable failing temp path")
 local(w,Vector2(576,514))
 check(w.menu=="specialization" and w.s.get("specialization",0)==0 and w.specialization_pending==1,"failed actual disk write rolls back uncommitted choice")
 check(before==FileAccess.get_file_as_bytes(SaveStore.CURRENT),"failed write retains old bytes")
 check(DirAccess.remove_absolute(temp)==OK,"release test failure path")
 local(w,Vector2(576,514))
 check(w.menu=="" and w.s.specialization==1 and SaveStore.read_record(SaveStore.CURRENT,true).specialization==1,"retry commits durable choice")
 w.position_test(w.FOUNTAIN+Vector2(100,80));w.reset_room_fx();w.foes.clear();w.wild.clear();w.menu=""
 touch(w,w.ui_screen(Vector2(59,55),"left"))
 check(w.menu=="class","normal tree opens")
 local(w,Vector2(904,570));check(w.reset_pending,"path reset confirmation")
 local(w,Vector2(904,570));check(not w.reset_pending and w.s.paths==[w.role*7] and w.s.specialization==1,"path reset retains permanent specialization")
 check(SaveStore.read_record(SaveStore.CURRENT,true).specialization==1,"path reset persists specialization")
 vp.free();print("EDGE_RESULT ",count," / ",failed);quit(1 if failed else 0)
