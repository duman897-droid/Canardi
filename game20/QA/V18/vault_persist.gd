extends SceneTree
func _initialize():call_deferred("run")
func run():
 var w=load("res://World.tscn").instantiate()
 root.add_child(w)
 var mode=OS.get_environment("MODE")
 if mode=="seed":
  w.menu="origin"
  w.preview=1
  w.choose_origin()
  w.s.intro_done=true
  w.menu=""
  w.s.q=5
  w.s.xp=w.threshold(9)
  w.s.coin=222
  w.s.trials=[-1,5,-1]
  w.s.oaths=[0,2,0]
  w.s.vaults=[0]
  w.s.shrines=[0]
  w.player=Vector2(1100,948)
  w.save()
  print("V17_EXISTING_SAVE_SEEDED")
 elif mode=="migrate":
  assert(w.s.discipline==1 and w.s.role==1 and w.s.coin==222 and w.s.oaths==[0,2,0])
  assert(w.s.trials==[-1,5,-1] and w.s.vaults==[0] and w.s.equipped[0].school==1)
  w.menu=""
  w.position_test(w.LANDMARKS[1][0])
  w.wild.clear()
  w.foes.clear()
  w.combat_time=0
  w.enter_room(1)
  w.room_step(2)
  assert(w.vault==1 and w.wild.size()==2)
  w.save()
  print("V17_MIGRATED_INCOMPLETE_VAULT_SAVED")
 elif mode=="reload":
  assert(w.s.discipline==1 and w.s.oaths==[0,2,0] and w.s.vaults==[0])
  assert(w.s.coin==222 and w.vault==-1 and w.player==w.LANDMARKS[1][0])
  print("V18_RESUME_EXACT_AT_ENTRANCE_NO_EXTRA_REWARD")
 quit()
