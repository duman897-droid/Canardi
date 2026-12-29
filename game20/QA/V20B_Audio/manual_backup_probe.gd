extends SceneTree
func _initialize():call_deferred("run")
func run():
 var store=load("res://SaveStore.gd")
 var choice=store.load_latest()
 assert(choice.source==store.MANUAL_BACKUP and choice.recovered and choice.data!=null)
 var world=load("res://World.tscn").instantiate()
 root.add_child(world)
 assert(world.menu=="save_warning" and world.save_recovered and not world.save_unavailable)
 assert(world.save_source==store.MANUAL_BACKUP)
 var record=choice.data
 world.acknowledge_save_warning()
 assert(store.read_record(store.CURRENT,true)!=null and store.read_record(store.BACKUP,true)!=null)
 assert(store.read_record(store.MANUAL_BACKUP,true)==record)
 print("MANUAL_RECOVERY_PASS valid manually requested backup used only after absent primary and automatic copy")
 if world.game_audio!=null:world.game_audio.shutdown()
 quit(0)
