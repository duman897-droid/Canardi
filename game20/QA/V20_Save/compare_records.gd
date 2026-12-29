extends SceneTree
func _initialize():
 var store=load("res://SaveStore.gd")
 var old=store.read_record(OS.get_environment("OLD"),false)
 var new_record=store.read_record("user://canardi_20.save",true)
 for key in old:
  if not new_record.has(key) or old[key]!=new_record[key]:
   print("MIGRATION_FIELD_DIFFERENCE ",key," ",old[key]," -> ",new_record.get(key))
 print("LEGACY_KEYS ",old.size()," V20_KEYS ",new_record.size())
 quit()
