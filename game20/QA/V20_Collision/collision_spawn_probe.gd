extends SceneTree
func _initialize():call_deferred("run")
func run():
 var w=load("res://World.tscn").instantiate()
 root.add_child(w)
 w.offline=true
 w.menu=""
 w.s.intro_done=true
 w.player=Vector2(2310,900)
 w.position_test(w.player)
 for q in [1,3]:
  w.s.q=q
  w.s.hunt_done=[]
  w.reset_enemies()
  for e in w.foes:print("QUEST_SPAWN q=",q," id=",e.id," p=",e.p," valid=",w.valid(e.p))
 quit()
