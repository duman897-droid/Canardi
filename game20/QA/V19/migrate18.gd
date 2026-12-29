extends SceneTree
func _initialize():call_deferred("run")
func run():
 var w=load("res://World.tscn").instantiate()
 root.add_child(w)
 var mode=OS.get_environment("MODE")
 if mode=="seed":
  w.menu="origin"
  w.preview=2
  w.choose_origin()
  w.menu=""
  w.s.intro_done=true
  w.s.q=5
  w.s.xp=w.threshold(8)
  w.s.coin=347
  w.s.oaths=[0,0,2]
  w.s.trials=[-1,-1,4]
  w.s.vaults=[0,1]
  w.s.reduced_fx=true
  w.save()
  print("V18_TEST_SAVE_CREATED")
 else:
  assert(w.s.discipline==2 and w.s.role==2 and w.s.coin==347)
  assert(w.s.oaths==[0,0,2] and w.s.trials==[-1,-1,4] and w.s.vaults==[0,1])
  assert(w.reduced_fx and w.s.equipped[0].school==2)
  assert(w.level()==8)
  if mode=="migrate":
   w.save()
   assert(FileAccess.file_exists("user://canardi_19.save"))
  print("V19_SAVE_EXACT_OK ",mode)
 quit()
