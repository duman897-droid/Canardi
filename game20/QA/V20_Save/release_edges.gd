extends SceneTree
func _initialize():call_deferred("run")
func run():
 var w=load("res://World.tscn").instantiate()
 root.add_child(w)
 var mode=OS.get_environment("EDGE")
 if mode=="baseline":
  assert(w.s.coin==0 and w.s.q==0 and w.menu=="origin")
  assert(quit_on_go_back and auto_accept_quit)
  w.offline=true
  w.display()
  assert(w.frame.save_png(OS.get_environment("CAPTURES")+"/v19_corrupt_origin.png")==OK)
  print("V19_CORRUPT_IGNORED_AND_LEGACY_NOT_LOADED")
 else:
  var store=load("res://SaveStore.gd")
  assert(w.s.discipline==2 and w.level()==8)
  if mode=="full_state":
   # Actual normal state representations from game's full loop.
   w.s.marks=range(6)
   w.s.cleared=range(21)
   w.s.shipments=range(1,21)
   w.s.vaults=range(7)
   w.s.towns=range(7)
   w.s.shrines=range(7)
   w.s.towers=range(7)
   w.s.visited=range(7)
   w.s.round=5
   w.s.cargo=21
   w.s.encounters={0:1,1:2,20:3}
   w.s.harvest={2:6}
   w.s.field_notes={10:22}
   w.drop_at(w.player+Vector2(145,32),8,2)
   assert(store.valid_record(w.s,true))
   var damaged_dict=w.s.duplicate(true)
   damaged_dict.erase("q")
   assert(not store.valid_record(damaged_dict,true))
   assert(w.save())
   var state=store.read_record("user://canardi_20.save",true)
   assert(state.drops.size()==1 and state.cargo==21 and state.round==5 and state.vaults.size()==7)
   # Normal death branch always restores HP before persisting; never persist a zero/dead state.
   w.s.pot=0
   w.inv=0
   w.hurt(w.cap()+100)
   assert(w.hp==w.cap() and w.s.pot==2)
   state=store.read_record("user://canardi_20.save",true)
   assert(state.player_hp==w.cap() and state.pot==2 and state.coin==w.s.coin)
   print("FULL_PROGRESS_AND_NORMAL_DEATH_SAVE_OK")
  elif mode=="missing_primary":
   assert(w.menu=="save_warning" and w.save_source=="user://canardi_20.save.bak")
   w.press_test(1,Vector2(402,413),true)
   w.press_test(1,Vector2(402,413),false)
   assert(not w.save_warning and w.hp==w.cap() and FileAccess.file_exists("user://canardi_20.save"))
   print("MISSING_PRIMARY_BACKUP_RECOVERY_OK")
  else:assert(false)
 quit()
