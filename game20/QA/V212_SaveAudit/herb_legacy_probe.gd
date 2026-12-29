extends SceneTree
const Store=preload("res://SaveStore.gd")
func _initialize():call_deferred("run")
func run():
 var w=load("res://World.tscn").instantiate()
 root.add_child(w)
 w.set_process(false)
 assert(w.menu=="" and w.s.q==1)
 var herbs=w.loot.filter(func(a):return a.k=="herb" and a.p==Vector2(2030,962))
 if OS.get_environment("MODE")=="legacy_first":
  assert(w.s.leaf==2 and not w.s.used.has("quest_herb:1:1:0") and herbs.size()==1)
  var near=w.near()
  assert(near!=null and near.k=="herb" and near.p==Vector2(2030,962))
  var p=w.button_screen(4)
  w.press_test(7,p,true);w.press_test(7,p,false)
  assert(w.s.leaf==3 and w.s.used.has("quest_herb:1:1:0"))
  var record=Store.read_record(Store.CURRENT,true)
  assert(record.leaf==3 and record.used.has("quest_herb:1:1:0"))
  print("HERB_ACTUAL_V211_UNMARKED_LEGACY_FIRST_POST_UPDATE_ONCE")
 else:
  assert(w.s.leaf==3 and w.s.used.has("quest_herb:1:1:0") and herbs.is_empty())
  print("HERB_ACTUAL_V211_LEGACY_RESTART_HERB_ABSENT")
 w.game_audio.shutdown()
 await process_frame
 await process_frame
 w.queue_free()
 await process_frame
 await process_frame
 quit()
