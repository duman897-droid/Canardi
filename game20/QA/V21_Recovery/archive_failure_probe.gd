extends SceneTree
func _initialize():call_deferred("run")
func touch(w,p):
 w.press_test(7,w.ui_screen(p),true)
 w.press_test(7,w.ui_screen(p),false)
func run():
 var w=load("res://World.tscn").instantiate()
 root.add_child(w)
 assert(w.save_unavailable and w.save_warning)
 assert(DirAccess.dir_exists_absolute(ProjectSettings.globalize_path("user://canardi_20.save")))
 touch(w,Vector2(576,337))
 assert(w.save_reset_confirm)
 touch(w,Vector2(402,413))
 assert(w.menu=="save_warning" and w.save_unavailable and w.save_warning and w.save_reset_confirm)
 assert(w.save_reset_error!="")
 assert(FileAccess.get_file_as_string("user://canardi_20.save/marker.txt")=="synthetic marker")
 assert(FileAccess.get_file_as_string("user://canardi_19.save")=="synthetic legacy")
 assert(not FileAccess.file_exists("user://canardi_20.save.bak"))
 w.offline=true
 w.display()
 var out=OS.get_environment("CAPTURES")
 if out!="":assert(w.frame.save_png(out+"/archive_failure.png")==OK)
 w.offline=false
 touch(w,Vector2(750,413))
 assert(not w.save_reset_confirm and w.save_warning and w.save_unavailable)
 if w.game_audio!=null:w.game_audio.shutdown()
 print("ARCHIVE_FAILURE_FAIL_CLOSED_OK")
 quit()
